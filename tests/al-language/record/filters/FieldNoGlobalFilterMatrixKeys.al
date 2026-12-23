// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; own objects: enum 83815, tables 83815-83845, table extensions 83815-83819, codeunits 83815-83817; counts: tables 88516-88543 (7 of them in fixture A), table extensions 88516-88582 (fixtures B, C), codeunit 88516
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
// Counts (review round 4 of runner PR 10635): does the number of table extensions, of apps that extend, of primary key fields or of filtered
//   fields change any answer? Cells (each with its own table, tables 88516-88543, table extensions 88516-88582, codeunit 88516, test
//   codeunit "REC FNK Count Tests"): a primary key of three and of eight fields and a mixed key of four types, with the filter on the first,
//   on a middle, on the last key field and outside the key; two, three and six table extensions of the corpus app, with the filter on a base
//   field, on the first and on the last extension field; a key of three fields with two extensions; a table of fixture A extended by two
//   extensions of fixture B, one of fixture C and two of the corpus app (the filter on a base field and on a field of each app); a three-field key of
//   fixture A with one extension each of C and the corpus app. The "All" cells filter every field of the table at once (up to ten filters).
//   Same reads as above. Fixtures: tests/al-language-xapp-a/FnkXaTables.al, tests/al-language-xapp-b/FnkXbExtensions.al,
//   tests/al-language-xapp-c/FnkXcExtensions.al.
// Result (measured, identical on 27.5, 28.5 and 29.0): no count changes an answer. With two, three or six table extensions, with extensions of
//   one, two or three apps, with a primary key of three, four or eight fields and with ten filters held at once in group 1, every read gives
//   the same as with no extension and a one-field key: the FieldNo of every field (base fields 1.., extension fields as declared), FieldName,
//   FieldCaption, TableName and TableCaption are unchanged by the filter, the filter shows in group 1 only (GetFilters of group 0 is empty), on
//   the setter, on a reader, on a fresh variable and on the fresh variable with FilterGroup(1), wherever the filtered field sits (first, middle
//   or last key field, outside the key, base field, extension field of any app).
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so each cell
//   has its own table.
// BC versions: 27.5, 28.5, 29.0

enum 83815 "REC FNK Enum"
{
    Extensible = true;
    value(0; One) { }
    value(1; Two) { }
}

table 83815 "REC FNK Key Int2First"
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

table 83816 "REC FNK Key Int2Second"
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

table 83817 "REC FNK Key BigInt"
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

table 83818 "REC FNK Key Decimal"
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

table 83819 "REC FNK Key DateRange"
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

table 83820 "REC FNK Key Time"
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

table 83821 "REC FNK Key DateTime"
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

table 83822 "REC FNK Key Boolean"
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

table 83823 "REC FNK Key Option"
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

table 83824 "REC FNK Key Enum"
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

table 83825 "REC FNK Key TextRange"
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

table 83826 "REC FNK Key TextWild"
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

table 83827 "REC FNK Key CodeRange"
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

table 83828 "REC FNK Key CodeFilter"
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

table 83829 "REC FNK Key Guid"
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

table 83830 "REC FNK Trig Pk"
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

table 83831 "REC FNK Trig Qty"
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

table 83832 "REC FNK Sub Pk"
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

table 83833 "REC FNK Sub Qty"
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

table 83834 "REC FNK Ext A"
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

table 83835 "REC FNK Ext B"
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

table 83836 "REC FNK Ext C"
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

table 83837 "REC FNK Ext D"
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

table 83838 "REC FNK Ext E"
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

table 83839 "REC FNK Ext F"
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

table 83840 "REC FNK All"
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

tableextension 83815 "REC FNK Ext BaseFilter" extends "REC FNK Ext A"
{
    fields
    {
        field(80160; ExtF; Integer) { }
    }
}

tableextension 83816 "REC FNK Ext FieldFilter" extends "REC FNK Ext B"
{
    fields
    {
        field(80160; ExtF; Integer) { }
    }
}

tableextension 83817 "REC FNK Ext TrigBaseFilter" extends "REC FNK Ext C"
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

tableextension 83818 "REC FNK Ext TrigFieldFilter" extends "REC FNK Ext D"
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

tableextension 83819 "REC FNK Ext DateFilter" extends "REC FNK Ext E"
{
    fields
    {
        field(80161; ExtD; Date) { }
    }
}

tableextension 83820 "REC FNK Ext TextFilter" extends "REC FNK Ext F"
{
    fields
    {
        field(80162; ExtT; Text[20]) { }
    }
}

tableextension 83821 "REC FNK Ext All" extends "REC FNK All"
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

codeunit 83815 "REC FNK Log"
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

codeunit 83816 "REC FNK Subs"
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

codeunit 83817 "REC FNK Tests"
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

table 88516 "REC FNK K3 First"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

table 88517 "REC FNK K3 Last"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

table 88518 "REC FNK K3 Out"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

table 88519 "REC FNK K3 All"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

table 88544 "REC FNK K8 First"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; K4; Integer) { }
        field(5; K5; Integer) { }
        field(6; K6; Integer) { }
        field(7; K7; Integer) { }
        field(8; K8; Integer) { }
        field(9; Qty; Integer) { }
        field(10; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, K5, K6, K7, K8) { Clustered = true; }
    }
}

table 88545 "REC FNK K8 Mid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; K4; Integer) { }
        field(5; K5; Integer) { }
        field(6; K6; Integer) { }
        field(7; K7; Integer) { }
        field(8; K8; Integer) { }
        field(9; Qty; Integer) { }
        field(10; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, K5, K6, K7, K8) { Clustered = true; }
    }
}

table 88522 "REC FNK K8 Last"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; K4; Integer) { }
        field(5; K5; Integer) { }
        field(6; K6; Integer) { }
        field(7; K7; Integer) { }
        field(8; K8; Integer) { }
        field(9; Qty; Integer) { }
        field(10; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, K5, K6, K7, K8) { Clustered = true; }
    }
}

table 88523 "REC FNK K8 Out"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; K4; Integer) { }
        field(5; K5; Integer) { }
        field(6; K6; Integer) { }
        field(7; K7; Integer) { }
        field(8; K8; Integer) { }
        field(9; Qty; Integer) { }
        field(10; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, K5, K6, K7, K8) { Clustered = true; }
    }
}

table 88524 "REC FNK K8 All"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; K4; Integer) { }
        field(5; K5; Integer) { }
        field(6; K6; Integer) { }
        field(7; K7; Integer) { }
        field(8; K8; Integer) { }
        field(9; Qty; Integer) { }
        field(10; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, K5, K6, K7, K8) { Clustered = true; }
    }
}

table 88525 "REC FNK K4 Mixed Last"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KC; Code[10]) { }
        field(2; KD; Date) { }
        field(3; KI; Integer) { }
        field(4; KDc; Decimal) { }
        field(5; Qty; Integer) { }
        field(6; Name; Text[20]) { }
    }

    keys
    {
        key(PK; KC, KD, KI, KDc) { Clustered = true; }
    }
}

table 88526 "REC FNK K4 Mixed All"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; KC; Code[10]) { }
        field(2; KD; Date) { }
        field(3; KI; Integer) { }
        field(4; KDc; Decimal) { }
        field(5; Qty; Integer) { }
        field(6; Name; Text[20]) { }
    }

    keys
    {
        key(PK; KC, KD, KI, KDc) { Clustered = true; }
    }
}

table 88527 "REC FNK N2 Base"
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

table 88528 "REC FNK N2 Late"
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

table 88529 "REC FNK N3 Base"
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

table 88530 "REC FNK N3 Late"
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

table 88531 "REC FNK N6 Base"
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

table 88532 "REC FNK N6 First"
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

table 88533 "REC FNK N6 Late"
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

table 88534 "REC FNK N6 All"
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

table 88535 "REC FNK K3 Ext Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

table 88536 "REC FNK K3 Ext Late"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; K2; Integer) { }
        field(3; K3; Integer) { }
        field(4; Qty; Integer) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; K1, K2, K3) { Clustered = true; }
    }
}

tableextension 88516 "REC FNK N2 Base E1" extends "REC FNK N2 Base"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88517 "REC FNK N2 Base E2" extends "REC FNK N2 Base"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88518 "REC FNK N2 Late E1" extends "REC FNK N2 Late"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88519 "REC FNK N2 Late E2" extends "REC FNK N2 Late"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88520 "REC FNK N3 Base E1" extends "REC FNK N3 Base"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88521 "REC FNK N3 Base E2" extends "REC FNK N3 Base"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88522 "REC FNK N3 Base E3" extends "REC FNK N3 Base"
{
    fields
    {
        field(88518; Ex3; Integer) { }
    }
}

tableextension 88523 "REC FNK N3 Late E1" extends "REC FNK N3 Late"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88524 "REC FNK N3 Late E2" extends "REC FNK N3 Late"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88525 "REC FNK N3 Late E3" extends "REC FNK N3 Late"
{
    fields
    {
        field(88518; Ex3; Integer) { }
    }
}

tableextension 88526 "REC FNK N6 Base E1" extends "REC FNK N6 Base"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88527 "REC FNK N6 Base E2" extends "REC FNK N6 Base"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88528 "REC FNK N6 Base E3" extends "REC FNK N6 Base"
{
    fields
    {
        field(88518; Ex3; Integer) { }
    }
}

tableextension 88529 "REC FNK N6 Base E4" extends "REC FNK N6 Base"
{
    fields
    {
        field(88519; Ex4; Integer) { }
    }
}

tableextension 88530 "REC FNK N6 Base E5" extends "REC FNK N6 Base"
{
    fields
    {
        field(88520; Ex5; Integer) { }
    }
}

tableextension 88531 "REC FNK N6 Base E6" extends "REC FNK N6 Base"
{
    fields
    {
        field(88521; Ex6; Integer) { }
    }
}

tableextension 88532 "REC FNK N6 First E1" extends "REC FNK N6 First"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88533 "REC FNK N6 First E2" extends "REC FNK N6 First"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88534 "REC FNK N6 First E3" extends "REC FNK N6 First"
{
    fields
    {
        field(88518; Ex3; Integer) { }
    }
}

