// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 82937-82949, 82956-82958, 82971-82976, 82978-82981, tableextensions 82959 and
// 82970, helper codeunit 82982, report 82983, test codeunits 82984 and 82955; dependency-app tables in
// tests/al-language-xapp-a/TnxXaResolveTables.al and tests/al-language-xapp-b/TnxXbResolveTables.al; own tables 82935,
// 50083, 50194 for the cross-app cells.
// Probe: (AL Runner review round 1 of the TableFilter name resolution, issue 10179) the neighbors of TableFilterNameResolve.al:
// which table and which field Evaluate into a TableFilter field picks when several match. Unicode case (Ä/ä, Ø/ø, É/é, ß/SS/ẞ),
// field declaration order against field number, field classes (normal, Blob, FlowFilter, FlowField), disabled fields,
// table extension fields (base against extension, two extensions), CaptionClass, ObsoleteState Pending and Removed, system
// fields, table number forms, Decimal filter values, the languages of the texts inside a report (GlobalLanguage against
// CurrReport.Language, set in each trigger), and tables of dependency apps.
// Seen on BC on Linux (standalone app and this file on 27.5, 28.5 and 29.0, identical):
// - Names compare case-insensitively with Unicode rules, also for non-ASCII letters: "TNX ärger" finds "TNX Ärger A" (the
//   lowest id of the prefix matches); "TNX FASS" finds "Faß A" (ß = SS), "FAẞ" and "faß" too. Field names and captions alike.
// - Field prefix order is the DECLARATION order, not the field number: a field declared first wins over a lower number. Within
//   a table: normal and Blob fields first, then FlowFilter fields, then FlowFields. Base table fields come before extension
//   fields; within an extension declaration order; the first extension before the second, whatever the field numbers.
//   A field with Enabled = false is not found by name or prefix, only by number. An exact name always resolves.
// - Table prefix order is the lowest table id, not declaration order or alphabet.
// - A CaptionClass field is found by its name prefix; the CaptionClass text never matches (FieldNotFound). Format shows the
//   Caption, or the name when there is no Caption.
// - ObsoleteState Pending and Removed fields and tables are candidates like any other (by name, prefix and number).
// - System fields: "$systemId" and the prefix "$sys" match, "SystemId" does not; "Sys" finds SystemCreatedAt; the captions
//   "Created At" and "System ID" match; the numbers 2000000000 and 2000000001 match.
// - Table numbers: "50320", 050320, "050320", +50320 and "50320 :" resolve; 50320x gives Table -1; an unknown number gives
//   "Table <n>" with the number as written without leading zeros; 0 gives Table 0; a number too large gives Table -1.
// - Decimal filter values are stored normalized (9.90 -> 9.9, 00 -> 0, 09 -> 9); ranges keep what was written.
// - Inside a report: the error texts follow GlobalLanguage; captions in the texts (table caption in FieldNotFound, field
//   captions) and Format(Boolean) follow CurrReport.Language. CurrReport.Language starts equal to GlobalLanguage. Set in
//   OnPreReport, it holds in OnPreReport, OnAfterGetRecord and OnPostReport. Set in OnInitReport, it has no effect: reading it
//   right after the assignment, and in every later trigger, still gives GlobalLanguage.
// - Dependency apps (codeunit 82955): the table prefix picks the lowest table id over this app and its dependencies (a
//   dependency table with a lower id wins over this app's table and the other way round); an exact name wins over a lower id;
//   a dependency table number works. A table name cannot repeat in an app that depends on the app declaring it (AL0197), so
//   there is no same-name cell.
// BC versions: 27+


