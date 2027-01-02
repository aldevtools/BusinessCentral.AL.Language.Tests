// Fixtures for "LT Field Access Tests": fields with every Access and AllowInCustomizations
// value, a table extension, and a table with Access = Internal.
table 71559 "PkC Tab"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; FLocal; Text[30]) { Access = Local; }
        field(3; FInternal; Text[30]) { Access = Internal; }
        field(4; FProtected; Text[30]) { Access = Protected; }
        field(5; FPublic; Text[30]) { Access = Public; }
        field(6; FFlowLocal; Integer)
        {
            Access = Local;
            FieldClass = FlowField;
            CalcFormula = count("PkC Internal Tab");
        }
        field(7; FFilterInternal; Code[20]) { Access = Internal; FieldClass = FlowFilter; }
        field(8; FObsPending; Text[30]) { Access = Internal; ObsoleteState = Pending; ObsoleteReason = 'x'; }
        field(9; FObsRemoved; Text[30]) { Access = Local; ObsoleteState = Removed; ObsoleteReason = 'x'; }
        field(10; FDisabled; Text[30]) { Access = Protected; Enabled = false; }
        field(11; FCustNever; Text[30]) { AllowInCustomizations = Never; }
        field(12; FCustRead; Text[30]) { AllowInCustomizations = AsReadOnly; }
        field(13; FCustWrite; Text[30]) { AllowInCustomizations = AsReadWrite; }
        field(14; FCustLater; Text[30]) { AllowInCustomizations = ToBeClassified; }
        field(15; FCustNeverPublic; Text[30]) { Access = Local; AllowInCustomizations = AsReadWrite; }
    }
    keys { key(PK; "No.") { } }
}

tableextension 71558 "PkC Tab Ext" extends "PkC Tab"
{
    fields
    {
        field(71412; XNone; Text[30]) { }
        field(71413; XLocal; Text[30]) { Access = Local; }
        field(71414; XInternal; Text[30]) { Access = Internal; }
        field(71415; XProtected; Text[30]) { Access = Protected; }
        field(71416; XPublic; Text[30]) { Access = Public; }
    }
}

table 71560 "PkC Internal Tab"
{
    Access = Internal;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; FNone; Text[30]) { }
        field(3; FPublic; Text[30]) { Access = Public; }
        field(4; FInternal; Text[30]) { Access = Internal; }
        field(5; FLocal; Text[30]) { Access = Local; }
    }
    keys { key(PK; "No.") { } }
}