tableextension 88535 "REC FNK N6 First E4" extends "REC FNK N6 First"
{
    fields
    {
        field(88519; Ex4; Integer) { }
    }
}

tableextension 88536 "REC FNK N6 First E5" extends "REC FNK N6 First"
{
    fields
    {
        field(88520; Ex5; Integer) { }
    }
}

tableextension 88537 "REC FNK N6 First E6" extends "REC FNK N6 First"
{
    fields
    {
        field(88521; Ex6; Integer) { }
    }
}

tableextension 88538 "REC FNK N6 Late E1" extends "REC FNK N6 Late"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88539 "REC FNK N6 Late E2" extends "REC FNK N6 Late"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88540 "REC FNK N6 Late E3" extends "REC FNK N6 Late"
{
    fields
    {
        field(88518; Ex3; Integer) { }
    }
}

tableextension 88541 "REC FNK N6 Late E4" extends "REC FNK N6 Late"
{
    fields
    {
        field(88519; Ex4; Integer) { }
    }
}

tableextension 88542 "REC FNK N6 Late E5" extends "REC FNK N6 Late"
{
    fields
    {
        field(88520; Ex5; Integer) { }
    }
}

tableextension 88543 "REC FNK N6 Late E6" extends "REC FNK N6 Late"
{
    fields
    {
        field(88521; Ex6; Integer) { }
    }
}

tableextension 88544 "REC FNK N6 All E1" extends "REC FNK N6 All"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88545 "REC FNK N6 All E2" extends "REC FNK N6 All"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88546 "REC FNK N6 All E3" extends "REC FNK N6 All"
{
    fields
    {
        field(88518; Ex3; Integer) { }
    }
}

tableextension 88547 "REC FNK N6 All E4" extends "REC FNK N6 All"
{
    fields
    {
        field(88519; Ex4; Integer) { }
    }
}

tableextension 88548 "REC FNK N6 All E5" extends "REC FNK N6 All"
{
    fields
    {
        field(88520; Ex5; Integer) { }
    }
}

tableextension 88549 "REC FNK N6 All E6" extends "REC FNK N6 All"
{
    fields
    {
        field(88521; Ex6; Integer) { }
    }
}

tableextension 88550 "REC FNK K3 Ext Key E1" extends "REC FNK K3 Ext Key"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88551 "REC FNK K3 Ext Key E2" extends "REC FNK K3 Ext Key"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88552 "REC FNK K3 Ext Late E1" extends "REC FNK K3 Ext Late"
{
    fields
    {
        field(88516; Ex1; Integer) { }
    }
}

tableextension 88553 "REC FNK K3 Ext Late E2" extends "REC FNK K3 Ext Late"
{
    fields
    {
        field(88517; Ex2; Integer) { }
    }
}

tableextension 88557 "REC FNK XM Base E4" extends "REC FNK XM Base"
{
    fields
    {
        field(88519; ExM1; Integer) { }
    }
}

tableextension 88558 "REC FNK XM Base E5" extends "REC FNK XM Base"
{
    fields
    {
        field(88520; ExM2; Integer) { }
    }
}

tableextension 88562 "REC FNK XM B E4" extends "REC FNK XM B"
{
    fields
    {
        field(88519; ExM1; Integer) { }
    }
}

tableextension 88563 "REC FNK XM B E5" extends "REC FNK XM B"
{
    fields
    {
        field(88520; ExM2; Integer) { }
    }
}

tableextension 88567 "REC FNK XM C E4" extends "REC FNK XM C"
{
    fields
    {
        field(88519; ExM1; Integer) { }
    }
}

tableextension 88568 "REC FNK XM C E5" extends "REC FNK XM C"
{
    fields
    {
        field(88520; ExM2; Integer) { }
    }
}

tableextension 88572 "REC FNK XM Late E4" extends "REC FNK XM Late"
{
    fields
    {
        field(88519; ExM1; Integer) { }
    }
}

tableextension 88573 "REC FNK XM Late E5" extends "REC FNK XM Late"
{
    fields
    {
        field(88520; ExM2; Integer) { }
    }
}

tableextension 88577 "REC FNK XM All E4" extends "REC FNK XM All"
{
    fields
    {
        field(88519; ExM1; Integer) { }
    }
}

tableextension 88578 "REC FNK XM All E5" extends "REC FNK XM All"
{
    fields
    {
        field(88520; ExM2; Integer) { }
    }
}

tableextension 88580 "REC FNK X2 Base E2" extends "REC FNK X2 Base"
{
    fields
    {
        field(88517; ExM1; Integer) { }
    }
}

tableextension 88582 "REC FNK X2 Late E2" extends "REC FNK X2 Late"
{
    fields
    {
        field(88517; ExM1; Integer) { }
    }
}

