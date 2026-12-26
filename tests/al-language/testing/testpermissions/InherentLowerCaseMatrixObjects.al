// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: none here; these are the objects of the LT IM Lower Letter Matrix codeunits. Rows use "LT Y19 Row" (91900),
//   record/Y19PermObjects.al.
// Probe (al-runner issue 8066). G = the object (or the extended object) has a Permissions property on the tables, N = it does not.
//   Kinds: CU codeunit, TB table, PG page, RP report, XP xmlport, QY query, TE table extension, PE page extension.
// BC versions: 27, 28, 29

table 93067 "LT IM Low I Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = i;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93068 "LT IM Up I Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = I;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93069 "LT IM Low M Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = m;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93070 "LT IM Up M Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = M;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93071 "LT IM Low D Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = d;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93072 "LT IM Up D Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = D;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93073 "LT IM Low R Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = r;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93074 "LT IM Up R Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = R;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93075 "LT IM Head 0"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(3; IdFilter; Integer) { FieldClass = FlowFilter; }
        field(10; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("LT Y19 Row".Value where(Id = field(IdFilter))); Editable = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93076 "LT IM Head lr"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(3; IdFilter; Integer) { FieldClass = FlowFilter; }
        field(10; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("LT IM Low R Row".Value where(Id = field(IdFilter))); Editable = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93077 "LT IM Head ur"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(3; IdFilter; Integer) { FieldClass = FlowFilter; }
        field(10; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("LT IM Up R Row".Value where(Id = field(IdFilter))); Editable = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

permissionset 93067 "LT IM None"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R;
}

permissionset 93068 "LT IM Ind I"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = i, tabledata "LT IM Low I Row" = i, tabledata "LT IM Up I Row" = i;
}

permissionset 93069 "LT IM Dir I"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = I, tabledata "LT IM Low I Row" = I, tabledata "LT IM Up I Row" = I;
}

permissionset 93070 "LT IM Ind M"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = m, tabledata "LT IM Low M Row" = m, tabledata "LT IM Up M Row" = m;
}

permissionset 93071 "LT IM Dir M"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = M, tabledata "LT IM Low M Row" = M, tabledata "LT IM Up M Row" = M;
}

permissionset 93072 "LT IM Ind D"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = d, tabledata "LT IM Low D Row" = d, tabledata "LT IM Up D Row" = d;
}

permissionset 93073 "LT IM Dir D"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = D, tabledata "LT IM Low D Row" = D, tabledata "LT IM Up D Row" = D;
}

permissionset 93074 "LT IM Ind R"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = r, tabledata "LT IM Low R Row" = r, tabledata "LT IM Up R Row" = r;
}

permissionset 93075 "LT IM Dir R"
{
    Assignable = true;
    Permissions = tabledata "LT IM Head 0" = R, tabledata "LT IM Head lr" = R, tabledata "LT IM Head ur" = R, tabledata "LT IM Acc" = R, tabledata "LT IM Acc P" = R, tabledata "LT IM Hold" = R, tabledata "LT IM Hold P" = R, tabledata "LT Y19 Row" = R, tabledata "LT IM Low R Row" = R, tabledata "LT IM Up R Row" = R;
}

table 93078 "LT IM Hold"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
}

page 93067 "LT IM Hold Page"
{
    layout { }
}

table 93079 "LT IM Hold P"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
}

page 93068 "LT IM Hold P Page"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;
    layout { }
}

table 93080 "LT IM Acc"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
}

table 93081 "LT IM Acc P"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
}

