// Objects of InherentLowerCaseShapes.al (al-runner issue 8066). local object: each is a reader or writer the cells vary.

table 79266 "LT IR Prop I Row"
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
table 79267 "LT IR Prop M Row"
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
table 79268 "LT IR Prop D Row"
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
table 79269 "LT IR Prop R Row"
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
table 79270 "LT IR Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
        field(10; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("LT Y19 Row".Value); Editable = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
table 79271 "LT IR Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 79272 "LT IR Host Page"
{
    layout { }
}
table 79273 "LT IR Host P"
{
    DataClassification = SystemMetadata;
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IR Prop I Row" = rimd, tabledata "LT IR Prop M Row" = rimd, tabledata "LT IR Prop D Row" = rimd, tabledata "LT IR Prop R Row" = rimd, tabledata "LT IR Head" = rimd;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 79274 "LT IR Host Page P"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IR Prop I Row" = rimd, tabledata "LT IR Prop M Row" = rimd, tabledata "LT IR Prop D Row" = rimd, tabledata "LT IR Prop R Row" = rimd, tabledata "LT IR Head" = rimd;

    layout { }
}
permissionset 79275 "LT IR None"
{
    Assignable = true;
    Permissions = tabledata "LT IR Head" = R, tabledata "LT IR Host" = R, tabledata "LT IR Host P" = R;
}
permissionset 79276 "LT IR Ind I"
{
    Assignable = true;
    Permissions = tabledata "LT IR Head" = R, tabledata "LT IR Host" = R, tabledata "LT IR Host P" = R, tabledata "LT Y19 Row" = i, tabledata "LT IR Prop I Row" = i;
}
permissionset 79277 "LT IR Ind M"
{
    Assignable = true;
    Permissions = tabledata "LT IR Head" = R, tabledata "LT IR Host" = R, tabledata "LT IR Host P" = R, tabledata "LT Y19 Row" = m, tabledata "LT IR Prop M Row" = m;
}
permissionset 79278 "LT IR Ind D"
{
    Assignable = true;
    Permissions = tabledata "LT IR Head" = R, tabledata "LT IR Host" = R, tabledata "LT IR Host P" = R, tabledata "LT Y19 Row" = d, tabledata "LT IR Prop D Row" = d;
}
permissionset 79279 "LT IR Ind R"
{
    Assignable = true;
    Permissions = tabledata "LT IR Head" = R, tabledata "LT IR Host" = R, tabledata "LT IR Host P" = R, tabledata "LT Y19 Row" = r, tabledata "LT IR Prop R Row" = r;
}
codeunit 79280 "LT IR CU G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IR Prop I Row" = rimd, tabledata "LT IR Prop M Row" = rimd, tabledata "LT IR Prop D Row" = rimd, tabledata "LT IR Prop R Row" = rimd, tabledata "LT IR Head" = rimd;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Ref_i_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 5;
        R.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Modify_Rec_m_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Modify_Ref_m_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Field(2).Value := 7;
        R.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Ref_d_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Rename_Rec_m_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Rename(9);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Rename_Ref_m_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Rename(9);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure ModifyAll_Rec_m_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.ModifyAll(Value, 7);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure DeleteAll_Rec_d_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure DeleteAll_Ref_d_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Truncate_Rec_d_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Truncate_Ref_d_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Rec_r_CUG() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Ref_r_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Rec_r_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Ref_r_CUG() Res: Text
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
    procedure ReadPermission_Rec_r_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.ReadPermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure ReadPermission_Ref_r_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.ReadPermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure WritePermission_Rec_i_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure WritePermission_Ref_i_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure WritePermission_Rec_m_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure WritePermission_Ref_m_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure WritePermission_Rec_d_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure WritePermission_Ref_d_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'imd')]
    procedure WritePermission_Rec_imd_CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'imd')]
    procedure WritePermission_Ref_imd_CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    procedure Insert_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure Insert_Ref__CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 5;
        R.Insert();
    end;

    procedure Modify_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure Modify_Ref__CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Field(2).Value := 7;
        R.Modify();
    end;

    procedure Delete_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure Delete_Ref__CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Delete();
    end;

    procedure Rename_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Rename(9);
    end;

    procedure DeleteAll_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.DeleteAll();
    end;

    procedure CalcFields_Rec__CUG() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure CalcFields_Ref__CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    procedure CalcSums_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure CalcSums_Ref__CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure ReadPermission_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.ReadPermission());
    end;

    procedure ReadPermission_Ref__CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.ReadPermission());
    end;

    procedure WritePermission_Rec__CUG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    procedure WritePermission_Ref__CUG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    procedure RGet_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure RGet_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Key_.Id := 1;
        R.Get(Key_.RecordId());
    end;

    procedure RFindEq_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Find('=');
    end;

    procedure RFindEq_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.Field(1).Value := 1;
        R.Find('=');
    end;

    procedure RFindFirst_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure RFindFirst_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindFirst();
    end;

    procedure RFindDash_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Find('-');
    end;

    procedure RFindDash_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.Find('-');
    end;

    procedure RFindSet_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure RFindSet_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindSet();
    end;

    procedure RNext_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.Next());
    end;

    procedure RNext_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Res := Format(R.Next());
    end;

    procedure RGetBySystemId_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.GetBySystemId(Sys);
    end;

    procedure RGetBySystemId_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.GetBySystemId(Sys);
    end;

    procedure RFindFirstNoRow_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure RFindFirstNoRow_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindFirst();
    end;

    procedure RFindFirstNoMatch_Rec_CUG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    procedure RFindFirstNoMatch_Ref_CUG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        R.FindFirst();
    end;

}
codeunit 79281 "LT IR CU N"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Ref_i_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 5;
        R.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Modify_Rec_m_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Modify_Ref_m_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Field(2).Value := 7;
        R.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Ref_d_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Rename_Rec_m_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Rename(9);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure Rename_Ref_m_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Rename(9);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure ModifyAll_Rec_m_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.ModifyAll(Value, 7);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure DeleteAll_Rec_d_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure DeleteAll_Ref_d_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.DeleteAll();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Truncate_Rec_d_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Truncate_Ref_d_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Truncate();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Rec_r_CUN() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Ref_r_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Rec_r_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Ref_r_CUN() Res: Text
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
    procedure ReadPermission_Rec_r_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.ReadPermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure ReadPermission_Ref_r_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.ReadPermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure WritePermission_Rec_i_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure WritePermission_Ref_i_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure WritePermission_Rec_m_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure WritePermission_Ref_m_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure WritePermission_Rec_d_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure WritePermission_Ref_d_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'imd')]
    procedure WritePermission_Rec_imd_CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'imd')]
    procedure WritePermission_Ref_imd_CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    procedure Insert_Rec__CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure CalcFields_Rec__CUN() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    procedure CalcFields_Ref__CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    procedure CalcSums_Rec__CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure CalcSums_Ref__CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure ReadPermission_Rec__CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.ReadPermission());
    end;

    procedure ReadPermission_Ref__CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.ReadPermission());
    end;

    procedure WritePermission_Rec__CUN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Res := Format(Row.WritePermission());
    end;

    procedure WritePermission_Ref__CUN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        Res := Format(R.WritePermission());
    end;

    procedure RGet_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure RGet_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Key_.Id := 1;
        R.Get(Key_.RecordId());
    end;

    procedure RFindEq_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Find('=');
    end;

    procedure RFindEq_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.Field(1).Value := 1;
        R.Find('=');
    end;

    procedure RFindFirst_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure RFindFirst_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindFirst();
    end;

    procedure RFindDash_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Find('-');
    end;

    procedure RFindDash_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.Find('-');
    end;

    procedure RFindSet_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure RFindSet_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindSet();
    end;

    procedure RNext_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Res := Format(Row.Next());
    end;

    procedure RNext_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Res := Format(R.Next());
    end;

    procedure RGetBySystemId_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.GetBySystemId(Sys);
    end;

    procedure RGetBySystemId_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.GetBySystemId(Sys);
    end;

    procedure RFindFirstNoRow_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindFirst();
    end;

    procedure RFindFirstNoRow_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindFirst();
    end;

    procedure RFindFirstNoMatch_Rec_CUN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.SetRange(Id, 99);
        Row.FindFirst();
    end;

    procedure RFindFirstNoMatch_Ref_CUN(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        F := R.Field(1);
        F.SetRange(99);
        R.FindFirst();
    end;

}
page 79282 "LT IR PG G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IR Prop I Row" = rimd, tabledata "LT IR Prop M Row" = rimd, tabledata "LT IR Prop D Row" = rimd, tabledata "LT IR Prop R Row" = rimd, tabledata "LT IR Head" = rimd;

    layout { }

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_PGG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_PGG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure RGet_Rec_PGG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure RGet_Ref_PGG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Key_.Id := 1;
        R.Get(Key_.RecordId());
    end;

    procedure RFindSet_Rec_PGG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure RFindSet_Ref_PGG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindSet();
    end;

}
page 79283 "LT IR PG N"
{
    layout { }

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_PGN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_PGN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Rec_r_PGN() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Ref_r_PGN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Rec_r_PGN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Ref_r_PGN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure RGet_Rec_PGN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

}
report 79284 "LT IR RP G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IR Prop I Row" = rimd, tabledata "LT IR Prop M Row" = rimd, tabledata "LT IR Prop D Row" = rimd, tabledata "LT IR Prop R Row" = rimd, tabledata "LT IR Head" = rimd;

    ProcessingOnly = true;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_RPG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_RPG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure RGet_Rec_RPG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure RGet_Ref_RPG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Key_.Id := 1;
        R.Get(Key_.RecordId());
    end;

    procedure RFindSet_Rec_RPG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure RFindSet_Ref_RPG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindSet();
    end;

}
report 79285 "LT IR RP N"
{
    ProcessingOnly = true;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_RPN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_RPN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Rec_r_RPN() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Ref_r_RPN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Rec_r_RPN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Ref_r_RPN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure RGet_Rec_RPN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

}
tableextension 79287 "LT IR TE N" extends "LT IR Host"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_TEN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_TEN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Rec_r_TEN() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Ref_r_TEN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Rec_r_TEN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Ref_r_TEN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure RGet_Rec_TEN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

}
pageextension 79289 "LT IR PE N" extends "LT IR Host Page"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_PEN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_PEN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Rec_r_PEN() Res: Text
    var
        Head: Record "LT IR Head";
    begin
        Head.Id := 1;
        Head.CalcFields(Total);
        Res := Format(Head.Total);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcFields_Ref_r_PEN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT IR Head");
        R.Field(1).Value := 1;
        F := R.Field(10);
        F.CalcField();
        Res := Format(F.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Rec_r_PEN() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure CalcSums_Ref_r_PEN() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure RGet_Rec_PEN(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

}
tableextension 79290 "LT IR TH G" extends "LT IR Host P"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_THG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_THG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure Insert_Rec__THG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure Insert_Ref__THG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 5;
        R.Insert();
    end;

    procedure Modify_Rec__THG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure Modify_Ref__THG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Field(2).Value := 7;
        R.Modify();
    end;

    procedure Delete_Rec__THG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure Delete_Ref__THG() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        R.Field(1).Value := 1;
        R.Delete();
    end;

    procedure RGet_Rec_THG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure RGet_Ref_THG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Key_.Id := 1;
        R.Get(Key_.RecordId());
    end;

    procedure RFindSet_Rec_THG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure RFindSet_Ref_THG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindSet();
    end;

}
pageextension 79291 "LT IR PH G" extends "LT IR Host Page P"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure Insert_Rec_i_PHG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure Delete_Rec_d_PHG() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure RGet_Rec_PHG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
    end;

    procedure RGet_Ref_PHG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        Key_.Id := 1;
        R.Get(Key_.RecordId());
    end;

    procedure RFindSet_Rec_PHG(Company: Text; Sys: Guid) Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.FindSet();
    end;

    procedure RFindSet_Ref_PHG(Company: Text; Sys: Guid) Res: Text
    var
        R: RecordRef;
        F: FieldRef;
        Key_: Record "LT Y19 Row";
    begin
        R.Open(Database::"LT Y19 Row");
        if Company <> '' then
            R.ChangeCompany(Company);
        R.FindSet();
    end;

}
codeunit 79292 "LT IR MED G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IR Prop I Row" = rimd, tabledata "LT IR Prop M Row" = rimd, tabledata "LT IR Prop D Row" = rimd, tabledata "LT IR Prop R Row" = rimd, tabledata "LT IR Head" = rimd;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure M_attr_i_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure M_prop_i_Rec_G() Res: Text
    var
        Row: Record "LT IR Prop I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure M_none_i_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure M_attr_m_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure M_prop_m_Rec_G() Res: Text
    var
        Row: Record "LT IR Prop M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure M_none_m_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure M_attr_d_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure M_prop_d_Rec_G() Res: Text
    var
        Row: Record "LT IR Prop D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure M_none_d_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure M_attr_r_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    procedure M_prop_r_Rec_G() Res: Text
    var
        Row: Record "LT IR Prop R Row";
    begin
        Row.Get(1);
    end;

    procedure M_none_r_Rec_G() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

}
codeunit 79293 "LT IR MED N"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure M_attr_i_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure M_prop_i_Rec_N() Res: Text
    var
        Row: Record "LT IR Prop I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure M_none_i_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure M_attr_m_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure M_prop_m_Rec_N() Res: Text
    var
        Row: Record "LT IR Prop M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure M_none_m_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure M_attr_d_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure M_prop_d_Rec_N() Res: Text
    var
        Row: Record "LT IR Prop D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure M_none_d_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure M_attr_r_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

    procedure M_prop_r_Rec_N() Res: Text
    var
        Row: Record "LT IR Prop R Row";
    begin
        Row.Get(1);
    end;

    procedure M_none_r_Rec_N() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
    end;

}
query 79294 "LT IR Q G"
{
    Permissions = tabledata "LT Y19 Row" = r;
    elements
    {
        dataitem(Row; "LT Y19 Row")
        {
            column(Id; Id) { }
        }
    }
}
query 79295 "LT IR Q N"
{
    elements
    {
        dataitem(Row; "LT Y19 Row")
        {
            column(Id; Id) { }
        }
    }
}
codeunit 79296 "LT IR QC G"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IR Prop I Row" = rimd, tabledata "LT IR Prop M Row" = rimd, tabledata "LT IR Prop D Row" = rimd, tabledata "LT IR Prop R Row" = rimd, tabledata "LT IR Head" = rimd;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure Q_G_r_G() Res: Text
    var
        Q: Query "LT IR Q G";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

    procedure Q_G_R0_G() Res: Text
    var
        Q: Query "LT IR Q G";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure Q_N_r_G() Res: Text
    var
        Q: Query "LT IR Q N";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

    procedure Q_N_R0_G() Res: Text
    var
        Q: Query "LT IR Q N";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

}
codeunit 79297 "LT IR QC N"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure Q_G_r_N() Res: Text
    var
        Q: Query "LT IR Q G";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

    procedure Q_G_R0_N() Res: Text
    var
        Q: Query "LT IR Q G";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure Q_N_r_N() Res: Text
    var
        Q: Query "LT IR Q N";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

    procedure Q_N_R0_N() Res: Text
    var
        Q: Query "LT IR Q N";
    begin
        Q.Open();
        Res := Format(Q.Read());
    end;

}
