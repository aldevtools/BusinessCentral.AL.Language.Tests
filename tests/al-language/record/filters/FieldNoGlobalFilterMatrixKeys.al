// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; own objects: enum 80160, tables 80160-80190, table extensions 80160-80164, codeunits 80160-80162
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilterMatrix*.al measured FieldNo and the name reads of a fresh variable
//   while another variable holds a filter in filter group 1, for tables whose primary key was an Integer, without table triggers,
//   subscribers or table extensions. This file measures the shapes the review named:
//   - the type of the field that holds the filter when it is a primary key field: Integer as the first and as the second field of a two-field key,
//     BigInteger, Decimal, Date, Time, DateTime, Boolean, Option, Enum, Text and Code with a range and with a filter text, Guid;
//   - a table with its own OnInsert, OnModify, OnDelete and OnRename bodies, the filter on the primary key and on another field, then an
//     Insert, Modify, Rename and Delete with the filter held (the triggers log what FieldNo answers inside them);
//   - a table extension that adds a field (a filter on a field of the table, on the table extension field, a table extension with a trigger);
//   - a subscriber of the filtered table (OnBeforeInsertEvent, OnAfterInsertEvent, OnAfterModifyEvent, OnAfterValidateEvent), then an
//     Insert, a Validate, a Modify and a Get with the filter held.
//   Every cell reads, on the setter, on a reader that had read the table, on a fresh variable and on the fresh variable with the filter group
//   set to 1: FieldNo of the fields, FieldName and FieldCaption of a field, TableName, TableCaption, the filter group and GetFilters of group 1
//   and of the current group (the filter exists and where it is).
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so each cell
//   has its own table.
// BC versions: 27.5, 28.5, 29.0

enum 80160 "REC FNK Enum"
{
    Extensible = true;
    value(0; One) { }
    value(1; Two) { }
}

table 80160 "REC FNK Key Int2First"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; K2; Integer) { }
        field(3; Qty; Integer) { }
        field(4; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K, K2) { Clustered = true; }
    }
}

table 80161 "REC FNK Key Int2Second"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K; Integer) { }
        field(3; Qty; Integer) { }
        field(4; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K) { Clustered = true; }
    }
}

table 80162 "REC FNK Key BigInt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; BigInteger) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80163 "REC FNK Key Decimal"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Decimal) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80164 "REC FNK Key DateRange"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Date) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80165 "REC FNK Key Time"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Time) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80166 "REC FNK Key DateTime"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; DateTime) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80167 "REC FNK Key Boolean"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Boolean) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80168 "REC FNK Key Option"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Option) { OptionMembers = A,B,C; }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80169 "REC FNK Key Enum"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Enum "REC FNK Enum") { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80170 "REC FNK Key TextRange"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80171 "REC FNK Key TextWild"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80172 "REC FNK Key CodeRange"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80173 "REC FNK Key CodeFilter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80174 "REC FNK Key Guid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Guid) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 80175 "REC FNK Trig Pk"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('ins:' + Format(Rec.FieldNo(Qty)) + ':' + Rec.TableName());
    end;

    trigger OnModify()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('mod:' + Format(Rec.FieldNo(Qty)));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('del:' + Format(Rec.FieldNo(Qty)));
    end;

    trigger OnRename()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('ren:' + Format(Rec.FieldNo(Qty)));
    end;
}

table 80176 "REC FNK Trig Qty"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('ins:' + Format(Rec.FieldNo(Qty)) + ':' + Rec.TableName());
    end;

    trigger OnModify()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('mod:' + Format(Rec.FieldNo(Qty)));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('del:' + Format(Rec.FieldNo(Qty)));
    end;

    trigger OnRename()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('ren:' + Format(Rec.FieldNo(Qty)));
    end;
}

table 80177 "REC FNK Sub Pk"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80178 "REC FNK Sub Qty"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80179 "REC FNK Ext A"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80180 "REC FNK Ext B"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80181 "REC FNK Ext C"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80182 "REC FNK Ext D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80183 "REC FNK Ext E"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80184 "REC FNK Ext F"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 80185 "REC FNK All"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('ins:' + Format(Rec.FieldNo(Qty)) + ':' + Rec.TableName());
    end;

    trigger OnModify()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('mod:' + Format(Rec.FieldNo(Qty)));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('del:' + Format(Rec.FieldNo(Qty)));
    end;

    trigger OnRename()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('ren:' + Format(Rec.FieldNo(Qty)));
    end;
}

tableextension 80160 "REC FNK Ext BaseFilter" extends "REC FNK Ext A"
{
    fields
    {
        field(80160; ExtF; Integer) { }
    }
}

tableextension 80161 "REC FNK Ext FieldFilter" extends "REC FNK Ext B"
{
    fields
    {
        field(80160; ExtF; Integer) { }
    }
}