codeunit 93067 "LT IM CU G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;

    procedure A_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    procedure A_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    procedure A_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    procedure A_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    procedure B_Insert_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure B_Insert_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure B_Insert_l_n() Res: Text
    var
        Row: Record "LT IM Low I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low I Row", 'i')]
    procedure B_Insert_l_a() Res: Text
    var
        Row: Record "LT IM Low I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure B_Insert_u_n() Res: Text
    var
        Row: Record "LT IM Up I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up I Row", 'i')]
    procedure B_Insert_u_a() Res: Text
    var
        Row: Record "LT IM Up I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure B_Modify_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure B_Modify_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure B_Modify_l_n() Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low M Row", 'm')]
    procedure B_Modify_l_a() Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure B_Modify_u_n() Res: Text
    var
        Row: Record "LT IM Up M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up M Row", 'm')]
    procedure B_Modify_u_a() Res: Text
    var
        Row: Record "LT IM Up M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure B_Delete_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure B_Delete_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure B_Delete_l_n() Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low D Row", 'd')]
    procedure B_Delete_l_a() Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure B_Delete_u_n() Res: Text
    var
        Row: Record "LT IM Up D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up D Row", 'd')]
    procedure B_Delete_u_a() Res: Text
    var
        Row: Record "LT IM Up D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure B_Get_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_Get_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    procedure B_Get_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_Get_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.Get(1);
    end;

    procedure B_Get_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_Get_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.Get(1);
    end;

    procedure B_FindFirst_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_FindFirst_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;

    procedure B_FindFirst_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_FindFirst_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindFirst();
    end;

    procedure B_FindFirst_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_FindFirst_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindFirst();
    end;

    procedure B_FindSet_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_FindSet_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindSet();
    end;

    procedure B_FindSet_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_FindSet_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindSet();
    end;

    procedure B_FindSet_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_FindSet_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindSet();
    end;

    procedure B_CalcSums_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_CalcSums_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure B_CalcSums_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_CalcSums_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure B_CalcSums_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_CalcSums_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure B_FRCalcSum_0_n() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_FRCalcSum_0_a() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure B_FRCalcSum_l_n() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_FRCalcSum_l_a() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure B_FRCalcSum_u_n() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Up R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_FRCalcSum_u_a() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Up R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure B_CalcFields_0_n() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_CalcFields_0_a() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure B_CalcFields_l_n() Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_CalcFields_l_a() Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure B_CalcFields_u_n() Res: Text
    var
        Head: Record "LT IM Head ur";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_CalcFields_u_a() Res: Text
    var
        Head: Record "LT IM Head ur";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_Get_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure C_Get_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure C_Get_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(99);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(99);
    end;

    procedure C_Get_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(99);
    end;

    procedure C_FindFirst_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindFirst_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure C_FindFirst_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure C_FindFirst_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindFirst_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    procedure C_FindFirst_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    procedure C_FindSet_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindSet_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure C_FindSet_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure C_FindSet_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindSet_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindSet();
    end;

    procedure C_FindSet_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindSet();
    end;

    procedure C_CalcSums_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_CalcSums_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_CalcSums_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_CalcSums_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_FRCalcSum_n_1(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FRCalcSum_a_1(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_FRCalcSum_p_1(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_FRCalcSum_n_0(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FRCalcSum_a_0(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_FRCalcSum_p_0(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_CalcFields_n_1(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_a_1(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_CalcFields_p_1(Company: Text) Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_CalcFields_n_0(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.SetRange(IdFilter, 99);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_a_0(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.SetRange(IdFilter, 99);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_CalcFields_p_0(Company: Text) Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.SetRange(IdFilter, 99);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_Insert_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 5;
        Row.Insert();
    end;

    procedure C_Insert_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low I Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 5;
        Row.Insert();
    end;

    procedure C_Modify_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_Modify_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Modify_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Modify_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_Modify_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Modify_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Delete_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Delete_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    procedure C_Delete_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    procedure C_Delete_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Delete_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Delete();
    end;

    procedure C_Delete_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Delete();
    end;

    procedure C_ModifyAll_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.ModifyAll(Value, 7);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_ModifyAll_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_ModifyAll_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_ModifyAll_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 7);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_ModifyAll_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_ModifyAll_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_DeleteAll_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_DeleteAll_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.DeleteAll();
    end;

    procedure C_DeleteAll_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.DeleteAll();
    end;

    procedure C_DeleteAll_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_DeleteAll_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.DeleteAll();
    end;

    procedure C_DeleteAll_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.DeleteAll();
    end;

    procedure C_Truncate_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Truncate_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    procedure C_Truncate_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    procedure C_Truncate_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Truncate_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Truncate();
    end;

    procedure C_Truncate_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Truncate();
    end;

    procedure D_FindLast_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindLast();
    end;

    procedure D_FindLast_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindLast();
    end;

    procedure D_Count_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.Count());
    end;

    procedure D_Count_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Res := Format(Row.Count());
    end;

    procedure D_IsEmpty_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.IsEmpty());
    end;

    procedure D_IsEmpty_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Res := Format(Row.IsEmpty());
    end;

    procedure D_FindLt_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 100;
        Res := Format(Row.Find('<'));
    end;

    procedure D_FindLt_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Id := 100;
        Res := Format(Row.Find('<'));
    end;

    procedure D_Next_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.Next());
    end;

    procedure D_Next_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Res := Format(Row.Next());
    end;

    procedure D_Rename_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Rename(6);
    end;

    procedure D_Rename_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Rename(6);
    end;

    procedure D_Modify_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure D_Delete_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    procedure D_Truncate_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    procedure D_CalcSums_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure D_Insert_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Insert();
    end;

}

codeunit 93068 "LT IM CU N"
{
    procedure A_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    procedure A_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    procedure A_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    procedure A_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

    procedure B_Insert_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure B_Insert_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure B_Insert_l_n() Res: Text
    var
        Row: Record "LT IM Low I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low I Row", 'i')]
    procedure B_Insert_l_a() Res: Text
    var
        Row: Record "LT IM Low I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure B_Insert_u_n() Res: Text
    var
        Row: Record "LT IM Up I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up I Row", 'i')]
    procedure B_Insert_u_a() Res: Text
    var
        Row: Record "LT IM Up I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure B_Modify_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure B_Modify_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure B_Modify_l_n() Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low M Row", 'm')]
    procedure B_Modify_l_a() Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure B_Modify_u_n() Res: Text
    var
        Row: Record "LT IM Up M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up M Row", 'm')]
    procedure B_Modify_u_a() Res: Text
    var
        Row: Record "LT IM Up M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure B_Delete_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure B_Delete_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure B_Delete_l_n() Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low D Row", 'd')]
    procedure B_Delete_l_a() Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure B_Delete_u_n() Res: Text
    var
        Row: Record "LT IM Up D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up D Row", 'd')]
    procedure B_Delete_u_a() Res: Text
    var
        Row: Record "LT IM Up D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure B_Get_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_Get_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    procedure B_Get_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_Get_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.Get(1);
    end;

    procedure B_Get_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_Get_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.Get(1);
    end;

    procedure B_FindFirst_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_FindFirst_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;

    procedure B_FindFirst_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_FindFirst_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindFirst();
    end;

    procedure B_FindFirst_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_FindFirst_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindFirst();
    end;

    procedure B_FindSet_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_FindSet_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindSet();
    end;

    procedure B_FindSet_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_FindSet_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.FindSet();
    end;

    procedure B_FindSet_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_FindSet_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.FindSet();
    end;

    procedure B_CalcSums_0_n() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_CalcSums_0_a() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure B_CalcSums_l_n() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_CalcSums_l_a() Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure B_CalcSums_u_n() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_CalcSums_u_a() Res: Text
    var
        Row: Record "LT IM Up R Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure B_FRCalcSum_0_n() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_FRCalcSum_0_a() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure B_FRCalcSum_l_n() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_FRCalcSum_l_a() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure B_FRCalcSum_u_n() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Up R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_FRCalcSum_u_a() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Up R Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure B_CalcFields_0_n() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure B_CalcFields_0_a() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure B_CalcFields_l_n() Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Low R Row", 'r')]
    procedure B_CalcFields_l_a() Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure B_CalcFields_u_n() Res: Text
    var
        Head: Record "LT IM Head ur";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IM Up R Row", 'r')]
    procedure B_CalcFields_u_a() Res: Text
    var
        Head: Record "LT IM Head ur";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_Get_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure C_Get_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure C_Get_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(99);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(99);
    end;

    procedure C_Get_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(99);
    end;

    procedure C_FindFirst_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindFirst_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure C_FindFirst_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure C_FindFirst_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindFirst_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    procedure C_FindFirst_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    procedure C_FindSet_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindSet_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure C_FindSet_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure C_FindSet_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindSet();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FindSet_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindSet();
    end;

    procedure C_FindSet_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindSet();
    end;

    procedure C_CalcSums_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_CalcSums_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_CalcSums_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_CalcSums_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low R Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure C_FRCalcSum_n_1(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FRCalcSum_a_1(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_FRCalcSum_p_1(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_FRCalcSum_n_0(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_FRCalcSum_a_0(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_FRCalcSum_p_0(Company: Text) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IM Low R Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure C_CalcFields_n_1(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_a_1(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_CalcFields_p_1(Company: Text) Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_CalcFields_n_0(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.SetRange(IdFilter, 99);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_a_0(Company: Text) Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.SetRange(IdFilter, 99);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_CalcFields_p_0(Company: Text) Res: Text
    var
        Head: Record "LT IM Head lr";
    begin
        if Company <> '' then
            Head.ChangeCompany(Company);
        Head.SetRange(IdFilter, 99);
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure C_Insert_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 5;
        Row.Insert();
    end;

    procedure C_Insert_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low I Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 5;
        Row.Insert();
    end;

    procedure C_Modify_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_Modify_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Modify_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Modify_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_Modify_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Modify_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure C_Delete_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Delete_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    procedure C_Delete_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    procedure C_Delete_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Delete_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Delete();
    end;

    procedure C_Delete_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Delete();
    end;

    procedure C_ModifyAll_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.ModifyAll(Value, 7);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_ModifyAll_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_ModifyAll_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_ModifyAll_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 7);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure C_ModifyAll_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_ModifyAll_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low M Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure C_DeleteAll_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_DeleteAll_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.DeleteAll();
    end;

    procedure C_DeleteAll_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.DeleteAll();
    end;

    procedure C_DeleteAll_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_DeleteAll_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.DeleteAll();
    end;

    procedure C_DeleteAll_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.DeleteAll();
    end;

    procedure C_Truncate_n_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Truncate_a_1(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    procedure C_Truncate_p_1(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    procedure C_Truncate_n_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure C_Truncate_a_0(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Truncate();
    end;

    procedure C_Truncate_p_0(Company: Text) Res: Text
    var
        Row: Record "LT IM Low D Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Truncate();
    end;

    procedure D_FindLast_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindLast();
    end;

    procedure D_FindLast_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindLast();
    end;

    procedure D_Count_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.Count());
    end;

    procedure D_Count_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Res := Format(Row.Count());
    end;

    procedure D_IsEmpty_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.IsEmpty());
    end;

    procedure D_IsEmpty_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Res := Format(Row.IsEmpty());
    end;

    procedure D_FindLt_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 100;
        Res := Format(Row.Find('<'));
    end;

    procedure D_FindLt_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.Id := 100;
        Res := Format(Row.Find('<'));
    end;

    procedure D_Next_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.Next());
    end;

    procedure D_Next_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Res := Format(Row.Next());
    end;

    procedure D_Rename_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Rename(6);
    end;

    procedure D_Rename_00(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 99;
        Row.Rename(6);
    end;

    procedure D_Modify_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure D_Delete_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Delete();
    end;

    procedure D_Truncate_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Truncate();
    end;

    procedure D_CalcSums_11(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure D_Insert_10(Company: Text) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Insert();
    end;

}

pageextension 93067 "LT IM PE G" extends "LT IM Hold P Page"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

}

pageextension 93068 "LT IM PE N" extends "LT IM Hold Page"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

}

page 93069 "LT IM PG G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;

    layout { }

    procedure A_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    procedure A_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    procedure A_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    procedure A_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

}

page 93070 "LT IM PG N"
{
    layout { }

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

}

query 93067 "LT IM QY G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;

    elements
    {
        dataitem(Row; "LT IM Hold")
        {
            column(Id; Id) { }
        }
    }

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

}

query 93068 "LT IM QY N"
{
    elements
    {
        dataitem(Row; "LT IM Hold")
        {
            column(Id; Id) { }
        }
    }

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

}

report 93067 "LT IM RP G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;

    ProcessingOnly = true;

    procedure A_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    procedure A_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    procedure A_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    procedure A_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

}

report 93068 "LT IM RP N"
{
    ProcessingOnly = true;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

}

table 93082 "LT IM TB G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;

    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }

    procedure A_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    procedure A_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    procedure A_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    procedure A_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

}

table 93083 "LT IM TB N"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

}