codeunit 88516 "REC FNK Count Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ReadsK3First(var T: Record "REC FNK K3 First"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK3Last(var T: Record "REC FNK K3 Last"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK3Out(var T: Record "REC FNK K3 Out"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK3All(var T: Record "REC FNK K3 All"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK8First(var T: Record "REC FNK K8 First"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(K4)) + ',' + Format(T.FieldNo(K5)) + ',' + Format(T.FieldNo(K6)) + ',' + Format(T.FieldNo(K7)) + ',' + Format(T.FieldNo(K8)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK8Mid(var T: Record "REC FNK K8 Mid"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(K4)) + ',' + Format(T.FieldNo(K5)) + ',' + Format(T.FieldNo(K6)) + ',' + Format(T.FieldNo(K7)) + ',' + Format(T.FieldNo(K8)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK8Last(var T: Record "REC FNK K8 Last"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(K4)) + ',' + Format(T.FieldNo(K5)) + ',' + Format(T.FieldNo(K6)) + ',' + Format(T.FieldNo(K7)) + ',' + Format(T.FieldNo(K8)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK8Out(var T: Record "REC FNK K8 Out"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(K4)) + ',' + Format(T.FieldNo(K5)) + ',' + Format(T.FieldNo(K6)) + ',' + Format(T.FieldNo(K7)) + ',' + Format(T.FieldNo(K8)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK8All(var T: Record "REC FNK K8 All"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(K4)) + ',' + Format(T.FieldNo(K5)) + ',' + Format(T.FieldNo(K6)) + ',' + Format(T.FieldNo(K7)) + ',' + Format(T.FieldNo(K8)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK4MixedLast(var T: Record "REC FNK K4 Mixed Last"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(KC)) + ',' + Format(T.FieldNo(KD)) + ',' + Format(T.FieldNo(KI)) + ',' + Format(T.FieldNo(KDc)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(KC) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK4MixedAll(var T: Record "REC FNK K4 Mixed All"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(KC)) + ',' + Format(T.FieldNo(KD)) + ',' + Format(T.FieldNo(KI)) + ',' + Format(T.FieldNo(KDc)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ' name=' + T.FieldName(KC) + '/' + T.FieldCaption(Name) + '/' + T.FieldName(Name) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN2Base(var T: Record "REC FNK N2 Base"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex2) + '/' + T.FieldName(Ex2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN2Late(var T: Record "REC FNK N2 Late"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex2) + '/' + T.FieldName(Ex2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN3Base(var T: Record "REC FNK N3 Base"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ',' + Format(T.FieldNo(Ex3)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex3) + '/' + T.FieldName(Ex3) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN3Late(var T: Record "REC FNK N3 Late"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ',' + Format(T.FieldNo(Ex3)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex3) + '/' + T.FieldName(Ex3) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN6Base(var T: Record "REC FNK N6 Base"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ',' + Format(T.FieldNo(Ex3)) + ',' + Format(T.FieldNo(Ex4)) + ',' + Format(T.FieldNo(Ex5)) + ',' + Format(T.FieldNo(Ex6)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex6) + '/' + T.FieldName(Ex6) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN6First(var T: Record "REC FNK N6 First"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ',' + Format(T.FieldNo(Ex3)) + ',' + Format(T.FieldNo(Ex4)) + ',' + Format(T.FieldNo(Ex5)) + ',' + Format(T.FieldNo(Ex6)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex6) + '/' + T.FieldName(Ex6) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN6Late(var T: Record "REC FNK N6 Late"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ',' + Format(T.FieldNo(Ex3)) + ',' + Format(T.FieldNo(Ex4)) + ',' + Format(T.FieldNo(Ex5)) + ',' + Format(T.FieldNo(Ex6)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex6) + '/' + T.FieldName(Ex6) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsN6All(var T: Record "REC FNK N6 All"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ',' + Format(T.FieldNo(Ex3)) + ',' + Format(T.FieldNo(Ex4)) + ',' + Format(T.FieldNo(Ex5)) + ',' + Format(T.FieldNo(Ex6)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(Ex6) + '/' + T.FieldName(Ex6) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK3ExtKey(var T: Record "REC FNK K3 Ext Key"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Ex2) + '/' + T.FieldName(Ex2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsK3ExtLate(var T: Record "REC FNK K3 Ext Late"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(Ex1)) + ',' + Format(T.FieldNo(Ex2)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(Ex2) + '/' + T.FieldName(Ex2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsXMBase(var T: Record "REC FNK XM Base"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExB1)) + ',' + Format(T.FieldNo(ExB2)) + ',' + Format(T.FieldNo(ExC1)) + ',' + Format(T.FieldNo(ExM1)) + ',' + Format(T.FieldNo(ExM2)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExM2) + '/' + T.FieldName(ExM2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsXMB(var T: Record "REC FNK XM B"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExB1)) + ',' + Format(T.FieldNo(ExB2)) + ',' + Format(T.FieldNo(ExC1)) + ',' + Format(T.FieldNo(ExM1)) + ',' + Format(T.FieldNo(ExM2)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExM2) + '/' + T.FieldName(ExM2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsXMC(var T: Record "REC FNK XM C"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExB1)) + ',' + Format(T.FieldNo(ExB2)) + ',' + Format(T.FieldNo(ExC1)) + ',' + Format(T.FieldNo(ExM1)) + ',' + Format(T.FieldNo(ExM2)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExM2) + '/' + T.FieldName(ExM2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsXMLate(var T: Record "REC FNK XM Late"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExB1)) + ',' + Format(T.FieldNo(ExB2)) + ',' + Format(T.FieldNo(ExC1)) + ',' + Format(T.FieldNo(ExM1)) + ',' + Format(T.FieldNo(ExM2)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExM2) + '/' + T.FieldName(ExM2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsXMAll(var T: Record "REC FNK XM All"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(Id)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExB1)) + ',' + Format(T.FieldNo(ExB2)) + ',' + Format(T.FieldNo(ExC1)) + ',' + Format(T.FieldNo(ExM1)) + ',' + Format(T.FieldNo(ExM2)) + ' name=' + T.FieldName(Id) + '/' + T.FieldCaption(ExM2) + '/' + T.FieldName(ExM2) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsX2Base(var T: Record "REC FNK X2 Base"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExC1)) + ',' + Format(T.FieldNo(ExM1)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(ExM1) + '/' + T.FieldName(ExM1) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    local procedure ReadsX2Late(var T: Record "REC FNK X2 Late"): Text
    var
        Group: Integer;
        InGroup1: Text;
    begin
        Group := T.FilterGroup();
        T.FilterGroup(1);
        InGroup1 := T.GetFilters();
        T.FilterGroup(Group);
        exit('no=' + Format(T.FieldNo(K1)) + ',' + Format(T.FieldNo(K2)) + ',' + Format(T.FieldNo(K3)) + ',' + Format(T.FieldNo(Qty)) + ',' + Format(T.FieldNo(Name)) + ',' + Format(T.FieldNo(ExC1)) + ',' + Format(T.FieldNo(ExM1)) + ' name=' + T.FieldName(K1) + '/' + T.FieldCaption(ExM1) + '/' + T.FieldName(ExM1) + ' table=' + T.TableName() + '/' + T.TableCaption()
            + ' g=' + Format(Group) + ' f1=[' + InGroup1 + '] f0=[' + T.GetFilters() + ']');
    end;

    [Test]
    procedure K3First()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K3 First";
        R: Record "REC FNK K3 First";
        Fresh: Record "REC FNK K3 First";
    begin
        Observer.Observe('fresh before', ReadsK3First(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK3First(R));
        S.FilterGroup(1);
        S.SetRange(K1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK3First(S));
        Observer.Observe('reader', ReadsK3First(R));
        Observer.Observe('fresh', ReadsK3First(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK3First(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 First/REC FNK K3 First g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 First/REC FNK K3 First g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 First/REC FNK K3 First g=0 f1=[K1: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 First/REC FNK K3 First g=0 f1=[K1: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 First/REC FNK K3 First g=0 f1=[K1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 First/REC FNK K3 First g=1 f1=[K1: 5] f0=[K1: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K3Last()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K3 Last";
        R: Record "REC FNK K3 Last";
        Fresh: Record "REC FNK K3 Last";
    begin
        Observer.Observe('fresh before', ReadsK3Last(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK3Last(R));
        S.FilterGroup(1);
        S.SetRange(K3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK3Last(S));
        Observer.Observe('reader', ReadsK3Last(R));
        Observer.Observe('fresh', ReadsK3Last(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK3Last(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Last/REC FNK K3 Last g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Last/REC FNK K3 Last g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Last/REC FNK K3 Last g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Last/REC FNK K3 Last g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Last/REC FNK K3 Last g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Last/REC FNK K3 Last g=1 f1=[K3: 5] f0=[K3: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K3Out()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K3 Out";
        R: Record "REC FNK K3 Out";
        Fresh: Record "REC FNK K3 Out";
    begin
        Observer.Observe('fresh before', ReadsK3Out(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK3Out(R));
        S.FilterGroup(1);
        S.SetRange(Qty, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK3Out(S));
        Observer.Observe('reader', ReadsK3Out(R));
        Observer.Observe('fresh', ReadsK3Out(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK3Out(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Out/REC FNK K3 Out g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Out/REC FNK K3 Out g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Out/REC FNK K3 Out g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Out/REC FNK K3 Out g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Out/REC FNK K3 Out g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 Out/REC FNK K3 Out g=1 f1=[Qty: 5] f0=[Qty: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K3All()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K3 All";
        R: Record "REC FNK K3 All";
        Fresh: Record "REC FNK K3 All";
    begin
        Observer.Observe('fresh before', ReadsK3All(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK3All(R));
        S.FilterGroup(1);
        S.SetRange(K1, 5);
        S.SetRange(K2, 5);
        S.SetRange(K3, 5);
        S.SetRange(Qty, 5);
        S.SetFilter(Name, 'A*');
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK3All(S));
        Observer.Observe('reader', ReadsK3All(R));
        Observer.Observe('fresh', ReadsK3All(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK3All(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 All/REC FNK K3 All g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 All/REC FNK K3 All g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 All/REC FNK K3 All g=0 f1=[K1: 5, K2: 5, K3: 5, Qty: 5, Name: A*] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 All/REC FNK K3 All g=0 f1=[K1: 5, K2: 5, K3: 5, Qty: 5, Name: A*] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 All/REC FNK K3 All g=0 f1=[K1: 5, K2: 5, K3: 5, Qty: 5, Name: A*] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5 name=K1/Name/Name table=REC FNK K3 All/REC FNK K3 All g=1 f1=[K1: 5, K2: 5, K3: 5, Qty: 5, Name: A*] f0=[K1: 5, K2: 5, K3: 5, Qty: 5, Name: A*]');
        Observer.Verify();
    end;

    [Test]
    procedure K8First()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K8 First";
        R: Record "REC FNK K8 First";
        Fresh: Record "REC FNK K8 First";
    begin
        Observer.Observe('fresh before', ReadsK8First(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK8First(R));
        S.FilterGroup(1);
        S.SetRange(K1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK8First(S));
        Observer.Observe('reader', ReadsK8First(R));
        Observer.Observe('fresh', ReadsK8First(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK8First(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 First/REC FNK K8 First g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 First/REC FNK K8 First g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 First/REC FNK K8 First g=0 f1=[K1: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 First/REC FNK K8 First g=0 f1=[K1: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 First/REC FNK K8 First g=0 f1=[K1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 First/REC FNK K8 First g=1 f1=[K1: 5] f0=[K1: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K8Mid()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K8 Mid";
        R: Record "REC FNK K8 Mid";
        Fresh: Record "REC FNK K8 Mid";
    begin
        Observer.Observe('fresh before', ReadsK8Mid(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK8Mid(R));
        S.FilterGroup(1);
        S.SetRange(K4, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK8Mid(S));
        Observer.Observe('reader', ReadsK8Mid(R));
        Observer.Observe('fresh', ReadsK8Mid(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK8Mid(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Mid/REC FNK K8 Mid g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Mid/REC FNK K8 Mid g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Mid/REC FNK K8 Mid g=0 f1=[K4: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Mid/REC FNK K8 Mid g=0 f1=[K4: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Mid/REC FNK K8 Mid g=0 f1=[K4: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Mid/REC FNK K8 Mid g=1 f1=[K4: 5] f0=[K4: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K8Last()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K8 Last";
        R: Record "REC FNK K8 Last";
        Fresh: Record "REC FNK K8 Last";
    begin
        Observer.Observe('fresh before', ReadsK8Last(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK8Last(R));
        S.FilterGroup(1);
        S.SetRange(K8, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK8Last(S));
        Observer.Observe('reader', ReadsK8Last(R));
        Observer.Observe('fresh', ReadsK8Last(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK8Last(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Last/REC FNK K8 Last g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Last/REC FNK K8 Last g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Last/REC FNK K8 Last g=0 f1=[K8: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Last/REC FNK K8 Last g=0 f1=[K8: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Last/REC FNK K8 Last g=0 f1=[K8: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Last/REC FNK K8 Last g=1 f1=[K8: 5] f0=[K8: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K8Out()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K8 Out";
        R: Record "REC FNK K8 Out";
        Fresh: Record "REC FNK K8 Out";
    begin
        Observer.Observe('fresh before', ReadsK8Out(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK8Out(R));
        S.FilterGroup(1);
        S.SetRange(Qty, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK8Out(S));
        Observer.Observe('reader', ReadsK8Out(R));
        Observer.Observe('fresh', ReadsK8Out(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK8Out(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Out/REC FNK K8 Out g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Out/REC FNK K8 Out g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Out/REC FNK K8 Out g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Out/REC FNK K8 Out g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Out/REC FNK K8 Out g=0 f1=[Qty: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 Out/REC FNK K8 Out g=1 f1=[Qty: 5] f0=[Qty: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K8All()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K8 All";
        R: Record "REC FNK K8 All";
        Fresh: Record "REC FNK K8 All";
    begin
        Observer.Observe('fresh before', ReadsK8All(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK8All(R));
        S.FilterGroup(1);
        S.SetRange(K1, 5);
        S.SetRange(K2, 5);
        S.SetRange(K3, 5);
        S.SetRange(K4, 5);
        S.SetRange(K5, 5);
        S.SetRange(K6, 5);
        S.SetRange(K7, 5);
        S.SetRange(K8, 5);
        S.SetRange(Qty, 5);
        S.SetFilter(Name, 'A*');
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK8All(S));
        Observer.Observe('reader', ReadsK8All(R));
        Observer.Observe('fresh', ReadsK8All(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK8All(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 All/REC FNK K8 All g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 All/REC FNK K8 All g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 All/REC FNK K8 All g=0 f1=[K1: 5, K2: 5, K3: 5, K4: 5, K5: 5, K6: 5, K7: 5, K8: 5, Qty: 5, Name: A*] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 All/REC FNK K8 All g=0 f1=[K1: 5, K2: 5, K3: 5, K4: 5, K5: 5, K6: 5, K7: 5, K8: 5, Qty: 5, Name: A*] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 All/REC FNK K8 All g=0 f1=[K1: 5, K2: 5, K3: 5, K4: 5, K5: 5, K6: 5, K7: 5, K8: 5, Qty: 5, Name: A*] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,6,7,8,9,10 name=K1/Name/Name table=REC FNK K8 All/REC FNK K8 All g=1 f1=[K1: 5, K2: 5, K3: 5, K4: 5, K5: 5, K6: 5, K7: 5, K8: 5, Qty: 5, Name: A*] f0=[K1: 5, K2: 5, K3: 5, K4: 5, K5: 5, K6: 5, K7: 5, K8: 5, Qty: 5, Name: A*]');
        Observer.Verify();
    end;

    [Test]
    procedure K4MixedLast()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K4 Mixed Last";
        R: Record "REC FNK K4 Mixed Last";
        Fresh: Record "REC FNK K4 Mixed Last";
    begin
        Observer.Observe('fresh before', ReadsK4MixedLast(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK4MixedLast(R));
        S.FilterGroup(1);
        S.SetRange(KDc, 1.5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK4MixedLast(S));
        Observer.Observe('reader', ReadsK4MixedLast(R));
        Observer.Observe('fresh', ReadsK4MixedLast(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK4MixedLast(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed Last/REC FNK K4 Mixed Last g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed Last/REC FNK K4 Mixed Last g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed Last/REC FNK K4 Mixed Last g=0 f1=[KDc: 1.5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed Last/REC FNK K4 Mixed Last g=0 f1=[KDc: 1.5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed Last/REC FNK K4 Mixed Last g=0 f1=[KDc: 1.5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed Last/REC FNK K4 Mixed Last g=1 f1=[KDc: 1.5] f0=[KDc: 1.5]');
        Observer.Verify();
    end;

    [Test]
    procedure K4MixedAll()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K4 Mixed All";
        R: Record "REC FNK K4 Mixed All";
        Fresh: Record "REC FNK K4 Mixed All";
    begin
        Observer.Observe('fresh before', ReadsK4MixedAll(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK4MixedAll(R));
        S.FilterGroup(1);
        S.SetRange(KC, 'AB');
        S.SetRange(KD, 20260101D);
        S.SetRange(KI, 5);
        S.SetRange(KDc, 1.5);
        S.SetRange(Qty, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK4MixedAll(S));
        Observer.Observe('reader', ReadsK4MixedAll(R));
        Observer.Observe('fresh', ReadsK4MixedAll(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK4MixedAll(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed All/REC FNK K4 Mixed All g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed All/REC FNK K4 Mixed All g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed All/REC FNK K4 Mixed All g=0 f1=[KC: AB, KD: 01/01/26, KI: 5, KDc: 1.5, Qty: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed All/REC FNK K4 Mixed All g=0 f1=[KC: AB, KD: 01/01/26, KI: 5, KDc: 1.5, Qty: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed All/REC FNK K4 Mixed All g=0 f1=[KC: AB, KD: 01/01/26, KI: 5, KDc: 1.5, Qty: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,6 name=KC/Name/Name table=REC FNK K4 Mixed All/REC FNK K4 Mixed All g=1 f1=[KC: AB, KD: 01/01/26, KI: 5, KDc: 1.5, Qty: 5] f0=[KC: AB, KD: 01/01/26, KI: 5, KDc: 1.5, Qty: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N2Base()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N2 Base";
        R: Record "REC FNK N2 Base";
        Fresh: Record "REC FNK N2 Base";
    begin
        Observer.Observe('fresh before', ReadsN2Base(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN2Base(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN2Base(S));
        Observer.Observe('reader', ReadsN2Base(R));
        Observer.Observe('fresh', ReadsN2Base(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN2Base(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Base/REC FNK N2 Base g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Base/REC FNK N2 Base g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Base/REC FNK N2 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Base/REC FNK N2 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Base/REC FNK N2 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Base/REC FNK N2 Base g=1 f1=[Id: 5] f0=[Id: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N2Late()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N2 Late";
        R: Record "REC FNK N2 Late";
        Fresh: Record "REC FNK N2 Late";
    begin
        Observer.Observe('fresh before', ReadsN2Late(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN2Late(R));
        S.FilterGroup(1);
        S.SetRange(Ex2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN2Late(S));
        Observer.Observe('reader', ReadsN2Late(R));
        Observer.Observe('fresh', ReadsN2Late(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN2Late(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Late/REC FNK N2 Late g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Late/REC FNK N2 Late g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Late/REC FNK N2 Late g=0 f1=[Ex2: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Late/REC FNK N2 Late g=0 f1=[Ex2: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Late/REC FNK N2 Late g=0 f1=[Ex2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517 name=Id/Ex2/Ex2 table=REC FNK N2 Late/REC FNK N2 Late g=1 f1=[Ex2: 5] f0=[Ex2: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N3Base()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N3 Base";
        R: Record "REC FNK N3 Base";
        Fresh: Record "REC FNK N3 Base";
    begin
        Observer.Observe('fresh before', ReadsN3Base(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN3Base(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN3Base(S));
        Observer.Observe('reader', ReadsN3Base(R));
        Observer.Observe('fresh', ReadsN3Base(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN3Base(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Base/REC FNK N3 Base g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Base/REC FNK N3 Base g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Base/REC FNK N3 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Base/REC FNK N3 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Base/REC FNK N3 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Base/REC FNK N3 Base g=1 f1=[Id: 5] f0=[Id: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N3Late()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N3 Late";
        R: Record "REC FNK N3 Late";
        Fresh: Record "REC FNK N3 Late";
    begin
        Observer.Observe('fresh before', ReadsN3Late(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN3Late(R));
        S.FilterGroup(1);
        S.SetRange(Ex3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN3Late(S));
        Observer.Observe('reader', ReadsN3Late(R));
        Observer.Observe('fresh', ReadsN3Late(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN3Late(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Late/REC FNK N3 Late g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Late/REC FNK N3 Late g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Late/REC FNK N3 Late g=0 f1=[Ex3: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Late/REC FNK N3 Late g=0 f1=[Ex3: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Late/REC FNK N3 Late g=0 f1=[Ex3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518 name=Id/Ex3/Ex3 table=REC FNK N3 Late/REC FNK N3 Late g=1 f1=[Ex3: 5] f0=[Ex3: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N6Base()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N6 Base";
        R: Record "REC FNK N6 Base";
        Fresh: Record "REC FNK N6 Base";
    begin
        Observer.Observe('fresh before', ReadsN6Base(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN6Base(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN6Base(S));
        Observer.Observe('reader', ReadsN6Base(R));
        Observer.Observe('fresh', ReadsN6Base(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN6Base(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Base/REC FNK N6 Base g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Base/REC FNK N6 Base g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Base/REC FNK N6 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Base/REC FNK N6 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Base/REC FNK N6 Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Base/REC FNK N6 Base g=1 f1=[Id: 5] f0=[Id: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N6First()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N6 First";
        R: Record "REC FNK N6 First";
        Fresh: Record "REC FNK N6 First";
    begin
        Observer.Observe('fresh before', ReadsN6First(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN6First(R));
        S.FilterGroup(1);
        S.SetRange(Ex1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN6First(S));
        Observer.Observe('reader', ReadsN6First(R));
        Observer.Observe('fresh', ReadsN6First(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN6First(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 First/REC FNK N6 First g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 First/REC FNK N6 First g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 First/REC FNK N6 First g=0 f1=[Ex1: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 First/REC FNK N6 First g=0 f1=[Ex1: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 First/REC FNK N6 First g=0 f1=[Ex1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 First/REC FNK N6 First g=1 f1=[Ex1: 5] f0=[Ex1: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N6Late()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N6 Late";
        R: Record "REC FNK N6 Late";
        Fresh: Record "REC FNK N6 Late";
    begin
        Observer.Observe('fresh before', ReadsN6Late(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN6Late(R));
        S.FilterGroup(1);
        S.SetRange(Ex6, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN6Late(S));
        Observer.Observe('reader', ReadsN6Late(R));
        Observer.Observe('fresh', ReadsN6Late(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN6Late(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Late/REC FNK N6 Late g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Late/REC FNK N6 Late g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Late/REC FNK N6 Late g=0 f1=[Ex6: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Late/REC FNK N6 Late g=0 f1=[Ex6: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Late/REC FNK N6 Late g=0 f1=[Ex6: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 Late/REC FNK N6 Late g=1 f1=[Ex6: 5] f0=[Ex6: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure N6All()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK N6 All";
        R: Record "REC FNK N6 All";
        Fresh: Record "REC FNK N6 All";
    begin
        Observer.Observe('fresh before', ReadsN6All(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsN6All(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.SetRange(Qty, 5);
        S.SetFilter(Name, 'A*');
        S.SetRange(Ex1, 5);
        S.SetRange(Ex2, 5);
        S.SetRange(Ex3, 5);
        S.SetRange(Ex4, 5);
        S.SetRange(Ex5, 5);
        S.SetRange(Ex6, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsN6All(S));
        Observer.Observe('reader', ReadsN6All(R));
        Observer.Observe('fresh', ReadsN6All(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsN6All(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 All/REC FNK N6 All g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 All/REC FNK N6 All g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 All/REC FNK N6 All g=0 f1=[Id: 5, Qty: 5, Name: A*, Ex1: 5, Ex2: 5, Ex3: 5, Ex4: 5, Ex5: 5, Ex6: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 All/REC FNK N6 All g=0 f1=[Id: 5, Qty: 5, Name: A*, Ex1: 5, Ex2: 5, Ex3: 5, Ex4: 5, Ex5: 5, Ex6: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 All/REC FNK N6 All g=0 f1=[Id: 5, Qty: 5, Name: A*, Ex1: 5, Ex2: 5, Ex3: 5, Ex4: 5, Ex5: 5, Ex6: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520,88521 name=Id/Ex6/Ex6 table=REC FNK N6 All/REC FNK N6 All g=1 f1=[Id: 5, Qty: 5, Name: A*, Ex1: 5, Ex2: 5, Ex3: 5, Ex4: 5, Ex5: 5, Ex6: 5] f0=[Id: 5, Qty: 5, Name: A*, Ex1: 5, Ex2: 5, Ex3: 5, Ex4: 5, Ex5: 5, Ex6: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K3ExtKey()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K3 Ext Key";
        R: Record "REC FNK K3 Ext Key";
        Fresh: Record "REC FNK K3 Ext Key";
    begin
        Observer.Observe('fresh before', ReadsK3ExtKey(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK3ExtKey(R));
        S.FilterGroup(1);
        S.SetRange(K3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK3ExtKey(S));
        Observer.Observe('reader', ReadsK3ExtKey(R));
        Observer.Observe('fresh', ReadsK3ExtKey(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK3ExtKey(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Key/REC FNK K3 Ext Key g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Key/REC FNK K3 Ext Key g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Key/REC FNK K3 Ext Key g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Key/REC FNK K3 Ext Key g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Key/REC FNK K3 Ext Key g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Key/REC FNK K3 Ext Key g=1 f1=[K3: 5] f0=[K3: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure K3ExtLate()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK K3 Ext Late";
        R: Record "REC FNK K3 Ext Late";
        Fresh: Record "REC FNK K3 Ext Late";
    begin
        Observer.Observe('fresh before', ReadsK3ExtLate(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsK3ExtLate(R));
        S.FilterGroup(1);
        S.SetRange(Ex2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsK3ExtLate(S));
        Observer.Observe('reader', ReadsK3ExtLate(R));
        Observer.Observe('fresh', ReadsK3ExtLate(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsK3ExtLate(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Late/REC FNK K3 Ext Late g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Late/REC FNK K3 Ext Late g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Late/REC FNK K3 Ext Late g=0 f1=[Ex2: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Late/REC FNK K3 Ext Late g=0 f1=[Ex2: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Late/REC FNK K3 Ext Late g=0 f1=[Ex2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,88516,88517 name=K1/Ex2/Ex2 table=REC FNK K3 Ext Late/REC FNK K3 Ext Late g=1 f1=[Ex2: 5] f0=[Ex2: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure XMBase()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK XM Base";
        R: Record "REC FNK XM Base";
        Fresh: Record "REC FNK XM Base";
    begin
        Observer.Observe('fresh before', ReadsXMBase(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsXMBase(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsXMBase(S));
        Observer.Observe('reader', ReadsXMBase(R));
        Observer.Observe('fresh', ReadsXMBase(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsXMBase(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Base/REC FNK XM Base g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Base/REC FNK XM Base g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Base/REC FNK XM Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Base/REC FNK XM Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Base/REC FNK XM Base g=0 f1=[Id: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Base/REC FNK XM Base g=1 f1=[Id: 5] f0=[Id: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure XMB()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK XM B";
        R: Record "REC FNK XM B";
        Fresh: Record "REC FNK XM B";
    begin
        Observer.Observe('fresh before', ReadsXMB(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsXMB(R));
        S.FilterGroup(1);
        S.SetRange(ExB1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsXMB(S));
        Observer.Observe('reader', ReadsXMB(R));
        Observer.Observe('fresh', ReadsXMB(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsXMB(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM B/REC FNK XM B g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM B/REC FNK XM B g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM B/REC FNK XM B g=0 f1=[ExB1: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM B/REC FNK XM B g=0 f1=[ExB1: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM B/REC FNK XM B g=0 f1=[ExB1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM B/REC FNK XM B g=1 f1=[ExB1: 5] f0=[ExB1: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure XMC()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK XM C";
        R: Record "REC FNK XM C";
        Fresh: Record "REC FNK XM C";
    begin
        Observer.Observe('fresh before', ReadsXMC(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsXMC(R));
        S.FilterGroup(1);
        S.SetRange(ExC1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsXMC(S));
        Observer.Observe('reader', ReadsXMC(R));
        Observer.Observe('fresh', ReadsXMC(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsXMC(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM C/REC FNK XM C g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM C/REC FNK XM C g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM C/REC FNK XM C g=0 f1=[ExC1: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM C/REC FNK XM C g=0 f1=[ExC1: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM C/REC FNK XM C g=0 f1=[ExC1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM C/REC FNK XM C g=1 f1=[ExC1: 5] f0=[ExC1: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure XMLate()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK XM Late";
        R: Record "REC FNK XM Late";
        Fresh: Record "REC FNK XM Late";
    begin
        Observer.Observe('fresh before', ReadsXMLate(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsXMLate(R));
        S.FilterGroup(1);
        S.SetRange(ExM2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsXMLate(S));
        Observer.Observe('reader', ReadsXMLate(R));
        Observer.Observe('fresh', ReadsXMLate(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsXMLate(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Late/REC FNK XM Late g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Late/REC FNK XM Late g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Late/REC FNK XM Late g=0 f1=[ExM2: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Late/REC FNK XM Late g=0 f1=[ExM2: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Late/REC FNK XM Late g=0 f1=[ExM2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM Late/REC FNK XM Late g=1 f1=[ExM2: 5] f0=[ExM2: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure XMAll()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK XM All";
        R: Record "REC FNK XM All";
        Fresh: Record "REC FNK XM All";
    begin
        Observer.Observe('fresh before', ReadsXMAll(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsXMAll(R));
        S.FilterGroup(1);
        S.SetRange(Id, 5);
        S.SetRange(Qty, 5);
        S.SetFilter(Name, 'A*');
        S.SetRange(ExB1, 5);
        S.SetRange(ExB2, 5);
        S.SetRange(ExC1, 5);
        S.SetRange(ExM1, 5);
        S.SetRange(ExM2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsXMAll(S));
        Observer.Observe('reader', ReadsXMAll(R));
        Observer.Observe('fresh', ReadsXMAll(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsXMAll(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM All/REC FNK XM All g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM All/REC FNK XM All g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM All/REC FNK XM All g=0 f1=[Id: 5, Qty: 5, Name: A*, ExB1: 5, ExB2: 5, ExC1: 5, ExM1: 5, ExM2: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM All/REC FNK XM All g=0 f1=[Id: 5, Qty: 5, Name: A*, ExB1: 5, ExB2: 5, ExC1: 5, ExM1: 5, ExM2: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM All/REC FNK XM All g=0 f1=[Id: 5, Qty: 5, Name: A*, ExB1: 5, ExB2: 5, ExC1: 5, ExM1: 5, ExM2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,88516,88517,88518,88519,88520 name=Id/ExM2/ExM2 table=REC FNK XM All/REC FNK XM All g=1 f1=[Id: 5, Qty: 5, Name: A*, ExB1: 5, ExB2: 5, ExC1: 5, ExM1: 5, ExM2: 5] f0=[Id: 5, Qty: 5, Name: A*, ExB1: 5, ExB2: 5, ExC1: 5, ExM1: 5, ExM2: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure X2Base()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK X2 Base";
        R: Record "REC FNK X2 Base";
        Fresh: Record "REC FNK X2 Base";
    begin
        Observer.Observe('fresh before', ReadsX2Base(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsX2Base(R));
        S.FilterGroup(1);
        S.SetRange(K3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsX2Base(S));
        Observer.Observe('reader', ReadsX2Base(R));
        Observer.Observe('fresh', ReadsX2Base(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsX2Base(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Base/REC FNK X2 Base g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Base/REC FNK X2 Base g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Base/REC FNK X2 Base g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Base/REC FNK X2 Base g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Base/REC FNK X2 Base g=0 f1=[K3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Base/REC FNK X2 Base g=1 f1=[K3: 5] f0=[K3: 5]');
        Observer.Verify();
    end;

    [Test]
    procedure X2Late()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK X2 Late";
        R: Record "REC FNK X2 Late";
        Fresh: Record "REC FNK X2 Late";
    begin
        Observer.Observe('fresh before', ReadsX2Late(Fresh));
        if R.FindFirst() then;
        Observer.Observe('reader before', ReadsX2Late(R));
        S.FilterGroup(1);
        S.SetRange(ExM1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadsX2Late(S));
        Observer.Observe('reader', ReadsX2Late(R));
        Observer.Observe('fresh', ReadsX2Late(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadsX2Late(Fresh));
        Fresh.FilterGroup(0);
        Observer.Expect('fresh before', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Late/REC FNK X2 Late g=0 f1=[] f0=[]');
        Observer.Expect('reader before', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Late/REC FNK X2 Late g=0 f1=[] f0=[]');
        Observer.Expect('setter', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Late/REC FNK X2 Late g=0 f1=[ExM1: 5] f0=[]');
        Observer.Expect('reader', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Late/REC FNK X2 Late g=0 f1=[ExM1: 5] f0=[]');
        Observer.Expect('fresh', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Late/REC FNK X2 Late g=0 f1=[ExM1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=1,2,3,4,5,88516,88517 name=K1/ExM1/ExM1 table=REC FNK X2 Late/REC FNK X2 Late g=1 f1=[ExM1: 5] f0=[ExM1: 5]');
        Observer.Verify();
    end;
}

tableextension 75000 "REC FNK CT One Trig 1 E1" extends "REC FNK CT One Trig 1"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75002 "REC FNK CT One Trig 2 E1" extends "REC FNK CT One Trig 2"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75003 "REC FNK CT One Trig 2 E2" extends "REC FNK CT One Trig 2"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 75004 "REC FNK CT One Trig 3 E1" extends "REC FNK CT One Trig 3"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75005 "REC FNK CT One Trig 3 E2" extends "REC FNK CT One Trig 3"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 75006 "REC FNK CT One Trig 3 E3" extends "REC FNK CT One Trig 3"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

tableextension 75007 "REC FNK CT One Trig 5 E1" extends "REC FNK CT One Trig 5"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75008 "REC FNK CT One Trig 5 E2" extends "REC FNK CT One Trig 5"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 75009 "REC FNK CT One Trig 5 E3" extends "REC FNK CT One Trig 5"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

tableextension 75010 "REC FNK CT One Trig 5 E4" extends "REC FNK CT One Trig 5"
{
    fields
    {
        field(88534; X4; Integer) { }
    }
}

tableextension 75011 "REC FNK CT One Trig 5 E5" extends "REC FNK CT One Trig 5"
{
    fields
    {
        field(88535; X5; Integer) { }
    }
}

tableextension 75012 "REC FNK CT One ExtTrig 1 E1" extends "REC FNK CT One ExtTrig 1"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75013 "REC FNK CT One ExtTrig 2 E1" extends "REC FNK CT One ExtTrig 2"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75014 "REC FNK CT One ExtTrig 2 E2" extends "REC FNK CT One ExtTrig 2"
{
    fields
    {
        field(88532; X2; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75015 "REC FNK CT One ExtTrig 3 E1" extends "REC FNK CT One ExtTrig 3"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75016 "REC FNK CT One ExtTrig 3 E2" extends "REC FNK CT One ExtTrig 3"
{
    fields
    {
        field(88532; X2; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75017 "REC FNK CT One ExtTrig 3 E3" extends "REC FNK CT One ExtTrig 3"
{
    fields
    {
        field(88533; X3; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75018 "REC FNK CT One ExtTrig 5 E1" extends "REC FNK CT One ExtTrig 5"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75019 "REC FNK CT One ExtTrig 5 E2" extends "REC FNK CT One ExtTrig 5"
{
    fields
    {
        field(88532; X2; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75020 "REC FNK CT One ExtTrig 5 E3" extends "REC FNK CT One ExtTrig 5"
{
    fields
    {
        field(88533; X3; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75021 "REC FNK CT One ExtTrig 5 E4" extends "REC FNK CT One ExtTrig 5"
{
    fields
    {
        field(88534; X4; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75022 "REC FNK CT One ExtTrig 5 E5" extends "REC FNK CT One ExtTrig 5"
{
    fields
    {
        field(88535; X5; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75023 "REC FNK CT One Sub 1 E1" extends "REC FNK CT One Sub 1"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75024 "REC FNK CT One Sub 2 E1" extends "REC FNK CT One Sub 2"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75025 "REC FNK CT One Sub 2 E2" extends "REC FNK CT One Sub 2"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 75026 "REC FNK CT One Sub 3 E1" extends "REC FNK CT One Sub 3"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75027 "REC FNK CT One Sub 3 E2" extends "REC FNK CT One Sub 3"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 75028 "REC FNK CT One Sub 3 E3" extends "REC FNK CT One Sub 3"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

tableextension 75029 "REC FNK CT One Sub 5 E1" extends "REC FNK CT One Sub 5"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 75030 "REC FNK CT One Sub 5 E2" extends "REC FNK CT One Sub 5"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 75031 "REC FNK CT One Sub 5 E3" extends "REC FNK CT One Sub 5"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

tableextension 75032 "REC FNK CT One Sub 5 E4" extends "REC FNK CT One Sub 5"
{
    fields
    {
        field(88534; X4; Integer) { }
    }
}

tableextension 75033 "REC FNK CT One Sub 5 E5" extends "REC FNK CT One Sub 5"
{
    fields
    {
        field(88535; X5; Integer) { }
    }
}

tableextension 75034 "REC FNK CT Many Trig 3 E3" extends "REC FNK CT Many Trig 3"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

tableextension 75035 "REC FNK CT Many Trig 5 E3" extends "REC FNK CT Many Trig 5"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

tableextension 75036 "REC FNK CT Many ExtTrig 3 E3" extends "REC FNK CT Many ExtTrig 3"
{
    fields
    {
        field(88533; X3; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75037 "REC FNK CT Many ExtTrig 5 E3" extends "REC FNK CT Many ExtTrig 5"
{
    fields
    {
        field(88533; X3; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 75038 "REC FNK CT Many Sub 3 E3" extends "REC FNK CT Many Sub 3"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

tableextension 75039 "REC FNK CT Many Sub 5 E3" extends "REC FNK CT Many Sub 5"
{
    fields
    {
        field(88533; X3; Integer) { }
    }
}

codeunit 75000 "REC FNK CT Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT One Sub 1", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SOne1()
    begin
        Error('ran');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT One Sub 2", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SOne2()
    begin
        Error('ran');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT One Sub 3", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SOne3()
    begin
        Error('ran');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT One Sub 5", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SOne5()
    begin
        Error('ran');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT Many Sub 1", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SMany1()
    begin
        Error('ran');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT Many Sub 2", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SMany2()
    begin
        Error('ran');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT Many Sub 3", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SMany3()
    begin
        Error('ran');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FNK CT Many Sub 5", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SMany5()
    begin
        Error('ran');
    end;
}

// The definition reads on a table of 1, 2, 3 and 5 table extensions that holds code: a trigger of the table (Trig), a trigger of every
// extension (ExtTrig) or a static subscriber (Sub); the extensions are all in this app (One) or spread over fixture B, fixture C and this
// app (Many). No trigger or subscriber runs. Measured on a local BC 28.5 (standalone app set, five extension apps for Many).
codeunit 75001 "REC FNK CT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CountOneTrig1()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Trig 1";
        R: Record "REC FNK CT One Trig 1";
        Fresh: Record "REC FNK CT One Trig 1";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneTrig1(S));
        Observer.Observe('reader', ReadOneTrig1(R));
        Observer.Observe('fresh', ReadOneTrig1(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneTrig1(Fresh));
        Observer.Expect('setter', 'no=88531,2 name=X1/X1 table=REC FNK CT One Trig 1/REC FNK CT One Trig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('reader', 'no=88531,2 name=X1/X1 table=REC FNK CT One Trig 1/REC FNK CT One Trig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh', 'no=88531,2 name=X1/X1 table=REC FNK CT One Trig 1/REC FNK CT One Trig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88531,2 name=X1/X1 table=REC FNK CT One Trig 1/REC FNK CT One Trig 1 g=1 f1=[X1: 5] f0=[X1: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneTrig1(var T: Record "REC FNK CT One Trig 1"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X1), T.FieldNo(Qty), T.FieldName(X1), T.FieldCaption(X1), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneTrig2()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Trig 2";
        R: Record "REC FNK CT One Trig 2";
        Fresh: Record "REC FNK CT One Trig 2";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneTrig2(S));
        Observer.Observe('reader', ReadOneTrig2(R));
        Observer.Observe('fresh', ReadOneTrig2(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneTrig2(Fresh));
        Observer.Expect('setter', 'no=88532,2 name=X2/X2 table=REC FNK CT One Trig 2/REC FNK CT One Trig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('reader', 'no=88532,2 name=X2/X2 table=REC FNK CT One Trig 2/REC FNK CT One Trig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh', 'no=88532,2 name=X2/X2 table=REC FNK CT One Trig 2/REC FNK CT One Trig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88532,2 name=X2/X2 table=REC FNK CT One Trig 2/REC FNK CT One Trig 2 g=1 f1=[X2: 5] f0=[X2: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneTrig2(var T: Record "REC FNK CT One Trig 2"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X2), T.FieldNo(Qty), T.FieldName(X2), T.FieldCaption(X2), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneTrig3()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Trig 3";
        R: Record "REC FNK CT One Trig 3";
        Fresh: Record "REC FNK CT One Trig 3";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneTrig3(S));
        Observer.Observe('reader', ReadOneTrig3(R));
        Observer.Observe('fresh', ReadOneTrig3(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneTrig3(Fresh));
        Observer.Expect('setter', 'no=88533,2 name=X3/X3 table=REC FNK CT One Trig 3/REC FNK CT One Trig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('reader', 'no=88533,2 name=X3/X3 table=REC FNK CT One Trig 3/REC FNK CT One Trig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh', 'no=88533,2 name=X3/X3 table=REC FNK CT One Trig 3/REC FNK CT One Trig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88533,2 name=X3/X3 table=REC FNK CT One Trig 3/REC FNK CT One Trig 3 g=1 f1=[X3: 5] f0=[X3: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneTrig3(var T: Record "REC FNK CT One Trig 3"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X3), T.FieldNo(Qty), T.FieldName(X3), T.FieldCaption(X3), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneTrig5()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Trig 5";
        R: Record "REC FNK CT One Trig 5";
        Fresh: Record "REC FNK CT One Trig 5";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X5, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneTrig5(S));
        Observer.Observe('reader', ReadOneTrig5(R));
        Observer.Observe('fresh', ReadOneTrig5(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneTrig5(Fresh));
        Observer.Expect('setter', 'no=88535,2 name=X5/X5 table=REC FNK CT One Trig 5/REC FNK CT One Trig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('reader', 'no=88535,2 name=X5/X5 table=REC FNK CT One Trig 5/REC FNK CT One Trig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh', 'no=88535,2 name=X5/X5 table=REC FNK CT One Trig 5/REC FNK CT One Trig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88535,2 name=X5/X5 table=REC FNK CT One Trig 5/REC FNK CT One Trig 5 g=1 f1=[X5: 5] f0=[X5: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneTrig5(var T: Record "REC FNK CT One Trig 5"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X5), T.FieldNo(Qty), T.FieldName(X5), T.FieldCaption(X5), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneExtTrig1()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One ExtTrig 1";
        R: Record "REC FNK CT One ExtTrig 1";
        Fresh: Record "REC FNK CT One ExtTrig 1";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneExtTrig1(S));
        Observer.Observe('reader', ReadOneExtTrig1(R));
        Observer.Observe('fresh', ReadOneExtTrig1(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneExtTrig1(Fresh));
        Observer.Expect('setter', 'no=88531,2 name=X1/X1 table=REC FNK CT One ExtTrig 1/REC FNK CT One ExtTrig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('reader', 'no=88531,2 name=X1/X1 table=REC FNK CT One ExtTrig 1/REC FNK CT One ExtTrig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh', 'no=88531,2 name=X1/X1 table=REC FNK CT One ExtTrig 1/REC FNK CT One ExtTrig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88531,2 name=X1/X1 table=REC FNK CT One ExtTrig 1/REC FNK CT One ExtTrig 1 g=1 f1=[X1: 5] f0=[X1: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneExtTrig1(var T: Record "REC FNK CT One ExtTrig 1"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X1), T.FieldNo(Qty), T.FieldName(X1), T.FieldCaption(X1), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneExtTrig2()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One ExtTrig 2";
        R: Record "REC FNK CT One ExtTrig 2";
        Fresh: Record "REC FNK CT One ExtTrig 2";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneExtTrig2(S));
        Observer.Observe('reader', ReadOneExtTrig2(R));
        Observer.Observe('fresh', ReadOneExtTrig2(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneExtTrig2(Fresh));
        Observer.Expect('setter', 'no=88532,2 name=X2/X2 table=REC FNK CT One ExtTrig 2/REC FNK CT One ExtTrig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('reader', 'no=88532,2 name=X2/X2 table=REC FNK CT One ExtTrig 2/REC FNK CT One ExtTrig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh', 'no=88532,2 name=X2/X2 table=REC FNK CT One ExtTrig 2/REC FNK CT One ExtTrig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88532,2 name=X2/X2 table=REC FNK CT One ExtTrig 2/REC FNK CT One ExtTrig 2 g=1 f1=[X2: 5] f0=[X2: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneExtTrig2(var T: Record "REC FNK CT One ExtTrig 2"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X2), T.FieldNo(Qty), T.FieldName(X2), T.FieldCaption(X2), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneExtTrig3()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One ExtTrig 3";
        R: Record "REC FNK CT One ExtTrig 3";
        Fresh: Record "REC FNK CT One ExtTrig 3";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneExtTrig3(S));
        Observer.Observe('reader', ReadOneExtTrig3(R));
        Observer.Observe('fresh', ReadOneExtTrig3(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneExtTrig3(Fresh));
        Observer.Expect('setter', 'no=88533,2 name=X3/X3 table=REC FNK CT One ExtTrig 3/REC FNK CT One ExtTrig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('reader', 'no=88533,2 name=X3/X3 table=REC FNK CT One ExtTrig 3/REC FNK CT One ExtTrig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh', 'no=88533,2 name=X3/X3 table=REC FNK CT One ExtTrig 3/REC FNK CT One ExtTrig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88533,2 name=X3/X3 table=REC FNK CT One ExtTrig 3/REC FNK CT One ExtTrig 3 g=1 f1=[X3: 5] f0=[X3: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneExtTrig3(var T: Record "REC FNK CT One ExtTrig 3"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X3), T.FieldNo(Qty), T.FieldName(X3), T.FieldCaption(X3), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneExtTrig5()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One ExtTrig 5";
        R: Record "REC FNK CT One ExtTrig 5";
        Fresh: Record "REC FNK CT One ExtTrig 5";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X5, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneExtTrig5(S));
        Observer.Observe('reader', ReadOneExtTrig5(R));
        Observer.Observe('fresh', ReadOneExtTrig5(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneExtTrig5(Fresh));
        Observer.Expect('setter', 'no=88535,2 name=X5/X5 table=REC FNK CT One ExtTrig 5/REC FNK CT One ExtTrig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('reader', 'no=88535,2 name=X5/X5 table=REC FNK CT One ExtTrig 5/REC FNK CT One ExtTrig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh', 'no=88535,2 name=X5/X5 table=REC FNK CT One ExtTrig 5/REC FNK CT One ExtTrig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88535,2 name=X5/X5 table=REC FNK CT One ExtTrig 5/REC FNK CT One ExtTrig 5 g=1 f1=[X5: 5] f0=[X5: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneExtTrig5(var T: Record "REC FNK CT One ExtTrig 5"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X5), T.FieldNo(Qty), T.FieldName(X5), T.FieldCaption(X5), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneSub1()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Sub 1";
        R: Record "REC FNK CT One Sub 1";
        Fresh: Record "REC FNK CT One Sub 1";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneSub1(S));
        Observer.Observe('reader', ReadOneSub1(R));
        Observer.Observe('fresh', ReadOneSub1(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneSub1(Fresh));
        Observer.Expect('setter', 'no=88531,2 name=X1/X1 table=REC FNK CT One Sub 1/REC FNK CT One Sub 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('reader', 'no=88531,2 name=X1/X1 table=REC FNK CT One Sub 1/REC FNK CT One Sub 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh', 'no=88531,2 name=X1/X1 table=REC FNK CT One Sub 1/REC FNK CT One Sub 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88531,2 name=X1/X1 table=REC FNK CT One Sub 1/REC FNK CT One Sub 1 g=1 f1=[X1: 5] f0=[X1: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneSub1(var T: Record "REC FNK CT One Sub 1"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X1), T.FieldNo(Qty), T.FieldName(X1), T.FieldCaption(X1), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneSub2()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Sub 2";
        R: Record "REC FNK CT One Sub 2";
        Fresh: Record "REC FNK CT One Sub 2";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneSub2(S));
        Observer.Observe('reader', ReadOneSub2(R));
        Observer.Observe('fresh', ReadOneSub2(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneSub2(Fresh));
        Observer.Expect('setter', 'no=88532,2 name=X2/X2 table=REC FNK CT One Sub 2/REC FNK CT One Sub 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('reader', 'no=88532,2 name=X2/X2 table=REC FNK CT One Sub 2/REC FNK CT One Sub 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh', 'no=88532,2 name=X2/X2 table=REC FNK CT One Sub 2/REC FNK CT One Sub 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88532,2 name=X2/X2 table=REC FNK CT One Sub 2/REC FNK CT One Sub 2 g=1 f1=[X2: 5] f0=[X2: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneSub2(var T: Record "REC FNK CT One Sub 2"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X2), T.FieldNo(Qty), T.FieldName(X2), T.FieldCaption(X2), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneSub3()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Sub 3";
        R: Record "REC FNK CT One Sub 3";
        Fresh: Record "REC FNK CT One Sub 3";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneSub3(S));
        Observer.Observe('reader', ReadOneSub3(R));
        Observer.Observe('fresh', ReadOneSub3(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneSub3(Fresh));
        Observer.Expect('setter', 'no=88533,2 name=X3/X3 table=REC FNK CT One Sub 3/REC FNK CT One Sub 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('reader', 'no=88533,2 name=X3/X3 table=REC FNK CT One Sub 3/REC FNK CT One Sub 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh', 'no=88533,2 name=X3/X3 table=REC FNK CT One Sub 3/REC FNK CT One Sub 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88533,2 name=X3/X3 table=REC FNK CT One Sub 3/REC FNK CT One Sub 3 g=1 f1=[X3: 5] f0=[X3: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneSub3(var T: Record "REC FNK CT One Sub 3"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X3), T.FieldNo(Qty), T.FieldName(X3), T.FieldCaption(X3), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountOneSub5()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT One Sub 5";
        R: Record "REC FNK CT One Sub 5";
        Fresh: Record "REC FNK CT One Sub 5";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X5, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadOneSub5(S));
        Observer.Observe('reader', ReadOneSub5(R));
        Observer.Observe('fresh', ReadOneSub5(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadOneSub5(Fresh));
        Observer.Expect('setter', 'no=88535,2 name=X5/X5 table=REC FNK CT One Sub 5/REC FNK CT One Sub 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('reader', 'no=88535,2 name=X5/X5 table=REC FNK CT One Sub 5/REC FNK CT One Sub 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh', 'no=88535,2 name=X5/X5 table=REC FNK CT One Sub 5/REC FNK CT One Sub 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88535,2 name=X5/X5 table=REC FNK CT One Sub 5/REC FNK CT One Sub 5 g=1 f1=[X5: 5] f0=[X5: 5]');
        Observer.Verify();
    end;

    local procedure ReadOneSub5(var T: Record "REC FNK CT One Sub 5"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X5), T.FieldNo(Qty), T.FieldName(X5), T.FieldCaption(X5), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyTrig1()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Trig 1";
        R: Record "REC FNK CT Many Trig 1";
        Fresh: Record "REC FNK CT Many Trig 1";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyTrig1(S));
        Observer.Observe('reader', ReadManyTrig1(R));
        Observer.Observe('fresh', ReadManyTrig1(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyTrig1(Fresh));
        Observer.Expect('setter', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Trig 1/REC FNK CT Many Trig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('reader', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Trig 1/REC FNK CT Many Trig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Trig 1/REC FNK CT Many Trig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Trig 1/REC FNK CT Many Trig 1 g=1 f1=[X1: 5] f0=[X1: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyTrig1(var T: Record "REC FNK CT Many Trig 1"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X1), T.FieldNo(Qty), T.FieldName(X1), T.FieldCaption(X1), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyTrig2()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Trig 2";
        R: Record "REC FNK CT Many Trig 2";
        Fresh: Record "REC FNK CT Many Trig 2";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyTrig2(S));
        Observer.Observe('reader', ReadManyTrig2(R));
        Observer.Observe('fresh', ReadManyTrig2(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyTrig2(Fresh));
        Observer.Expect('setter', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Trig 2/REC FNK CT Many Trig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('reader', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Trig 2/REC FNK CT Many Trig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Trig 2/REC FNK CT Many Trig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Trig 2/REC FNK CT Many Trig 2 g=1 f1=[X2: 5] f0=[X2: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyTrig2(var T: Record "REC FNK CT Many Trig 2"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X2), T.FieldNo(Qty), T.FieldName(X2), T.FieldCaption(X2), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyTrig3()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Trig 3";
        R: Record "REC FNK CT Many Trig 3";
        Fresh: Record "REC FNK CT Many Trig 3";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyTrig3(S));
        Observer.Observe('reader', ReadManyTrig3(R));
        Observer.Observe('fresh', ReadManyTrig3(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyTrig3(Fresh));
        Observer.Expect('setter', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Trig 3/REC FNK CT Many Trig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('reader', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Trig 3/REC FNK CT Many Trig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Trig 3/REC FNK CT Many Trig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Trig 3/REC FNK CT Many Trig 3 g=1 f1=[X3: 5] f0=[X3: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyTrig3(var T: Record "REC FNK CT Many Trig 3"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X3), T.FieldNo(Qty), T.FieldName(X3), T.FieldCaption(X3), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyTrig5()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Trig 5";
        R: Record "REC FNK CT Many Trig 5";
        Fresh: Record "REC FNK CT Many Trig 5";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X5, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyTrig5(S));
        Observer.Observe('reader', ReadManyTrig5(R));
        Observer.Observe('fresh', ReadManyTrig5(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyTrig5(Fresh));
        Observer.Expect('setter', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Trig 5/REC FNK CT Many Trig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('reader', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Trig 5/REC FNK CT Many Trig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Trig 5/REC FNK CT Many Trig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Trig 5/REC FNK CT Many Trig 5 g=1 f1=[X5: 5] f0=[X5: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyTrig5(var T: Record "REC FNK CT Many Trig 5"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X5), T.FieldNo(Qty), T.FieldName(X5), T.FieldCaption(X5), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyExtTrig1()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many ExtTrig 1";
        R: Record "REC FNK CT Many ExtTrig 1";
        Fresh: Record "REC FNK CT Many ExtTrig 1";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyExtTrig1(S));
        Observer.Observe('reader', ReadManyExtTrig1(R));
        Observer.Observe('fresh', ReadManyExtTrig1(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyExtTrig1(Fresh));
        Observer.Expect('setter', 'no=88531,2 name=X1/X1 table=REC FNK CT Many ExtTrig 1/REC FNK CT Many ExtTrig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('reader', 'no=88531,2 name=X1/X1 table=REC FNK CT Many ExtTrig 1/REC FNK CT Many ExtTrig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh', 'no=88531,2 name=X1/X1 table=REC FNK CT Many ExtTrig 1/REC FNK CT Many ExtTrig 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88531,2 name=X1/X1 table=REC FNK CT Many ExtTrig 1/REC FNK CT Many ExtTrig 1 g=1 f1=[X1: 5] f0=[X1: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyExtTrig1(var T: Record "REC FNK CT Many ExtTrig 1"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X1), T.FieldNo(Qty), T.FieldName(X1), T.FieldCaption(X1), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyExtTrig2()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many ExtTrig 2";
        R: Record "REC FNK CT Many ExtTrig 2";
        Fresh: Record "REC FNK CT Many ExtTrig 2";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyExtTrig2(S));
        Observer.Observe('reader', ReadManyExtTrig2(R));
        Observer.Observe('fresh', ReadManyExtTrig2(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyExtTrig2(Fresh));
        Observer.Expect('setter', 'no=88532,2 name=X2/X2 table=REC FNK CT Many ExtTrig 2/REC FNK CT Many ExtTrig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('reader', 'no=88532,2 name=X2/X2 table=REC FNK CT Many ExtTrig 2/REC FNK CT Many ExtTrig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh', 'no=88532,2 name=X2/X2 table=REC FNK CT Many ExtTrig 2/REC FNK CT Many ExtTrig 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88532,2 name=X2/X2 table=REC FNK CT Many ExtTrig 2/REC FNK CT Many ExtTrig 2 g=1 f1=[X2: 5] f0=[X2: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyExtTrig2(var T: Record "REC FNK CT Many ExtTrig 2"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X2), T.FieldNo(Qty), T.FieldName(X2), T.FieldCaption(X2), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyExtTrig3()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many ExtTrig 3";
        R: Record "REC FNK CT Many ExtTrig 3";
        Fresh: Record "REC FNK CT Many ExtTrig 3";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyExtTrig3(S));
        Observer.Observe('reader', ReadManyExtTrig3(R));
        Observer.Observe('fresh', ReadManyExtTrig3(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyExtTrig3(Fresh));
        Observer.Expect('setter', 'no=88533,2 name=X3/X3 table=REC FNK CT Many ExtTrig 3/REC FNK CT Many ExtTrig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('reader', 'no=88533,2 name=X3/X3 table=REC FNK CT Many ExtTrig 3/REC FNK CT Many ExtTrig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh', 'no=88533,2 name=X3/X3 table=REC FNK CT Many ExtTrig 3/REC FNK CT Many ExtTrig 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88533,2 name=X3/X3 table=REC FNK CT Many ExtTrig 3/REC FNK CT Many ExtTrig 3 g=1 f1=[X3: 5] f0=[X3: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyExtTrig3(var T: Record "REC FNK CT Many ExtTrig 3"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X3), T.FieldNo(Qty), T.FieldName(X3), T.FieldCaption(X3), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManyExtTrig5()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many ExtTrig 5";
        R: Record "REC FNK CT Many ExtTrig 5";
        Fresh: Record "REC FNK CT Many ExtTrig 5";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X5, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManyExtTrig5(S));
        Observer.Observe('reader', ReadManyExtTrig5(R));
        Observer.Observe('fresh', ReadManyExtTrig5(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManyExtTrig5(Fresh));
        Observer.Expect('setter', 'no=88535,2 name=X5/X5 table=REC FNK CT Many ExtTrig 5/REC FNK CT Many ExtTrig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('reader', 'no=88535,2 name=X5/X5 table=REC FNK CT Many ExtTrig 5/REC FNK CT Many ExtTrig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh', 'no=88535,2 name=X5/X5 table=REC FNK CT Many ExtTrig 5/REC FNK CT Many ExtTrig 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88535,2 name=X5/X5 table=REC FNK CT Many ExtTrig 5/REC FNK CT Many ExtTrig 5 g=1 f1=[X5: 5] f0=[X5: 5]');
        Observer.Verify();
    end;

    local procedure ReadManyExtTrig5(var T: Record "REC FNK CT Many ExtTrig 5"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X5), T.FieldNo(Qty), T.FieldName(X5), T.FieldCaption(X5), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManySub1()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Sub 1";
        R: Record "REC FNK CT Many Sub 1";
        Fresh: Record "REC FNK CT Many Sub 1";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X1, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManySub1(S));
        Observer.Observe('reader', ReadManySub1(R));
        Observer.Observe('fresh', ReadManySub1(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManySub1(Fresh));
        Observer.Expect('setter', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Sub 1/REC FNK CT Many Sub 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('reader', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Sub 1/REC FNK CT Many Sub 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Sub 1/REC FNK CT Many Sub 1 g=0 f1=[X1: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88531,2 name=X1/X1 table=REC FNK CT Many Sub 1/REC FNK CT Many Sub 1 g=1 f1=[X1: 5] f0=[X1: 5]');
        Observer.Verify();
    end;

    local procedure ReadManySub1(var T: Record "REC FNK CT Many Sub 1"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X1), T.FieldNo(Qty), T.FieldName(X1), T.FieldCaption(X1), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManySub2()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Sub 2";
        R: Record "REC FNK CT Many Sub 2";
        Fresh: Record "REC FNK CT Many Sub 2";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X2, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManySub2(S));
        Observer.Observe('reader', ReadManySub2(R));
        Observer.Observe('fresh', ReadManySub2(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManySub2(Fresh));
        Observer.Expect('setter', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Sub 2/REC FNK CT Many Sub 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('reader', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Sub 2/REC FNK CT Many Sub 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Sub 2/REC FNK CT Many Sub 2 g=0 f1=[X2: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88532,2 name=X2/X2 table=REC FNK CT Many Sub 2/REC FNK CT Many Sub 2 g=1 f1=[X2: 5] f0=[X2: 5]');
        Observer.Verify();
    end;

    local procedure ReadManySub2(var T: Record "REC FNK CT Many Sub 2"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X2), T.FieldNo(Qty), T.FieldName(X2), T.FieldCaption(X2), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManySub3()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Sub 3";
        R: Record "REC FNK CT Many Sub 3";
        Fresh: Record "REC FNK CT Many Sub 3";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X3, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManySub3(S));
        Observer.Observe('reader', ReadManySub3(R));
        Observer.Observe('fresh', ReadManySub3(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManySub3(Fresh));
        Observer.Expect('setter', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Sub 3/REC FNK CT Many Sub 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('reader', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Sub 3/REC FNK CT Many Sub 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Sub 3/REC FNK CT Many Sub 3 g=0 f1=[X3: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88533,2 name=X3/X3 table=REC FNK CT Many Sub 3/REC FNK CT Many Sub 3 g=1 f1=[X3: 5] f0=[X3: 5]');
        Observer.Verify();
    end;

    local procedure ReadManySub3(var T: Record "REC FNK CT Many Sub 3"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X3), T.FieldNo(Qty), T.FieldName(X3), T.FieldCaption(X3), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;

    [Test]
    procedure CountManySub5()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "REC FNK CT Many Sub 5";
        R: Record "REC FNK CT Many Sub 5";
        Fresh: Record "REC FNK CT Many Sub 5";
    begin
        if R.FindFirst() then;
        S.FilterGroup(1);
        S.SetRange(X5, 5);
        S.FilterGroup(0);
        Observer.Observe('setter', ReadManySub5(S));
        Observer.Observe('reader', ReadManySub5(R));
        Observer.Observe('fresh', ReadManySub5(Fresh));
        Fresh.FilterGroup(1);
        Observer.Observe('fresh in group 1', ReadManySub5(Fresh));
        Observer.Expect('setter', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Sub 5/REC FNK CT Many Sub 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('reader', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Sub 5/REC FNK CT Many Sub 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Sub 5/REC FNK CT Many Sub 5 g=0 f1=[X5: 5] f0=[]');
        Observer.Expect('fresh in group 1', 'no=88535,2 name=X5/X5 table=REC FNK CT Many Sub 5/REC FNK CT Many Sub 5 g=1 f1=[X5: 5] f0=[X5: 5]');
        Observer.Verify();
    end;

    local procedure ReadManySub5(var T: Record "REC FNK CT Many Sub 5"): Text
    var
        G: Integer;
        F1: Text;
        F0: Text;
        Head: Text;
    begin
        G := T.FilterGroup();
        Head := StrSubstNo('no=%1,%2 name=%3/%4 table=%5/%6 g=%7', T.FieldNo(X5), T.FieldNo(Qty), T.FieldName(X5), T.FieldCaption(X5), T.TableName(), T.TableCaption(), G);
        T.FilterGroup(1);
        F1 := T.GetFilters();
        T.FilterGroup(G);
        F0 := T.GetFilters();
        exit(Head + ' f1=[' + F1 + '] f0=[' + F0 + ']');
    end;
}