tableextension 80162 "REC FNK Ext TrigBaseFilter" extends "REC FNK Ext C"
{
    fields
    {
        field(80160; ExtF; Integer) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('extins:' + Format(Rec.FieldNo(ExtF)));
    end;
}

tableextension 80163 "REC FNK Ext TrigFieldFilter" extends "REC FNK Ext D"
{
    fields
    {
        field(80160; ExtF; Integer) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('extins:' + Format(Rec.FieldNo(ExtF)));
    end;
}

tableextension 80164 "REC FNK Ext DateFilter" extends "REC FNK Ext E"
{
    fields
    {
        field(80161; ExtD; Date) { }
    }
}

tableextension 80165 "REC FNK Ext TextFilter" extends "REC FNK Ext F"
{
    fields
    {
        field(80162; ExtT; Text[20]) { }
    }
}

tableextension 80166 "REC FNK Ext All" extends "REC FNK All"
{
    fields
    {
        field(80160; ExtF; Integer) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('extins:' + Format(Rec.FieldNo(ExtF)));
    end;
}

codeunit 80160 "REC FNK Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        if Result = '' then
            exit('-');
        exit(Result);
    end;
}

codeunit 80161 "REC FNK Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Pk", 'OnBeforeInsertEvent', '', false, false)]
    local procedure PkBeforeInsert(var Rec: Record "REC FNK Sub Pk")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('pk before ins:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Pk", 'OnAfterInsertEvent', '', false, false)]
    local procedure PkAfterInsert(var Rec: Record "REC FNK Sub Pk")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('pk after ins:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Pk", 'OnAfterModifyEvent', '', false, false)]
    local procedure PkAfterModify(var Rec: Record "REC FNK Sub Pk")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('pk after modify:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Pk", 'OnAfterValidateEvent', 'Qty', false, false)]
    local procedure PkAfterValidate(var Rec: Record "REC FNK Sub Pk")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('pk after validate:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Qty", 'OnBeforeInsertEvent', '', false, false)]
    local procedure QtyBeforeInsert(var Rec: Record "REC FNK Sub Qty")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('qty before ins:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Qty", 'OnAfterInsertEvent', '', false, false)]
    local procedure QtyAfterInsert(var Rec: Record "REC FNK Sub Qty")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('qty after ins:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Qty", 'OnAfterModifyEvent', '', false, false)]
    local procedure QtyAfterModify(var Rec: Record "REC FNK Sub Qty")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('qty after modify:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK Sub Qty", 'OnAfterValidateEvent', 'Qty', false, false)]
    local procedure QtyAfterValidate(var Rec: Record "REC FNK Sub Qty")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('qty after validate:' + Format(Rec.FieldNo(Qty)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK All", 'OnAfterInsertEvent', '', false, false)]
    local procedure AllAfterInsert(var Rec: Record "REC FNK All")
    var
        Log: Codeunit "REC FNK Log";
    begin
        Log.Add('all after ins:' + Format(Rec.FieldNo(ExtF)));
    end;
}

codeunit 80162 "REC FNK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "REC FNK Log";

    local procedure ReadsKeyInt2First(var T: Record "REC FNK Key Int2First"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyInt2Second(var T: Record "REC FNK Key Int2Second"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyBigInt(var T: Record "REC FNK Key BigInt"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyDecimal(var T: Record "REC FNK Key Decimal"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyDateRange(var T: Record "REC FNK Key DateRange"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyTime(var T: Record "REC FNK Key Time"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyDateTime(var T: Record "REC FNK Key DateTime"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyBoolean(var T: Record "REC FNK Key Boolean"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyOption(var T: Record "REC FNK Key Option"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyEnum(var T: Record "REC FNK Key Enum"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyTextRange(var T: Record "REC FNK Key TextRange"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyTextWild(var T: Record "REC FNK Key TextWild"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyCodeRange(var T: Record "REC FNK Key CodeRange"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyCodeFilter(var T: Record "REC FNK Key CodeFilter"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsKeyGuid(var T: Record "REC FNK Key Guid"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K) + '/' + T.FieldCaption(K) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsTrigPk(var T: Record "REC FNK Trig Pk"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Id) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsTrigQty(var T: Record "REC FNK Trig Qty"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Id) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsSubPk(var T: Record "REC FNK Sub Pk"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Id) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsSubQty(var T: Record "REC FNK Sub Qty"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Id) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsExtBaseFilter(var T: Record "REC FNK Ext A"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExtF)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExtF) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsExtFieldFilter(var T: Record "REC FNK Ext B"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExtF)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExtF) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsExtTrigBaseFilter(var T: Record "REC FNK Ext C"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExtF)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExtF) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsExtTrigFieldFilter(var T: Record "REC FNK Ext D"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExtF)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExtF) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsExtDateFilter(var T: Record "REC FNK Ext E"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExtD)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExtD) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsExtTextFilter(var T: Record "REC FNK Ext F"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExtT)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExtT) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsAll(var T: Record "REC FNK All"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExtF)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExtF) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    [Test]
    procedure KeyInt2First()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Int2First";
        R: Record "REC FNK Key Int2First";
        Fresh: Record "REC FNK Key Int2First";
    begin
        Observer.Observe('fresh before', ReadsKeyInt2First(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyInt2First(R));
        S.FilterGroup(1);
        S.SetRange(K, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyInt2First(S));
        Observer.Observe('reader', ReadsKeyInt2First(R));
        Observer.Observe('fresh', ReadsKeyInt2First(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyInt2First(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,3,4 name=K/K table=REC FNK Key Int2First/REC FNK Key Int2First g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,3,4 name=K/K table=REC FNK Key Int2First/REC FNK Key Int2First g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,3,4 name=K/K table=REC FNK Key Int2First/REC FNK Key Int2First g=0 f1=[K: 5] f0=[]');
        Observer.Expect('reader', 'no=1,3,4 name=K/K table=REC FNK Key Int2First/REC FNK Key Int2First g=0 f1=[K: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,3,4 name=K/K table=REC FNK Key Int2First/REC FNK Key Int2First g=0 f1=[K: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,3,4 name=K/K table=REC FNK Key Int2First/REC FNK Key Int2First g=1 f1=[K: 5] f0=[K: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyInt2Second()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Int2Second";
        R: Record "REC FNK Key Int2Second";
        Fresh: Record "REC FNK Key Int2Second";
    begin
        Observer.Observe('fresh before', ReadsKeyInt2Second(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyInt2Second(R));
        S.FilterGroup(1);
        S.SetRange(K, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyInt2Second(S));
        Observer.Observe('reader', ReadsKeyInt2Second(R));
        Observer.Observe('fresh', ReadsKeyInt2Second(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyInt2Second(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=2,3,4 name=K/K table=REC FNK Key Int2Second/REC FNK Key Int2Second g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=2,3,4 name=K/K table=REC FNK Key Int2Second/REC FNK Key Int2Second g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=2,3,4 name=K/K table=REC FNK Key Int2Second/REC FNK Key Int2Second g=0 f1=[K: 5] f0=[]');
        Observer.Expect('reader', 'no=2,3,4 name=K/K table=REC FNK Key Int2Second/REC FNK Key Int2Second g=0 f1=[K: 5] f0=[]');
        Observer.Expect('fresh', 'no=2,3,4 name=K/K table=REC FNK Key Int2Second/REC FNK Key Int2Second g=0 f1=[K: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=2,3,4 name=K/K table=REC FNK Key Int2Second/REC FNK Key Int2Second g=1 f1=[K: 5] f0=[K: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyBigInt()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key BigInt";
        R: Record "REC FNK Key BigInt";
        Fresh: Record "REC FNK Key BigInt";
    begin
        Observer.Observe('fresh before', ReadsKeyBigInt(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyBigInt(R));
        S.FilterGroup(1);
        S.SetRange(K, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyBigInt(S));
        Observer.Observe('reader', ReadsKeyBigInt(R));
        Observer.Observe('fresh', ReadsKeyBigInt(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyBigInt(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key BigInt/REC FNK Key BigInt g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key BigInt/REC FNK Key BigInt g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key BigInt/REC FNK Key BigInt g=0 f1=[K: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key BigInt/REC FNK Key BigInt g=0 f1=[K: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key BigInt/REC FNK Key BigInt g=0 f1=[K: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key BigInt/REC FNK Key BigInt g=1 f1=[K: 5] f0=[K: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyDecimal()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Decimal";
        R: Record "REC FNK Key Decimal";
        Fresh: Record "REC FNK Key Decimal";
    begin
        Observer.Observe('fresh before', ReadsKeyDecimal(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyDecimal(R));
        S.FilterGroup(1);
        S.SetRange(K, 1.5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyDecimal(S));
        Observer.Observe('reader', ReadsKeyDecimal(R));
        Observer.Observe('fresh', ReadsKeyDecimal(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyDecimal(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key Decimal/REC FNK Key Decimal g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key Decimal/REC FNK Key Decimal g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key Decimal/REC FNK Key Decimal g=0 f1=[K: 1.5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key Decimal/REC FNK Key Decimal g=0 f1=[K: 1.5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key Decimal/REC FNK Key Decimal g=0 f1=[K: 1.5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key Decimal/REC FNK Key Decimal g=1 f1=[K: 1.5] f0=[K: 1.5]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyDateRange()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key DateRange";
        R: Record "REC FNK Key DateRange";
        Fresh: Record "REC FNK Key DateRange";
    begin
        Observer.Observe('fresh before', ReadsKeyDateRange(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyDateRange(R));
        S.FilterGroup(1);
        S.SetRange(K, 20260101D, 20261231D);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyDateRange(S));
        Observer.Observe('reader', ReadsKeyDateRange(R));
        Observer.Observe('fresh', ReadsKeyDateRange(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyDateRange(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key DateRange/REC FNK Key DateRange g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key DateRange/REC FNK Key DateRange g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key DateRange/REC FNK Key DateRange g=0 f1=[K: 01/01/26..12/31/26] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key DateRange/REC FNK Key DateRange g=0 f1=[K: 01/01/26..12/31/26] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key DateRange/REC FNK Key DateRange g=0 f1=[K: 01/01/26..12/31/26] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key DateRange/REC FNK Key DateRange g=1 f1=[K: 01/01/26..12/31/26] f0=[K: 01/01/26..12/31/26]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyTime()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Time";
        R: Record "REC FNK Key Time";
        Fresh: Record "REC FNK Key Time";
    begin
        Observer.Observe('fresh before', ReadsKeyTime(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyTime(R));
        S.FilterGroup(1);
        S.SetRange(K, 120000T);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyTime(S));
        Observer.Observe('reader', ReadsKeyTime(R));
        Observer.Observe('fresh', ReadsKeyTime(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyTime(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key Time/REC FNK Key Time g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key Time/REC FNK Key Time g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key Time/REC FNK Key Time g=0 f1=[K: 12:00:00 PM] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key Time/REC FNK Key Time g=0 f1=[K: 12:00:00 PM] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key Time/REC FNK Key Time g=0 f1=[K: 12:00:00 PM] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key Time/REC FNK Key Time g=1 f1=[K: 12:00:00 PM] f0=[K: 12:00:00 PM]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyDateTime()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key DateTime";
        R: Record "REC FNK Key DateTime";
        Fresh: Record "REC FNK Key DateTime";
    begin
        Observer.Observe('fresh before', ReadsKeyDateTime(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyDateTime(R));
        S.FilterGroup(1);
        S.SetRange(K, CreateDateTime(20260101D, 120000T));
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyDateTime(S));
        Observer.Observe('reader', ReadsKeyDateTime(R));
        Observer.Observe('fresh', ReadsKeyDateTime(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyDateTime(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key DateTime/REC FNK Key DateTime g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key DateTime/REC FNK Key DateTime g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key DateTime/REC FNK Key DateTime g=0 f1=[K: 01/01/26 12:00 PM] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key DateTime/REC FNK Key DateTime g=0 f1=[K: 01/01/26 12:00 PM] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key DateTime/REC FNK Key DateTime g=0 f1=[K: 01/01/26 12:00 PM] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key DateTime/REC FNK Key DateTime g=1 f1=[K: 01/01/26 12:00 PM] f0=[K: 01/01/26 12:00 PM]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyBoolean()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Boolean";
        R: Record "REC FNK Key Boolean";
        Fresh: Record "REC FNK Key Boolean";
    begin
        Observer.Observe('fresh before', ReadsKeyBoolean(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyBoolean(R));
        S.FilterGroup(1);
        S.SetRange(K, true);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyBoolean(S));
        Observer.Observe('reader', ReadsKeyBoolean(R));
        Observer.Observe('fresh', ReadsKeyBoolean(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyBoolean(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key Boolean/REC FNK Key Boolean g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key Boolean/REC FNK Key Boolean g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key Boolean/REC FNK Key Boolean g=0 f1=[K: Yes] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key Boolean/REC FNK Key Boolean g=0 f1=[K: Yes] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key Boolean/REC FNK Key Boolean g=0 f1=[K: Yes] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key Boolean/REC FNK Key Boolean g=1 f1=[K: Yes] f0=[K: Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyOption()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Option";
        R: Record "REC FNK Key Option";
        Fresh: Record "REC FNK Key Option";
    begin
        Observer.Observe('fresh before', ReadsKeyOption(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyOption(R));
        S.FilterGroup(1);
        S.SetRange(K, S.K::B);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyOption(S));
        Observer.Observe('reader', ReadsKeyOption(R));
        Observer.Observe('fresh', ReadsKeyOption(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyOption(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key Option/REC FNK Key Option g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key Option/REC FNK Key Option g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key Option/REC FNK Key Option g=0 f1=[K: B] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key Option/REC FNK Key Option g=0 f1=[K: B] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key Option/REC FNK Key Option g=0 f1=[K: B] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key Option/REC FNK Key Option g=1 f1=[K: B] f0=[K: B]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyEnum()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Enum";
        R: Record "REC FNK Key Enum";
        Fresh: Record "REC FNK Key Enum";
    begin
        Observer.Observe('fresh before', ReadsKeyEnum(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyEnum(R));
        S.FilterGroup(1);
        S.SetRange(K, "REC FNK Enum"::Two);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyEnum(S));
        Observer.Observe('reader', ReadsKeyEnum(R));
        Observer.Observe('fresh', ReadsKeyEnum(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyEnum(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key Enum/REC FNK Key Enum g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key Enum/REC FNK Key Enum g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key Enum/REC FNK Key Enum g=0 f1=[K: Two] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key Enum/REC FNK Key Enum g=0 f1=[K: Two] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key Enum/REC FNK Key Enum g=0 f1=[K: Two] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key Enum/REC FNK Key Enum g=1 f1=[K: Two] f0=[K: Two]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyTextRange()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key TextRange";
        R: Record "REC FNK Key TextRange";
        Fresh: Record "REC FNK Key TextRange";
    begin
        Observer.Observe('fresh before', ReadsKeyTextRange(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyTextRange(R));
        S.FilterGroup(1);
        S.SetRange(K, 'ABC');
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyTextRange(S));
        Observer.Observe('reader', ReadsKeyTextRange(R));
        Observer.Observe('fresh', ReadsKeyTextRange(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyTextRange(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key TextRange/REC FNK Key TextRange g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key TextRange/REC FNK Key TextRange g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key TextRange/REC FNK Key TextRange g=0 f1=[K: ABC] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key TextRange/REC FNK Key TextRange g=0 f1=[K: ABC] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key TextRange/REC FNK Key TextRange g=0 f1=[K: ABC] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key TextRange/REC FNK Key TextRange g=1 f1=[K: ABC] f0=[K: ABC]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyTextWild()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key TextWild";
        R: Record "REC FNK Key TextWild";
        Fresh: Record "REC FNK Key TextWild";
    begin
        Observer.Observe('fresh before', ReadsKeyTextWild(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyTextWild(R));
        S.FilterGroup(1);
        S.SetFilter(K, 'A*');
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyTextWild(S));
        Observer.Observe('reader', ReadsKeyTextWild(R));
        Observer.Observe('fresh', ReadsKeyTextWild(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyTextWild(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key TextWild/REC FNK Key TextWild g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key TextWild/REC FNK Key TextWild g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key TextWild/REC FNK Key TextWild g=0 f1=[K: A*] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key TextWild/REC FNK Key TextWild g=0 f1=[K: A*] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key TextWild/REC FNK Key TextWild g=0 f1=[K: A*] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key TextWild/REC FNK Key TextWild g=1 f1=[K: A*] f0=[K: A*]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyCodeRange()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key CodeRange";
        R: Record "REC FNK Key CodeRange";
        Fresh: Record "REC FNK Key CodeRange";
    begin
        Observer.Observe('fresh before', ReadsKeyCodeRange(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyCodeRange(R));
        S.FilterGroup(1);
        S.SetRange(K, 'ABC');
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyCodeRange(S));
        Observer.Observe('reader', ReadsKeyCodeRange(R));
        Observer.Observe('fresh', ReadsKeyCodeRange(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyCodeRange(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key CodeRange/REC FNK Key CodeRange g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key CodeRange/REC FNK Key CodeRange g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key CodeRange/REC FNK Key CodeRange g=0 f1=[K: ABC] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key CodeRange/REC FNK Key CodeRange g=0 f1=[K: ABC] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key CodeRange/REC FNK Key CodeRange g=0 f1=[K: ABC] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key CodeRange/REC FNK Key CodeRange g=1 f1=[K: ABC] f0=[K: ABC]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyCodeFilter()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key CodeFilter";
        R: Record "REC FNK Key CodeFilter";
        Fresh: Record "REC FNK Key CodeFilter";
    begin
        Observer.Observe('fresh before', ReadsKeyCodeFilter(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyCodeFilter(R));
        S.FilterGroup(1);
        S.SetFilter(K, 'A..C');
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyCodeFilter(S));
        Observer.Observe('reader', ReadsKeyCodeFilter(R));
        Observer.Observe('fresh', ReadsKeyCodeFilter(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyCodeFilter(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key CodeFilter/REC FNK Key CodeFilter g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key CodeFilter/REC FNK Key CodeFilter g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key CodeFilter/REC FNK Key CodeFilter g=0 f1=[K: A..C] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key CodeFilter/REC FNK Key CodeFilter g=0 f1=[K: A..C] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key CodeFilter/REC FNK Key CodeFilter g=0 f1=[K: A..C] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key CodeFilter/REC FNK Key CodeFilter g=1 f1=[K: A..C] f0=[K: A..C]');
        Observer.Verify();
    end;

    [Test]
    procedure KeyGuid()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Key Guid";
        R: Record "REC FNK Key Guid";
        Fresh: Record "REC FNK Key Guid";
        G: Guid;
    begin
        Observer.Observe('fresh before', ReadsKeyGuid(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsKeyGuid(R));
        S.FilterGroup(1);
        Evaluate(G, '{12345678-1234-1234-1234-123456789012}'); S.SetRange(K, G);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsKeyGuid(S));
        Observer.Observe('reader', ReadsKeyGuid(R));
        Observer.Observe('fresh', ReadsKeyGuid(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsKeyGuid(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3 name=K/K table=REC FNK Key Guid/REC FNK Key Guid g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=K/K table=REC FNK Key Guid/REC FNK Key Guid g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=K/K table=REC FNK Key Guid/REC FNK Key Guid g=0 f1=[K: {12345678-1234-1234-1234-123456789012}] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=K/K table=REC FNK Key Guid/REC FNK Key Guid g=0 f1=[K: {12345678-1234-1234-1234-123456789012}] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=K/K table=REC FNK Key Guid/REC FNK Key Guid g=0 f1=[K: {12345678-1234-1234-1234-123456789012}] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=K/K table=REC FNK Key Guid/REC FNK Key Guid g=1 f1=[K: {12345678-1234-1234-1234-123456789012}] f0=[K: {12345678-1234-1234-1234-123456789012}]');
        Observer.Verify();
    end;

    [Test]
    procedure TrigPk()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Trig Pk";
        R: Record "REC FNK Trig Pk";
        Fresh: Record "REC FNK Trig Pk";
    begin
        Observer.Observe('fresh before', ReadsTrigPk(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsTrigPk(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsTrigPk(S));
        Observer.Observe('reader', ReadsTrigPk(R));
        Observer.Observe('fresh', ReadsTrigPk(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsTrigPk(Fresh));
        Fresh.FilterGroup(0);
        Fresh.Init();
        Fresh.Id := 7;
        Fresh.Qty := 1;
        Fresh.Insert(true);
        Observer.Observe('insert log', Log.Take());
        Observer.Observe('fresh after insert', ReadsTrigPk(Fresh));
        Fresh.Qty := 2;
        Fresh.Modify(true);
        Observer.Observe('modify log', Log.Take());
        Fresh.Rename(8);
        Observer.Observe('rename log', Log.Take());
        Fresh.Delete(true);
        Observer.Observe('delete log', Log.Take());
        Observer.Expect('fresh before', 'no=1,2,3 name=Id/Id table=REC FNK Trig Pk/REC FNK Trig Pk g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=Id/Id table=REC FNK Trig Pk/REC FNK Trig Pk g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=Id/Id table=REC FNK Trig Pk/REC FNK Trig Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=Id/Id table=REC FNK Trig Pk/REC FNK Trig Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=Id/Id table=REC FNK Trig Pk/REC FNK Trig Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=Id/Id table=REC FNK Trig Pk/REC FNK Trig Pk g=1 f1=[Id: 5] f0=[Id: 5]');
        Observer.Expect('insert log', 'ins:2:REC FNK Trig Pk;');
        Observer.Expect('fresh after insert', 'no=1,2,3 name=Id/Id table=REC FNK Trig Pk/REC FNK Trig Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('modify log', 'mod:2;');
        Observer.Expect('rename log', 'ren:2;');
        Observer.Expect('delete log', 'del:2;');
        Observer.Verify();
    end;

    [Test]
    procedure TrigQty()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Trig Qty";
        R: Record "REC FNK Trig Qty";
        Fresh: Record "REC FNK Trig Qty";
    begin
        Observer.Observe('fresh before', ReadsTrigQty(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsTrigQty(R));
        S.FilterGroup(1);
        S.SetRange(Qty, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsTrigQty(S));
        Observer.Observe('reader', ReadsTrigQty(R));
        Observer.Observe('fresh', ReadsTrigQty(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsTrigQty(Fresh));
        Fresh.FilterGroup(0);
        Fresh.Init();
        Fresh.Id := 7;
        Fresh.Qty := 1;
        Fresh.Insert(true);
        Observer.Observe('insert log', Log.Take());
        Observer.Observe('fresh after insert', ReadsTrigQty(Fresh));
        Fresh.Qty := 2;
        Fresh.Modify(true);
        Observer.Observe('modify log', Log.Take());
        Fresh.Rename(8);
        Observer.Observe('rename log', Log.Take());
        Fresh.Delete(true);
        Observer.Observe('delete log', Log.Take());
        Observer.Expect('fresh before', 'no=1,2,3 name=Id/Id table=REC FNK Trig Qty/REC FNK Trig Qty g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=Id/Id table=REC FNK Trig Qty/REC FNK Trig Qty g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=Id/Id table=REC FNK Trig Qty/REC FNK Trig Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=Id/Id table=REC FNK Trig Qty/REC FNK Trig Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=Id/Id table=REC FNK Trig Qty/REC FNK Trig Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=Id/Id table=REC FNK Trig Qty/REC FNK Trig Qty g=1 f1=[Qty: 5] f0=[Qty: 5]');
        Observer.Expect('insert log', 'ins:2:REC FNK Trig Qty;');
        Observer.Expect('fresh after insert', 'no=1,2,3 name=Id/Id table=REC FNK Trig Qty/REC FNK Trig Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('modify log', 'mod:2;');
        Observer.Expect('rename log', 'ren:2;');
        Observer.Expect('delete log', 'del:2;');
        Observer.Verify();
    end;

    [Test]
    procedure SubPk()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Sub Pk";
        R: Record "REC FNK Sub Pk";
        Fresh: Record "REC FNK Sub Pk";
    begin
        Observer.Observe('fresh before', ReadsSubPk(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsSubPk(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsSubPk(S));
        Observer.Observe('reader', ReadsSubPk(R));
        Observer.Observe('fresh', ReadsSubPk(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsSubPk(Fresh));
        Fresh.FilterGroup(0);
        Fresh.Init();
        Fresh.Id := 7;
        Fresh.Insert(true);
        Observer.Observe('insert log', Log.Take());
        Fresh.Validate(Qty, 3);
        Observer.Observe('validate log', Log.Take());
        Fresh.Modify(true);
        Observer.Observe('modify log', Log.Take());
        Observer.Observe('find', Format(Fresh.Get(7)) + '|' + Log.Take());
        Observer.Observe('fresh after find', ReadsSubPk(Fresh));
        Fresh.Delete();
        Observer.Expect('fresh before', 'no=1,2,3 name=Id/Id table=REC FNK Sub Pk/REC FNK Sub Pk g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=Id/Id table=REC FNK Sub Pk/REC FNK Sub Pk g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=Id/Id table=REC FNK Sub Pk/REC FNK Sub Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=Id/Id table=REC FNK Sub Pk/REC FNK Sub Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=Id/Id table=REC FNK Sub Pk/REC FNK Sub Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=Id/Id table=REC FNK Sub Pk/REC FNK Sub Pk g=1 f1=[Id: 5] f0=[Id: 5]');
        Observer.Expect('insert log', 'pk before ins:2;pk after ins:2;');
        Observer.Expect('validate log', 'pk after validate:2;');
        Observer.Expect('modify log', 'pk after modify:2;');
        Observer.Expect('find', 'Yes|-');
        Observer.Expect('fresh after find', 'no=1,2,3 name=Id/Id table=REC FNK Sub Pk/REC FNK Sub Pk g=0 f1=[Id: 5] f0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SubQty()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Sub Qty";
        R: Record "REC FNK Sub Qty";
        Fresh: Record "REC FNK Sub Qty";
    begin
        Observer.Observe('fresh before', ReadsSubQty(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsSubQty(R));
        S.FilterGroup(1);
        S.SetRange(Qty, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsSubQty(S));
        Observer.Observe('reader', ReadsSubQty(R));
        Observer.Observe('fresh', ReadsSubQty(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsSubQty(Fresh));
        Fresh.FilterGroup(0);
        Fresh.Init();
        Fresh.Id := 7;
        Fresh.Insert(true);
        Observer.Observe('insert log', Log.Take());
        Fresh.Validate(Qty, 3);
        Observer.Observe('validate log', Log.Take());
        Fresh.Modify(true);
        Observer.Observe('modify log', Log.Take());
        Observer.Observe('find', Format(Fresh.Get(7)) + '|' + Log.Take());
        Observer.Observe('fresh after find', ReadsSubQty(Fresh));
        Fresh.Delete();
        Observer.Expect('fresh before', 'no=1,2,3 name=Id/Id table=REC FNK Sub Qty/REC FNK Sub Qty g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3 name=Id/Id table=REC FNK Sub Qty/REC FNK Sub Qty g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3 name=Id/Id table=REC FNK Sub Qty/REC FNK Sub Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3 name=Id/Id table=REC FNK Sub Qty/REC FNK Sub Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3 name=Id/Id table=REC FNK Sub Qty/REC FNK Sub Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3 name=Id/Id table=REC FNK Sub Qty/REC FNK Sub Qty g=1 f1=[Qty: 5] f0=[Qty: 5]');
        Observer.Expect('insert log', 'qty before ins:2;qty after ins:2;');
        Observer.Expect('validate log', 'qty after validate:2;');
        Observer.Expect('modify log', 'qty after modify:2;');
        Observer.Expect('find', 'Yes|-');
        Observer.Expect('fresh after find', 'no=1,2,3 name=Id/Id table=REC FNK Sub Qty/REC FNK Sub Qty g=0 f1=[Qty: 5] f0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ExtBaseFilter()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Ext A";
        R: Record "REC FNK Ext A";
        Fresh: Record "REC FNK Ext A";
    begin
        Observer.Observe('fresh before', ReadsExtBaseFilter(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsExtBaseFilter(R));
        S.FilterGroup(1);
        S.SetRange(Qty, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsExtBaseFilter(S));
        Observer.Observe('reader', ReadsExtBaseFilter(R));
        Observer.Observe('fresh', ReadsExtBaseFilter(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsExtBaseFilter(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext A/REC FNK Ext A g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext A/REC FNK Ext A g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext A/REC FNK Ext A g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext A/REC FNK Ext A g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext A/REC FNK Ext A g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext A/REC FNK Ext A g=1 f1=[Qty: 5] f0=[Qty: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFieldFilter()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Ext B";
        R: Record "REC FNK Ext B";
        Fresh: Record "REC FNK Ext B";
    begin
        Observer.Observe('fresh before', ReadsExtFieldFilter(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsExtFieldFilter(R));
        S.FilterGroup(1);
        S.SetRange(ExtF, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsExtFieldFilter(S));
        Observer.Observe('reader', ReadsExtFieldFilter(R));
        Observer.Observe('fresh', ReadsExtFieldFilter(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsExtFieldFilter(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext B/REC FNK Ext B g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext B/REC FNK Ext B g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext B/REC FNK Ext B g=0 f1=[ExtF: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext B/REC FNK Ext B g=0 f1=[ExtF: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext B/REC FNK Ext B g=0 f1=[ExtF: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext B/REC FNK Ext B g=1 f1=[ExtF: 5] f0=[ExtF: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure ExtTrigBaseFilter()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Ext C";
        R: Record "REC FNK Ext C";
        Fresh: Record "REC FNK Ext C";
    begin
        Observer.Observe('fresh before', ReadsExtTrigBaseFilter(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsExtTrigBaseFilter(R));
        S.FilterGroup(1);
        S.SetRange(Qty, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsExtTrigBaseFilter(S));
        Observer.Observe('reader', ReadsExtTrigBaseFilter(R));
        Observer.Observe('fresh', ReadsExtTrigBaseFilter(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsExtTrigBaseFilter(Fresh));
        Fresh.FilterGroup(0);
        Fresh.Init();
        Fresh.Id := 7;
        Fresh.Insert(true);
        Observer.Observe('insert log', Log.Take());
        Fresh.Delete();
        Observer.Expect('fresh before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext C/REC FNK Ext C g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext C/REC FNK Ext C g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext C/REC FNK Ext C g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext C/REC FNK Ext C g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext C/REC FNK Ext C g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext C/REC FNK Ext C g=1 f1=[Qty: 5] f0=[Qty: 5]');
        Observer.Expect('insert log', 'extins:80160;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtTrigFieldFilter()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Ext D";
        R: Record "REC FNK Ext D";
        Fresh: Record "REC FNK Ext D";
    begin
        Observer.Observe('fresh before', ReadsExtTrigFieldFilter(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsExtTrigFieldFilter(R));
        S.FilterGroup(1);
        S.SetRange(ExtF, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsExtTrigFieldFilter(S));
        Observer.Observe('reader', ReadsExtTrigFieldFilter(R));
        Observer.Observe('fresh', ReadsExtTrigFieldFilter(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsExtTrigFieldFilter(Fresh));
        Fresh.FilterGroup(0);
        Fresh.Init();
        Fresh.Id := 7;
        Fresh.Insert(true);
        Observer.Observe('insert log', Log.Take());
        Fresh.Delete();
        Observer.Expect('fresh before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext D/REC FNK Ext D g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext D/REC FNK Ext D g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext D/REC FNK Ext D g=0 f1=[ExtF: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext D/REC FNK Ext D g=0 f1=[ExtF: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext D/REC FNK Ext D g=0 f1=[ExtF: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK Ext D/REC FNK Ext D g=1 f1=[ExtF: 5] f0=[ExtF: 5]');
        Observer.Expect('insert log', 'extins:80160;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtDateFilter()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Ext E";
        R: Record "REC FNK Ext E";
        Fresh: Record "REC FNK Ext E";
    begin
        Observer.Observe('fresh before', ReadsExtDateFilter(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsExtDateFilter(R));
        S.FilterGroup(1);
        S.SetRange(ExtD, 20260101D, 20261231D);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsExtDateFilter(S));
        Observer.Observe('reader', ReadsExtDateFilter(R));
        Observer.Observe('fresh', ReadsExtDateFilter(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsExtDateFilter(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,80161 name=Id/ExtD table=REC FNK Ext E/REC FNK Ext E g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,80161 name=Id/ExtD table=REC FNK Ext E/REC FNK Ext E g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,80161 name=Id/ExtD table=REC FNK Ext E/REC FNK Ext E g=0 f1=[ExtD: 01/01/26..12/31/26] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,80161 name=Id/ExtD table=REC FNK Ext E/REC FNK Ext E g=0 f1=[ExtD: 01/01/26..12/31/26] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,80161 name=Id/ExtD table=REC FNK Ext E/REC FNK Ext E g=0 f1=[ExtD: 01/01/26..12/31/26] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,80161 name=Id/ExtD table=REC FNK Ext E/REC FNK Ext E g=1 f1=[ExtD: 01/01/26..12/31/26] f0=[ExtD: 01/01/26..12/31/26]');
        Observer.Verify();
    end;

    [Test]
    procedure ExtTextFilter()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK Ext F";
        R: Record "REC FNK Ext F";
        Fresh: Record "REC FNK Ext F";
    begin
        Observer.Observe('fresh before', ReadsExtTextFilter(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsExtTextFilter(R));
        S.FilterGroup(1);
        S.SetFilter(ExtT, 'A*');
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsExtTextFilter(S));
        Observer.Observe('reader', ReadsExtTextFilter(R));
        Observer.Observe('fresh', ReadsExtTextFilter(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsExtTextFilter(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,80162 name=Id/ExtT table=REC FNK Ext F/REC FNK Ext F g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,80162 name=Id/ExtT table=REC FNK Ext F/REC FNK Ext F g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,80162 name=Id/ExtT table=REC FNK Ext F/REC FNK Ext F g=0 f1=[ExtT: A*] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,80162 name=Id/ExtT table=REC FNK Ext F/REC FNK Ext F g=0 f1=[ExtT: A*] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,80162 name=Id/ExtT table=REC FNK Ext F/REC FNK Ext F g=0 f1=[ExtT: A*] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,80162 name=Id/ExtT table=REC FNK Ext F/REC FNK Ext F g=1 f1=[ExtT: A*] f0=[ExtT: A*]');
        Observer.Verify();
    end;

    [Test]
    procedure All()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK All";
        R: Record "REC FNK All";
        Fresh: Record "REC FNK All";
    begin
        Observer.Observe('fresh before', ReadsAll(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsAll(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsAll(S));
        Observer.Observe('reader', ReadsAll(R));
        Observer.Observe('fresh', ReadsAll(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsAll(Fresh));
        Fresh.FilterGroup(0);
        Fresh.Init();
        Fresh.Id := 7;
        Fresh.Qty := 1;
        Fresh.Insert(true);
        Observer.Observe('insert log', Log.Take());
        Observer.Observe('fresh after insert', ReadsAll(Fresh));
        Fresh.Qty := 2;
        Fresh.Modify(true);
        Observer.Observe('modify log', Log.Take());
        Fresh.Rename(8);
        Observer.Observe('rename log', Log.Take());
        Fresh.Delete(true);
        Observer.Observe('delete log', Log.Take());
        Observer.Expect('fresh before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK All/REC FNK All g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK All/REC FNK All g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK All/REC FNK All g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK All/REC FNK All g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK All/REC FNK All g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK All/REC FNK All g=1 f1=[Id: 5] f0=[Id: 5]');
        Observer.Expect('insert log', 'ins:2:REC FNK All;extins:80160;all after ins:80160;');
        Observer.Expect('fresh after insert', 'no=1,2,3,80160 name=Id/ExtF table=REC FNK All/REC FNK All g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('modify log', 'mod:2;');
        Observer.Expect('rename log', 'ren:2;');
        Observer.Expect('delete log', 'del:2;');
        Observer.Verify();
    end;
}