tableextension 93067 "LT IM TE G" extends "LT IM Hold P"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

}

tableextension 93068 "LT IM TE N" extends "LT IM Hold"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

}

xmlport 93067 "LT IM XP G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IM Low I Row" = rimd, tabledata "LT IM Up I Row" = rimd, tabledata "LT IM Low M Row" = rimd, tabledata "LT IM Up M Row" = rimd, tabledata "LT IM Low D Row" = rimd, tabledata "LT IM Up D Row" = rimd, tabledata "LT IM Low R Row" = rimd, tabledata "LT IM Up R Row" = rimd, tabledata "LT IM Head 0" = rimd;

    schema
    {
        textelement(Root) { }
    }

    procedure A_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    procedure A_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    procedure A_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    procedure A_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

}

xmlport 93068 "LT IM XP N"
{
    schema
    {
        textelement(Root) { }
    }

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure S_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure C_Insert_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_Get_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_Get();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcSums_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcSums();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure S_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUG() Res: Text
    var
        A: Codeunit "LT IM CU G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_CUN() Res: Text
    var
        A: Codeunit "LT IM CU N";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_PGG() Res: Text
    var
        A: Page "LT IM PG G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_RPG() Res: Text
    var
        A: Report "LT IM RP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_XPG() Res: Text
    var
        A: XmlPort "LT IM XP G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TBG() Res: Text
    var
        A: Record "LT IM TB G";
    begin
        Res := A.A_CalcFields();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure C_CalcFields_TEG() Res: Text
    var
        A: Record "LT IM Acc P";
    begin
        Res := A.A_CalcFields();
    end;

}

tableextension 93069 "LT IM Acc Ext" extends "LT IM Acc P"
{
    procedure A_Insert() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure A_Get() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    procedure A_CalcSums() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure A_CalcFields() Res: Text
    var
        Head: Record "LT IM Head 0";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

}