table 82937 "TNX Ärger A"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Ärger A F"; Integer) { }
        field(3; "ärger B F"; Integer) { }
        field(4; "Four"; Integer) { CaptionML = ENU = 'Ørken Cap'; }
        field(5; "Cap Five"; Integer) { CaptionML = ENU = 'Ärger Cap'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82938 "TNX ärger B"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82939 "TNX Øre A"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82940 "TNX øre B"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82941 "TNX Faß A"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82942 "TNX FaSS B"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82943 "TNX Éx Long"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82944 "TNX Éx"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82945 "TNX Uni Fld"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Éx Long"; Integer) { }
        field(3; "Éx"; Integer) { }
        field(4; "Ürg A"; Integer) { }
        field(5; "ürg B"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82946 "TNX Holder"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Flt; TableFilter) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 82947 "TNX Dt Mike"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82948 "TNX Dt Alpha"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82949 "TNX Dt Zulu"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82956 "TNX Order"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(9; "Dc Mike"; Integer) { }
        field(4; "Dc Zulu"; Integer) { }
        field(6; "Dc Alpha"; Integer) { }
        field(8; "Dd Blob"; Blob) { }
        field(7; "Dd Norm"; Integer) { }
        field(5; "Dd Filter"; Integer) { FieldClass = FlowFilter; }
        field(3; "Zq Mike"; Integer) { Caption = 'De Cap M'; }
        field(2; "Zq Zulu"; Integer) { Caption = 'De Cap Z'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82957 "TNX Cls"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Pre Cls"; Integer) { CaptionClass = '3,Cls Cap'; }
        field(3; "Pre Plain"; Integer) { Caption = 'Plain Cap'; }
        field(4; "Cls Four"; Integer) { CaptionClass = '3,Cls Four Class'; Caption = 'Cls Four Cap'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82958 "TNX Ext Base"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Low Base"; Integer) { }
        field(60000; "Pre Base"; Integer) { }
        field(3; "Zc Base"; Integer) { Caption = 'Zc Cap Base'; }
        field(60001; "Zb Field"; Integer) { Caption = 'Zed Base Cap'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

tableextension 82959 "TNX Ext Base Ext" extends "TNX Ext Base"
{
    fields
    {
        field(50310; "Pre Ext"; Integer) { }
        field(50311; "Low Ext"; Integer) { }
        field(50312; "Zed Ext"; Integer) { Caption = 'Zed Ext Cap'; }
        field(50313; "Zc Ext"; Integer) { Caption = 'Zc Cap Ext'; }
        field(50315; "Ord Hi"; Integer) { }
        field(50314; "Ord Lo"; Integer) { }
        field(50316; "Tw One"; Integer) { }
    }
}

tableextension 82970 "TNX Ext Base Ext2" extends "TNX Ext Base"
{
    fields
    {
        field(50309; "Tw Two"; Integer) { }
    }
}

table 82971 "TNX Kinds4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Kc Flow"; Integer) { FieldClass = FlowField; CalcFormula = count("TNX Holder"); Editable = false; Caption = 'Kc Cap Flow'; }
        field(3; "Kc Norm"; Integer) { Caption = 'Kc Cap Norm'; }
        field(4; "Kc Filter"; Integer) { FieldClass = FlowFilter; Caption = 'Kc Cap Filter'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82972 "TNX Obs"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Obs Pre Old"; Integer) { ObsoleteState = Pending; ObsoleteReason = 'probe'; ObsoleteTag = '1.0'; }
        field(3; "Obs Pre New"; Integer) { }
        field(4; "Oc Old"; Integer) { Caption = 'Oc Cap Old'; ObsoleteState = Pending; ObsoleteReason = 'probe'; ObsoleteTag = '1.0'; }
        field(5; "Oc New"; Integer) { Caption = 'Oc Cap New'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82973 "TNX ObsRem"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Rem Pre Old"; Integer) { ObsoleteState = Removed; ObsoleteReason = 'probe'; ObsoleteTag = '1.0'; }
        field(3; "Rem Pre New"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82974 "TNX ObsT A"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Pending;
    ObsoleteReason = 'probe';
    ObsoleteTag = '1.0';
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82975 "TNX ObsT B"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82976 "TNX Kinds2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Ka Disabled"; Integer) { Enabled = false; }
        field(3; "Ka Flow"; Integer) { FieldClass = FlowField; CalcFormula = count("TNX Holder"); Editable = false; }
        field(4; "Ka Filter"; Integer) { FieldClass = FlowFilter; }
        field(5; "Ka Norm"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82977 "TNX Kinds3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Kb Blob"; Blob) { }
        field(3; "Kb Norm"; Integer) { }
        field(4; "Kb Flow"; Integer) { FieldClass = FlowField; CalcFormula = count("TNX Holder"); Editable = false; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82978 "TNX Kinds"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Kd Disabled"; Integer) { Enabled = false; }
        field(3; "Kd Flow"; Integer) { FieldClass = FlowField; CalcFormula = count("TNX Holder"); Editable = false; }
        field(4; "Kd Filter"; Integer) { FieldClass = FlowFilter; }
        field(5; "Kd Blob"; Blob) { }
        field(6; "Kd Norm"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82979 "TNX Num"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82980 "TNX Dec"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82981 "TNX Doc"
{
    CaptionML = ENU = 'TNX Doc', DEU = 'TNX Beleg';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; "Amount XYZ"; Decimal) { CaptionML = ENU = 'Amount', DEU = 'Betrag'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 82982 "TNX Eval"
{
    procedure Ret(Value: Text): Text
    var
        H: Record "TNX Holder";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := Evaluate(H.Flt, Value);
        exit(Format(Ok) + '|[' + Format(H.Flt) + ']|' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    procedure Ret9(Value: Text): Text
    var
        H: Record "TNX Holder";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := Evaluate(H.Flt, Value, 9);
        exit(Format(Ok) + '|[' + Format(H.Flt) + ']|[' + Format(H.Flt, 0, 9) + ']|' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    procedure Bare(Value: Text): Text
    begin
        ClearLastError();
        asserterror BareInner(Value);
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure BareInner(Value: Text)
    var
        H: Record "TNX Holder";
    begin
        Evaluate(H.Flt, Value);
        Error('noerror:[%1]', Format(H.Flt));
    end;
}

report 82983 "TNX Lang Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Hit('row');
            end;
        }
    }

    var
        E: Codeunit "TNX Eval";
        Seen: Dictionary of [Text, Text];
        SetLang: Integer;
        SetAt: Text;

    procedure Setup(NewLang: Integer; NewAt: Text)
    begin
        SetLang := NewLang;
        SetAt := NewAt;
    end;

    procedure GetSeen(Name: Text): Text
    begin
        exit(Seen.Get(Name));
    end;

    local procedure Hit(Phase: Text)
    begin
        if (SetLang <> 0) and (SetAt = Phase) then
            CurrReport.Language := SetLang;
        Seen.Set(Phase + '.gl', Format(GlobalLanguage()));
        Seen.Set(Phase + '.cr', Format(CurrReport.Language));
        Seen.Set(Phase + '.tbl_unk', E.Ret('TNX Nope: No.=A'));
        Seen.Set(Phase + '.name', E.Ret('TNX Doc: Amount XYZ=5'));
        Seen.Set(Phase + '.f_deu', E.Ret('TNX Doc: Betrag=5'));
        Seen.Set(Phase + '.f_enu', E.Ret('TNX Doc: Amount=5'));
        Seen.Set(Phase + '.f_unk', E.Ret('TNX Doc: Nope=1'));
    end;

    trigger OnInitReport()
    begin
        Hit('init');
    end;

    trigger OnPreReport()
    begin
        Hit('pre');
    end;

    trigger OnPostReport()
    begin
        Hit('post');
    end;
}


codeunit 82984 "TNX Name Resolve R1 Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        E: Codeunit "TNX Eval";

    [Test]
    procedure Unicode_TableNames()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ae_lower', E.Ret('TNX ärger: No.=A'));
        Observer.Observe('ae_upper_prefix', E.Ret('TNX ÄRGER: No.=A'));
        Observer.Observe('ae_mixed_exact', E.Ret('TNX Ärger: No.=A'));
        Observer.Observe('ae_exact_lower', E.Ret('TNX ärger a: No.=A'));
        Observer.Observe('ae_exact_b', E.Ret('TNX ärger b: No.=A'));
        Observer.Observe('ae_exact_b_upper', E.Ret('TNX ÄRGER B: No.=A'));
        Observer.Observe('oe_lower', E.Ret('TNX øre: No.=A'));
        Observer.Observe('oe_upper', E.Ret('TNX ØRE: No.=A'));
        Observer.Observe('oe_b_upper', E.Ret('TNX ØRE B: No.=A'));
        Observer.Observe('ss_sharp_upper', E.Ret('TNX FAẞ: No.=A'));
        Observer.Observe('ss_sharp_lower', E.Ret('TNX faß: No.=A'));
        Observer.Observe('ss_ascii_upper', E.Ret('TNX FASS: No.=A'));
        Observer.Observe('ss_ascii_lower', E.Ret('TNX fass b: No.=A'));
        Observer.Observe('ex_lower', E.Ret('TNX éx: No.=A'));
        Observer.Observe('ex_upper', E.Ret('TNX ÉX: No.=A'));
        Observer.Observe('ex_exact', E.Ret('TNX Éx: No.=A'));
        Observer.Observe('ex_long_lower', E.Ret('TNX éx long: No.=A'));
        Observer.Observe('ex_dq_lower', E.Ret('"TNX éx": No.=A'));
        Observer.Expect('ae_lower', 'Yes|[TNX Ärger A: No.=A]||');
        Observer.Expect('ae_upper_prefix', 'Yes|[TNX Ärger A: No.=A]||');
        Observer.Expect('ae_mixed_exact', 'Yes|[TNX Ärger A: No.=A]||');
        Observer.Expect('ae_exact_lower', 'Yes|[TNX Ärger A: No.=A]||');
        Observer.Expect('ae_exact_b', 'Yes|[TNX ärger B: No.=A]||');
        Observer.Expect('ae_exact_b_upper', 'Yes|[TNX ärger B: No.=A]||');
        Observer.Expect('oe_lower', 'Yes|[TNX Øre A: No.=A]||');
        Observer.Expect('oe_upper', 'Yes|[TNX Øre A: No.=A]||');
        Observer.Expect('oe_b_upper', 'Yes|[TNX øre B: No.=A]||');
        Observer.Expect('ss_sharp_upper', 'Yes|[TNX Faß A: No.=A]||');
        Observer.Expect('ss_sharp_lower', 'Yes|[TNX Faß A: No.=A]||');
        Observer.Expect('ss_ascii_upper', 'Yes|[TNX Faß A: No.=A]||');
        Observer.Expect('ss_ascii_lower', 'Yes|[TNX FaSS B: No.=A]||');
        Observer.Expect('ex_lower', 'Yes|[TNX Éx: No.=A]||');
        Observer.Expect('ex_upper', 'Yes|[TNX Éx: No.=A]||');
        Observer.Expect('ex_exact', 'Yes|[TNX Éx: No.=A]||');
        Observer.Expect('ex_long_lower', 'Yes|[TNX Éx Long: No.=A]||');
        Observer.Expect('ex_dq_lower', 'Yes|[TNX Éx: No.=A]||');
        Observer.Verify();
    end;




    [Test]
    procedure Unicode_FieldNames()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ae_lower', E.Ret('TNX Ärger A: ärger=1'));
        Observer.Observe('ae_exact_case', E.Ret('TNX Ärger A: Ärger=1'));
        Observer.Observe('ae_upper', E.Ret('TNX Ärger A: ÄRGER A F=1'));
        Observer.Observe('ae_b_lower', E.Ret('TNX Ärger A: ärger b f=1'));
        Observer.Observe('cap_oe_lower', E.Ret('TNX Ärger A: ørken=1'));
        Observer.Observe('cap_oe_upper', E.Ret('TNX Ärger A: ØRKEN CAP=1'));
        Observer.Observe('cap_ae_lower', E.Ret('TNX Ärger A: ärger cap=1'));
        Observer.Observe('ex_lower', E.Ret('TNX Uni Fld: éx=1'));
        Observer.Observe('ex_upper', E.Ret('TNX Uni Fld: ÉX=1'));
        Observer.Observe('ex_long_lower', E.Ret('TNX Uni Fld: éx long=1'));
        Observer.Observe('ue_lower', E.Ret('TNX Uni Fld: ürg=1'));
        Observer.Observe('ue_b_upper', E.Ret('TNX Uni Fld: ÜRG B=1'));
        Observer.Observe('ue_dq_lower', E.Ret('TNX Uni Fld: "ürg"=1'));
        Observer.Expect('ae_lower', 'Yes|[TNX Ärger A: Ärger A F=1]||');
        Observer.Expect('ae_exact_case', 'Yes|[TNX Ärger A: Ärger A F=1]||');
        Observer.Expect('ae_upper', 'Yes|[TNX Ärger A: Ärger A F=1]||');
        Observer.Expect('ae_b_lower', 'Yes|[TNX Ärger A: ärger B F=1]||');
        Observer.Expect('cap_oe_lower', 'Yes|[TNX Ärger A: Ørken Cap=1]||');
        Observer.Expect('cap_oe_upper', 'Yes|[TNX Ärger A: Ørken Cap=1]||');
        Observer.Expect('cap_ae_lower', 'Yes|[TNX Ärger A: Ärger Cap=1]||');
        Observer.Expect('ex_lower', 'Yes|[TNX Uni Fld: Éx=1]||');
        Observer.Expect('ex_upper', 'Yes|[TNX Uni Fld: Éx=1]||');
        Observer.Expect('ex_long_lower', 'Yes|[TNX Uni Fld: Éx Long=1]||');
        Observer.Expect('ue_lower', 'Yes|[TNX Uni Fld: Ürg A=1]||');
        Observer.Expect('ue_b_upper', 'Yes|[TNX Uni Fld: ürg B=1]||');
        Observer.Expect('ue_dq_lower', 'Yes|[TNX Uni Fld: Ürg A=1]||');
        Observer.Verify();
    end;




    [Test]
    procedure Unicode_TableNames_Deu()
    var
        Observer: Codeunit "Probe Observer";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('ae_lower', E.Ret('TNX ärger: No.=A'));
        Observer.Observe('ae_exact_lower', E.Ret('TNX ärger a: No.=A'));
        Observer.Observe('ss_ascii_upper', E.Ret('TNX FASS: No.=A'));
        Observer.Observe('ex_lower', E.Ret('TNX éx: No.=A'));
        Observer.Observe('ue_field', E.Ret('TNX Uni Fld: ürg=1'));
        GlobalLanguage(Old);
        Observer.Expect('ae_lower', 'Ja|[TNX Ärger A: No.=A]||');
        Observer.Expect('ae_exact_lower', 'Ja|[TNX Ärger A: No.=A]||');
        Observer.Expect('ss_ascii_upper', 'Ja|[TNX Faß A: No.=A]||');
        Observer.Expect('ex_lower', 'Ja|[TNX Éx: No.=A]||');
        Observer.Expect('ue_field', 'Ja|[TNX Uni Fld: Ürg A=1]||');
        Observer.Verify();
    end;




    [Test]
    procedure CaptionClass_Prefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('pre', E.Ret('TNX Cls: Pre=1'));
        Observer.Observe('pre_cls_exact', E.Ret('TNX Cls: Pre Cls=1'));
        Observer.Observe('pre_plain', E.Ret('TNX Cls: Pre P=1'));
        Observer.Observe('class_text', E.Ret('TNX Cls: Cls Cap=1'));
        Observer.Observe('four_class_text', E.Ret('TNX Cls: Cls Four Class=1'));
        Observer.Observe('four_caption', E.Ret('TNX Cls: Cls Four Cap=1'));
        Observer.Observe('four_name', E.Ret('TNX Cls: Cls Four=1'));
        Observer.Observe('four_prefix', E.Ret('TNX Cls: Cls F=1'));
        Observer.Observe('plain_caption', E.Ret('TNX Cls: Plain Cap=1'));
        Observer.Observe('plain_prefix', E.Ret('TNX Cls: Plain=1'));
        Observer.Observe('number', E.Ret('TNX Cls: 2=1'));
        Observer.Observe('unknown_field', E.Ret('TNX Cls: Nope=1'));
        Observer.Expect('pre', 'Yes|[TNX Cls: Pre Cls=1]||');
        Observer.Expect('pre_cls_exact', 'Yes|[TNX Cls: Pre Cls=1]||');
        Observer.Expect('pre_plain', 'Yes|[TNX Cls: Plain Cap=1]||');
        Observer.Expect('class_text', 'No|[]|The value "TNX Cls: Cls Cap=1" can''t be evaluated into type TableFilter. The supplied field number ''Cls Cap'' cannot be found in the ''TNX Cls'' table.|Evaluate:FieldNotFound');
        Observer.Expect('four_class_text', 'No|[]|The value "TNX Cls: Cls Four Class=1" can''t be evaluated into type TableFilter. The supplied field number ''Cls Four Class'' cannot be found in the ''TNX Cls'' table.|Evaluate:FieldNotFound');
        Observer.Expect('four_caption', 'Yes|[TNX Cls: Cls Four Cap=1]||');
        Observer.Expect('four_name', 'Yes|[TNX Cls: Cls Four Cap=1]||');
        Observer.Expect('four_prefix', 'Yes|[TNX Cls: Cls Four Cap=1]||');
        Observer.Expect('plain_caption', 'Yes|[TNX Cls: Plain Cap=1]||');
        Observer.Expect('plain_prefix', 'Yes|[TNX Cls: Plain Cap=1]||');
        Observer.Expect('number', 'Yes|[TNX Cls: Pre Cls=1]||');
        Observer.Expect('unknown_field', 'No|[]|The value "TNX Cls: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Cls'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure TableExtension_FieldOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('pre', E.Ret('TNX Ext Base: Pre=1'));
        Observer.Observe('pre_ext_exact', E.Ret('TNX Ext Base: Pre Ext=1'));
        Observer.Observe('pre_base_exact', E.Ret('TNX Ext Base: Pre Base=1'));
        Observer.Observe('pre_e', E.Ret('TNX Ext Base: Pre E=1'));
        Observer.Observe('low', E.Ret('TNX Ext Base: Low=1'));
        Observer.Observe('low_ext', E.Ret('TNX Ext Base: Low E=1'));
        Observer.Observe('zed_caption', E.Ret('TNX Ext Base: Zed=1'));
        Observer.Observe('zed_ext_cap', E.Ret('TNX Ext Base: Zed Ext=1'));
        Observer.Observe('zed_base_cap', E.Ret('TNX Ext Base: Zed Base=1'));
        Observer.Observe('zed_ext_name', E.Ret('TNX Ext Base: Zed E=1'));
        Observer.Observe('zc_caption_prefix', E.Ret('TNX Ext Base: Zc Cap=1'));
        Observer.Observe('zc_name_prefix', E.Ret('TNX Ext Base: Zc=1'));
        Observer.Observe('ord_prefix', E.Ret('TNX Ext Base: Ord=1'));
        Observer.Observe('tw_two_extensions', E.Ret('TNX Ext Base: Tw=1'));
        Observer.Observe('tw_two_exact', E.Ret('TNX Ext Base: Tw Two=1'));
        Observer.Observe('ext_number', E.Ret('TNX Ext Base: 50310=1'));
        Observer.Observe('unknown_field', E.Ret('TNX Ext Base: Nope=1'));
        Observer.Expect('pre', 'Yes|[TNX Ext Base: Pre Base=1]||');
        Observer.Expect('pre_ext_exact', 'Yes|[TNX Ext Base: Pre Ext=1]||');
        Observer.Expect('pre_base_exact', 'Yes|[TNX Ext Base: Pre Base=1]||');
        Observer.Expect('pre_e', 'Yes|[TNX Ext Base: Pre Ext=1]||');
        Observer.Expect('low', 'Yes|[TNX Ext Base: Low Base=1]||');
        Observer.Expect('low_ext', 'Yes|[TNX Ext Base: Low Ext=1]||');
        Observer.Expect('zed_caption', 'Yes|[TNX Ext Base: Zed Ext Cap=1]||');
        Observer.Expect('zed_ext_cap', 'Yes|[TNX Ext Base: Zed Ext Cap=1]||');
        Observer.Expect('zed_base_cap', 'Yes|[TNX Ext Base: Zed Base Cap=1]||');
        Observer.Expect('zed_ext_name', 'Yes|[TNX Ext Base: Zed Ext Cap=1]||');
        Observer.Expect('zc_caption_prefix', 'Yes|[TNX Ext Base: Zc Cap Base=1]||');
        Observer.Expect('zc_name_prefix', 'Yes|[TNX Ext Base: Zc Cap Base=1]||');
        Observer.Expect('ord_prefix', 'Yes|[TNX Ext Base: Ord Hi=1]||');
        Observer.Expect('tw_two_extensions', 'Yes|[TNX Ext Base: Tw One=1]||');
        Observer.Expect('tw_two_exact', 'Yes|[TNX Ext Base: Tw Two=1]||');
        Observer.Expect('ext_number', 'Yes|[TNX Ext Base: Pre Ext=1]||');
        Observer.Expect('unknown_field', 'No|[]|The value "TNX Ext Base: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Ext Base'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Obsolete_FieldsAndTables()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('pending_prefix', E.Ret('TNX Obs: Obs Pre=1'));
        Observer.Observe('pending_exact', E.Ret('TNX Obs: Obs Pre Old=1'));
        Observer.Observe('pending_caption_prefix', E.Ret('TNX Obs: Oc C=1'));
        Observer.Observe('pending_caption_exact', E.Ret('TNX Obs: Oc Cap Old=1'));
        Observer.Observe('pending_number', E.Ret('TNX Obs: 2=1'));
        Observer.Observe('removed_prefix', E.Ret('TNX ObsRem: Rem Pre=1'));
        Observer.Observe('removed_exact', E.Ret('TNX ObsRem: Rem Pre Old=1'));
        Observer.Observe('removed_new', E.Ret('TNX ObsRem: Rem Pre New=1'));
        Observer.Observe('removed_number', E.Ret('TNX ObsRem: 2=1'));
        Observer.Observe('table_pending_prefix', E.Ret('TNX ObsT: No.=A'));
        Observer.Observe('table_pending_exact', E.Ret('TNX ObsT A: No.=A'));
        Observer.Observe('table_pending_number', E.Ret('50315: No.=A'));
        Observer.Expect('pending_prefix', 'Yes|[TNX Obs: Obs Pre Old=1]||');
        Observer.Expect('pending_exact', 'Yes|[TNX Obs: Obs Pre Old=1]||');
        Observer.Expect('pending_caption_prefix', 'Yes|[TNX Obs: Oc Cap Old=1]||');
        Observer.Expect('pending_caption_exact', 'Yes|[TNX Obs: Oc Cap Old=1]||');
        Observer.Expect('pending_number', 'Yes|[TNX Obs: Obs Pre Old=1]||');
        Observer.Expect('removed_prefix', 'Yes|[TNX ObsRem: Rem Pre Old=1]||');
        Observer.Expect('removed_exact', 'Yes|[TNX ObsRem: Rem Pre Old=1]||');
        Observer.Expect('removed_new', 'Yes|[TNX ObsRem: Rem Pre New=1]||');
        Observer.Expect('removed_number', 'Yes|[TNX ObsRem: Rem Pre Old=1]||');
        Observer.Expect('table_pending_prefix', 'Yes|[TNX ObsT A: No.=A]||');
        Observer.Expect('table_pending_exact', 'Yes|[TNX ObsT A: No.=A]||');
        Observer.Expect('table_pending_number', 'No|[]|The value "50315: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 50315 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 50315 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure FieldKinds_Prefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('kd', E.Ret('TNX Kinds: Kd=1'));
        Observer.Observe('kd_disabled_exact', E.Ret('TNX Kinds: Kd Disabled=1'));
        Observer.Observe('kd_dis', E.Ret('TNX Kinds: Kd Dis=1'));
        Observer.Observe('kd_f', E.Ret('TNX Kinds: Kd F=1'));
        Observer.Observe('kd_fl', E.Ret('TNX Kinds: Kd Fl=1'));
        Observer.Observe('kd_fi', E.Ret('TNX Kinds: Kd Fi=1'));
        Observer.Observe('kd_blob', E.Ret('TNX Kinds: Kd B=1'));
        Observer.Observe('kd_norm', E.Ret('TNX Kinds: Kd N=1'));
        Observer.Observe('kd_disabled_number', E.Ret('TNX Kinds: 2=1'));
        Observer.Observe('kd_blob_number', E.Ret('TNX Kinds: 5=1'));
        Observer.Observe('ka', E.Ret('TNX Kinds2: Ka=1'));
        Observer.Observe('ka_f', E.Ret('TNX Kinds2: Ka F=1'));
        Observer.Observe('ka_n', E.Ret('TNX Kinds2: Ka N=1'));
        Observer.Observe('ka_dis', E.Ret('TNX Kinds2: Ka Dis=1'));
        Observer.Observe('kc', E.Ret('TNX Kinds4: Kc=1'));
        Observer.Observe('kc_cap', E.Ret('TNX Kinds4: Kc Cap=1'));
        Observer.Observe('kc_cap_f', E.Ret('TNX Kinds4: Kc Cap F=1'));
        Observer.Observe('kc_cap_fl', E.Ret('TNX Kinds4: Kc Cap Fl=1'));
        Observer.Observe('kb', E.Ret('TNX Kinds3: Kb=1'));
        Observer.Observe('kb_b', E.Ret('TNX Kinds3: Kb B=1'));
        Observer.Observe('kb_n', E.Ret('TNX Kinds3: Kb N=1'));
        Observer.Observe('kb_f', E.Ret('TNX Kinds3: Kb F=1'));
        Observer.Expect('kd', 'Yes|[TNX Kinds: Kd Blob=*]||');
        Observer.Expect('kd_disabled_exact', 'No|[]|The value "TNX Kinds: Kd Disabled=1" can''t be evaluated into type TableFilter. The supplied field number ''Kd Disabled'' cannot be found in the ''TNX Kinds'' table.|Evaluate:FieldNotFound');
        Observer.Expect('kd_dis', 'No|[]|The value "TNX Kinds: Kd Dis=1" can''t be evaluated into type TableFilter. The supplied field number ''Kd Dis'' cannot be found in the ''TNX Kinds'' table.|Evaluate:FieldNotFound');
        Observer.Expect('kd_f', 'Yes|[TNX Kinds: Kd Filter=1]||');
        Observer.Expect('kd_fl', 'Yes|[TNX Kinds: Kd Flow=1]||');
        Observer.Expect('kd_fi', 'Yes|[TNX Kinds: Kd Filter=1]||');
        Observer.Expect('kd_blob', 'Yes|[TNX Kinds: Kd Blob=*]||');
        Observer.Expect('kd_norm', 'Yes|[TNX Kinds: Kd Norm=1]||');
        Observer.Expect('kd_disabled_number', 'Yes|[TNX Kinds: Kd Disabled=1]||');
        Observer.Expect('kd_blob_number', 'Yes|[TNX Kinds: Kd Blob=*]||');
        Observer.Expect('ka', 'Yes|[TNX Kinds2: Ka Norm=1]||');
        Observer.Expect('ka_f', 'Yes|[TNX Kinds2: Ka Filter=1]||');
        Observer.Expect('ka_n', 'Yes|[TNX Kinds2: Ka Norm=1]||');
        Observer.Expect('ka_dis', 'No|[]|The value "TNX Kinds2: Ka Dis=1" can''t be evaluated into type TableFilter. The supplied field number ''Ka Dis'' cannot be found in the ''TNX Kinds2'' table.|Evaluate:FieldNotFound');
        Observer.Expect('kc', 'Yes|[TNX Kinds4: Kc Cap Norm=1]||');
        Observer.Expect('kc_cap', 'Yes|[TNX Kinds4: Kc Cap Norm=1]||');
        Observer.Expect('kc_cap_f', 'Yes|[TNX Kinds4: Kc Cap Filter=1]||');
        Observer.Expect('kc_cap_fl', 'Yes|[TNX Kinds4: Kc Cap Flow=1]||');
        Observer.Expect('kb', 'Yes|[TNX Kinds3: Kb Blob=*]||');
        Observer.Expect('kb_b', 'Yes|[TNX Kinds3: Kb Blob=*]||');
        Observer.Expect('kb_n', 'Yes|[TNX Kinds3: Kb Norm=1]||');
        Observer.Expect('kb_f', 'Yes|[TNX Kinds3: Kb Flow=1]||');
        Observer.Verify();
    end;




    [Test]
    procedure SystemFields_Names()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('sys_id', E.Ret('TNX Kinds: SystemId=1'));
        Observer.Observe('sys_id_dq', E.Ret('TNX Kinds: "$systemId"=1'));
        Observer.Observe('sys_dollar', E.Ret('TNX Kinds: $systemId=1'));
        Observer.Observe('sys_dollar_guid', E.Ret('TNX Kinds: $systemId=00000000-0000-0000-0000-000000000001'));
        Observer.Observe('sys_dollar_prefix', E.Ret('TNX Kinds: $sys=00000000-0000-0000-0000-000000000001'));
        Observer.Observe('sys_prefix', E.Ret('TNX Kinds: Sys=1/2/2020'));
        Observer.Observe('sys_created', E.Ret('TNX Kinds: SystemCreatedAt=1/2/2020'));
        Observer.Observe('sys_modified', E.Ret('TNX Kinds: SystemModifiedAt=1/2/2020'));
        Observer.Observe('sys_created_by', E.Ret('TNX Kinds: SystemCreatedBy=00000000-0000-0000-0000-000000000001'));
        Observer.Observe('sys_created_caption', E.Ret('TNX Kinds: Created At=1/2/2020'));
        Observer.Observe('sys_caption_system_id', E.Ret('TNX Kinds: System ID=00000000-0000-0000-0000-000000000001'));
        Observer.Observe('sys_number', E.Ret('TNX Kinds: 2000000000=00000000-0000-0000-0000-000000000001'));
        Observer.Observe('sys_number_created', E.Ret('TNX Kinds: 2000000001=1/2/2020'));
        Observer.Expect('sys_id', 'No|[]|The value "TNX Kinds: SystemId=1" can''t be evaluated into type TableFilter. The supplied field number ''SystemId'' cannot be found in the ''TNX Kinds'' table.|Evaluate:FieldNotFound');
        Observer.Expect('sys_id_dq', 'No|[]|The value "TNX Kinds: "$systemId"=1" can''t be evaluated into type TableFilter. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|Evaluate:InvalidFilterExpression');
        Observer.Expect('sys_dollar', 'No|[]|The value "TNX Kinds: $systemId=1" can''t be evaluated into type TableFilter. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|Evaluate:InvalidFilterExpression');
        Observer.Expect('sys_dollar_guid', 'Yes|[TNX Kinds: System ID={00000000-0000-0000-0000-000000000001}]||');
        Observer.Expect('sys_dollar_prefix', 'Yes|[TNX Kinds: System ID={00000000-0000-0000-0000-000000000001}]||');
        Observer.Expect('sys_prefix', 'Yes|[TNX Kinds: Created At=01/02/20 12:00 AM..01/02/20 11:59:59 PM]||');
        Observer.Expect('sys_created', 'Yes|[TNX Kinds: Created At=01/02/20 12:00 AM..01/02/20 11:59:59 PM]||');
        Observer.Expect('sys_modified', 'Yes|[TNX Kinds: Modified At=01/02/20 12:00 AM..01/02/20 11:59:59 PM]||');
        Observer.Expect('sys_created_by', 'Yes|[TNX Kinds: Created By={00000000-0000-0000-0000-000000000001}]||');
        Observer.Expect('sys_created_caption', 'Yes|[TNX Kinds: Created At=01/02/20 12:00 AM..01/02/20 11:59:59 PM]||');
        Observer.Expect('sys_caption_system_id', 'Yes|[TNX Kinds: System ID={00000000-0000-0000-0000-000000000001}]||');
        Observer.Expect('sys_number', 'Yes|[TNX Kinds: System ID={00000000-0000-0000-0000-000000000001}]||');
        Observer.Expect('sys_number_created', 'Yes|[TNX Kinds: Created At=01/02/20 12:00 AM..01/02/20 11:59:59 PM]||');
        Observer.Verify();
    end;




    [Test]
    procedure DeclarationOrder_TablesAndFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('tbl_three', E.Ret('TNX Dt: No.=A'));
        Observer.Observe('tbl_alpha_exact', E.Ret('TNX Dt Alpha: No.=A'));
        Observer.Observe('fld_three', E.Ret('TNX Order: Dc=1'));
        Observer.Observe('fld_blob_norm_filter', E.Ret('TNX Order: Dd=1'));
        Observer.Observe('fld_caption_prefix', E.Ret('TNX Order: De Cap=1'));
        Observer.Expect('tbl_three', 'Yes|[TNX Dt Mike: No.=A]||');
        Observer.Expect('tbl_alpha_exact', 'Yes|[TNX Dt Alpha: No.=A]||');
        Observer.Expect('fld_three', 'Yes|[TNX Order: Dc Mike=1]||');
        Observer.Expect('fld_blob_norm_filter', 'Yes|[TNX Order: Dd Blob=*]||');
        Observer.Expect('fld_caption_prefix', 'Yes|[TNX Order: De Cap M=1]||');
        Observer.Verify();
    end;




    [Test]
    procedure TableNumber_Forms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('known', E.Ret('50320: No.=A'));
        Observer.Observe('known_space', E.Ret('50320 : No.=A'));
        Observer.Observe('known_dq', E.Ret('"50320": No.=A'));
        Observer.Observe('known_zero', E.Ret('050320: No.=A'));
        Observer.Observe('known_dq_zero', E.Ret('"050320": No.=A'));
        Observer.Observe('known_plus', E.Ret('+50320: No.=A'));
        Observer.Observe('known_trail', E.Ret('50320x: No.=A'));
        Observer.Observe('unknown', E.Ret('99499: No.=A'));
        Observer.Observe('unknown_dq', E.Ret('"99499": No.=A'));
        Observer.Observe('unknown_zero', E.Ret('099499: No.=A'));
        Observer.Observe('unknown_dq_zero', E.Ret('"099499": No.=A'));
        Observer.Observe('zero', E.Ret('0: No.=A'));
        Observer.Observe('minus_one', E.Ret('-1: No.=A'));
        Observer.Observe('huge', E.Ret('99999999999: No.=A'));
        Observer.Observe('dq_empty', E.Ret('"": No.=A'));
        Observer.Expect('known', 'No|[]|The value "50320: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 50320 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 50320 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('known_space', 'No|[]|The value "50320 : No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 50320 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 50320 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('known_dq', 'No|[]|The value ""50320": No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 50320 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 50320 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('known_zero', 'No|[]|The value "050320: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 50320 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 50320 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('known_dq_zero', 'No|[]|The value ""050320": No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 50320 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 50320 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('known_plus', 'No|[]|The value "+50320: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 50320 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 50320 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('known_trail', 'No|[]|The value "50320x: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('unknown', 'No|[]|The value "99499: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('unknown_dq', 'No|[]|The value ""99499": No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('unknown_zero', 'No|[]|The value "099499: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('unknown_dq_zero', 'No|[]|The value ""099499": No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('zero', 'No|[]|The value "0: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('minus_one', 'No|[]|The value "-1: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('huge', 'No|[]|The value "99999999999: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('dq_empty', 'No|[]|The value """: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure TableNumber_Forms_Bare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('unknown', E.Bare('99499: No.=A'));
        Observer.Observe('unknown_dq', E.Bare('"99499": No.=A'));
        Observer.Observe('unknown_zero', E.Bare('099499: No.=A'));
        Observer.Observe('zero', E.Bare('0: No.=A'));
        Observer.Observe('huge', E.Bare('99999999999: No.=A'));
        Observer.Expect('unknown', 'The value "99499: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('unknown_dq', 'The value ""99499": No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('unknown_zero', 'The value "099499: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('zero', 'The value "0: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('huge', 'The value "99999999999: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Decimal_Digits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('d5', E.Ret('TNX Dec: Amount=5'));
        Observer.Observe('d0', E.Ret('TNX Dec: Amount=0'));
        Observer.Observe('d9', E.Ret('TNX Dec: Amount=9'));
        Observer.Observe('d1', E.Ret('TNX Dec: Amount=1'));
        Observer.Observe('d00', E.Ret('TNX Dec: Amount=00'));
        Observer.Observe('d09', E.Ret('TNX Dec: Amount=09'));
        Observer.Observe('d90', E.Ret('TNX Dec: Amount=9.90'));
        Observer.Observe('neg9', E.Ret('TNX Dec: Amount=-9'));
        Observer.Observe('d05', E.Ret('TNX Dec: Amount=0.5'));
        Observer.Observe('r09', E.Ret('TNX Dec: Amount=0..9'));
        Observer.Observe('ne0', E.Ret('TNX Dec: Amount=<>0'));
        Observer.Observe('or09', E.Ret('TNX Dec: Amount=0|9'));
        Observer.Observe('gt9', E.Ret('TNX Dec: Amount=>9'));
        Observer.Observe('d10', E.Ret('TNX Dec: Amount=10'));
        Observer.Expect('d5', 'Yes|[TNX Dec: Amount=5]||');
        Observer.Expect('d0', 'Yes|[TNX Dec: Amount=0]||');
        Observer.Expect('d9', 'Yes|[TNX Dec: Amount=9]||');
        Observer.Expect('d1', 'Yes|[TNX Dec: Amount=1]||');
        Observer.Expect('d00', 'Yes|[TNX Dec: Amount=0]||');
        Observer.Expect('d09', 'Yes|[TNX Dec: Amount=9]||');
        Observer.Expect('d90', 'Yes|[TNX Dec: Amount=9.9]||');
        Observer.Expect('neg9', 'Yes|[TNX Dec: Amount=-9]||');
        Observer.Expect('d05', 'Yes|[TNX Dec: Amount=0.5]||');
        Observer.Expect('r09', 'Yes|[TNX Dec: Amount=0..9]||');
        Observer.Expect('ne0', 'Yes|[TNX Dec: Amount=<>0]||');
        Observer.Expect('or09', 'Yes|[TNX Dec: Amount=0|9]||');
        Observer.Expect('gt9', 'Yes|[TNX Dec: Amount=>9]||');
        Observer.Expect('d10', 'Yes|[TNX Dec: Amount=10]||');
        Observer.Verify();
    end;




    [Test]
    procedure Decimal_Digits_Format9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('d5', E.Ret9('TNX Dec: Amount=5'));
        Observer.Observe('d0', E.Ret9('TNX Dec: Amount=0'));
        Observer.Observe('d9', E.Ret9('TNX Dec: Amount=9'));
        Observer.Observe('d1', E.Ret9('TNX Dec: Amount=1'));
        Observer.Observe('d90', E.Ret9('TNX Dec: Amount=9.90'));
        Observer.Observe('neg9', E.Ret9('TNX Dec: Amount=-9'));
        Observer.Observe('r09', E.Ret9('TNX Dec: Amount=0..9'));
        Observer.Observe('gt9', E.Ret9('TNX Dec: Amount=>9'));
        Observer.Expect('d5', 'Yes|[TNX Dec: Amount=5]|[TNX Dec: Amount=5]||');
        Observer.Expect('d0', 'Yes|[TNX Dec: Amount=0]|[TNX Dec: Amount=0]||');
        Observer.Expect('d9', 'Yes|[TNX Dec: Amount=9]|[TNX Dec: Amount=9]||');
        Observer.Expect('d1', 'Yes|[TNX Dec: Amount=1]|[TNX Dec: Amount=1]||');
        Observer.Expect('d90', 'Yes|[TNX Dec: Amount=9.9]|[TNX Dec: Amount=9.9]||');
        Observer.Expect('neg9', 'Yes|[TNX Dec: Amount=-9]|[TNX Dec: Amount=-9]||');
        Observer.Expect('r09', 'Yes|[TNX Dec: Amount=0..9]|[TNX Dec: Amount=0..9]||');
        Observer.Expect('gt9', 'Yes|[TNX Dec: Amount=>9]|[TNX Dec: Amount=>9]||');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtPre_init()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('init.gl'));
        Observer.Observe('cr', Rep.GetSeen('init.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('init.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('init.name'));
        Observer.Observe('f_deu', Rep.GetSeen('init.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('init.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('init.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtPre_pre()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('pre.gl'));
        Observer.Observe('cr', Rep.GetSeen('pre.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('pre.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('pre.name'));
        Observer.Observe('f_deu', Rep.GetSeen('pre.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('pre.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('pre.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Beleg'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtPre_row()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('row.gl'));
        Observer.Observe('cr', Rep.GetSeen('row.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('row.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('row.name'));
        Observer.Observe('f_deu', Rep.GetSeen('row.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('row.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('row.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Beleg'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtPre_post()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('post.gl'));
        Observer.Observe('cr', Rep.GetSeen('post.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('post.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('post.name'));
        Observer.Observe('f_deu', Rep.GetSeen('post.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('post.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('post.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Beleg'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_Cr1033_AtPre_init()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(1033, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('init.gl'));
        Observer.Observe('cr', Rep.GetSeen('init.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('init.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('init.name'));
        Observer.Observe('f_deu', Rep.GetSeen('init.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('init.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('init.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Beleg'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_Cr1033_AtPre_pre()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(1033, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('pre.gl'));
        Observer.Observe('cr', Rep.GetSeen('pre.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('pre.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('pre.name'));
        Observer.Observe('f_deu', Rep.GetSeen('pre.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('pre.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('pre.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|Der Wert "TNX Doc: Betrag=5" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Betrag'' kann in der Tabelle ''TNX Doc'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Doc'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_Cr1033_AtPre_row()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(1033, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('row.gl'));
        Observer.Observe('cr', Rep.GetSeen('row.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('row.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('row.name'));
        Observer.Observe('f_deu', Rep.GetSeen('row.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('row.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('row.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|Der Wert "TNX Doc: Betrag=5" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Betrag'' kann in der Tabelle ''TNX Doc'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Doc'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_Cr1033_AtPre_post()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(1033, 'pre');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('post.gl'));
        Observer.Observe('cr', Rep.GetSeen('post.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('post.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('post.name'));
        Observer.Observe('f_deu', Rep.GetSeen('post.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('post.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('post.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|Der Wert "TNX Doc: Betrag=5" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Betrag'' kann in der Tabelle ''TNX Doc'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Doc'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtInit_init()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'init');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('init.gl'));
        Observer.Observe('cr', Rep.GetSeen('init.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('init.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('init.name'));
        Observer.Observe('f_deu', Rep.GetSeen('init.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('init.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('init.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtInit_pre()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'init');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('pre.gl'));
        Observer.Observe('cr', Rep.GetSeen('pre.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('pre.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('pre.name'));
        Observer.Observe('f_deu', Rep.GetSeen('pre.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('pre.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('pre.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtInit_row()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'init');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('row.gl'));
        Observer.Observe('cr', Rep.GetSeen('row.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('row.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('row.name'));
        Observer.Observe('f_deu', Rep.GetSeen('row.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('row.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('row.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_Cr1031_AtInit_post()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(1031, 'init');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('post.gl'));
        Observer.Observe('cr', Rep.GetSeen('post.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('post.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('post.name'));
        Observer.Observe('f_deu', Rep.GetSeen('post.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('post.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('post.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_CrUnset_init()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('init.gl'));
        Observer.Observe('cr', Rep.GetSeen('init.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('init.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('init.name'));
        Observer.Observe('f_deu', Rep.GetSeen('init.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('init.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('init.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Beleg'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_CrUnset_pre()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('pre.gl'));
        Observer.Observe('cr', Rep.GetSeen('pre.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('pre.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('pre.name'));
        Observer.Observe('f_deu', Rep.GetSeen('pre.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('pre.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('pre.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Beleg'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_CrUnset_row()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('row.gl'));
        Observer.Observe('cr', Rep.GetSeen('row.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('row.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('row.name'));
        Observer.Observe('f_deu', Rep.GetSeen('row.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('row.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('row.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Beleg'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1031_CrUnset_post()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('post.gl'));
        Observer.Observe('cr', Rep.GetSeen('post.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('post.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('post.name'));
        Observer.Observe('f_deu', Rep.GetSeen('post.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('post.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('post.f_unk'));
        Observer.Expect('gl', '1031');
        Observer.Expect('cr', '1031');
        Observer.Expect('tbl_unk', 'Nein|[]|Der Wert "TNX Nope: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_deu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_enu', 'Ja|[TNX Doc: Betrag=5]||');
        Observer.Expect('f_unk', 'Nein|[]|Der Wert "TNX Doc: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNX Beleg'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_CrUnset_init()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('init.gl'));
        Observer.Observe('cr', Rep.GetSeen('init.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('init.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('init.name'));
        Observer.Observe('f_deu', Rep.GetSeen('init.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('init.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('init.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_CrUnset_pre()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('pre.gl'));
        Observer.Observe('cr', Rep.GetSeen('pre.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('pre.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('pre.name'));
        Observer.Observe('f_deu', Rep.GetSeen('pre.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('pre.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('pre.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_CrUnset_row()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('row.gl'));
        Observer.Observe('cr', Rep.GetSeen('row.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('row.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('row.name'));
        Observer.Observe('f_deu', Rep.GetSeen('row.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('row.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('row.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Gl1033_CrUnset_post()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "TNX Lang Report";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Rep.Setup(0, '');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        GlobalLanguage(Old);
        Observer.Observe('gl', Rep.GetSeen('post.gl'));
        Observer.Observe('cr', Rep.GetSeen('post.cr'));
        Observer.Observe('tbl_unk', Rep.GetSeen('post.tbl_unk'));
        Observer.Observe('name', Rep.GetSeen('post.name'));
        Observer.Observe('f_deu', Rep.GetSeen('post.f_deu'));
        Observer.Observe('f_enu', Rep.GetSeen('post.f_enu'));
        Observer.Observe('f_unk', Rep.GetSeen('post.f_unk'));
        Observer.Expect('gl', '1033');
        Observer.Expect('cr', '1033');
        Observer.Expect('tbl_unk', 'No|[]|The value "TNX Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_deu', 'No|[]|The value "TNX Doc: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_enu', 'Yes|[TNX Doc: Amount=5]||');
        Observer.Expect('f_unk', 'No|[]|The value "TNX Doc: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNX Doc'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;



}

table 82935 "TNX Xa One B"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}


table 50083 "TNX Xb Two A"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 50194 "TNX Xd Four Long"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 82955 "TNX Cross App Resolve"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        E: Codeunit "TNX Eval";

    [Test]
    procedure LowestId_AcrossApps()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dep_lower_than_own', E.Ret('TNX Xa One: No.=A'));
        Observer.Observe('own_lower_than_dep', E.Ret('TNX Xb Two: No.=A'));
        Observer.Observe('two_deps_second_has_lower_id', E.Ret('TNX Xc Three: No.=A'));
        Observer.Observe('dep_exact_vs_own_lower_prefix', E.Ret('TNX Xd Four: No.=A'));
        Observer.Observe('own_prefix_long_full', E.Ret('TNX Xd Four Long: No.=A'));
        Observer.Observe('dep_number', E.Ret('61353: No.=A'));
        Observer.Observe('dep_number_dq', E.Ret('"61353": No.=A'));
        Observer.Expect('dep_lower_than_own', 'Yes|[TNX Xa One A: No.=A]||');
        Observer.Expect('own_lower_than_dep', 'Yes|[TNX Xb Two A: No.=A]||');
        Observer.Expect('two_deps_second_has_lower_id', 'Yes|[TNX Xc Three B: No.=A]||');
        Observer.Expect('dep_exact_vs_own_lower_prefix', 'Yes|[TNX Xd Four: No.=A]||');
        Observer.Expect('own_prefix_long_full', 'Yes|[TNX Xd Four Long: No.=A]||');
        Observer.Expect('dep_number', 'Yes|[TNX Xa One A: No.=A]||');
        Observer.Expect('dep_number_dq', 'Yes|[TNX Xa One A: No.=A]||');
        Observer.Verify();
    end;



}
