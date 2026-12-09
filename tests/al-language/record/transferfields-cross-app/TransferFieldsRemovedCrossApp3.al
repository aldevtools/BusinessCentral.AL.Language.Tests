// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables and table extensions of cross-app fixtures A, B, C and D (tests/al-language-xapp-*/TfrX*3*.al); tables 95840 and 95850 of TransferFieldsRemovedCrossApp.al
// Probe: al-runner issue 6924, third round: the layouts where the app of a field is not the app of its table, and the states of the records (temporary, read from the database, a primary key field).
// Area: Record.TransferFields with a source field declared ObsoleteState = Removed and a live target field of the same number holding a seeded value. Every cell runs the four calls (default, (Src, false), (Src, true, true), (Src, false, true)) on fresh records. Observed on a local BC 27.5, 28.5 and 29.0 (not the oracle): every cell is identical, nothing raises, and the target field keeps its value; the CI run of this pull request is the evidence.
// local object: the owner app of each table and field, and the state of the records, are under test.
// BC versions: 27.5, 28.5, 29.0 by CI

table 76525 "REC TFR3 TB_Bool Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76526; X76526; Boolean) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76563 "REC TFR3 TM_Int Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76564; X76564; Integer) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76564 "REC TFR3 TM_Int Src Ext" extends "REC TFR3 TM_Int Src"
{
    fields
    {
        field(76564; X76564; Integer) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76566 "REC TFR3 TB_Int Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76567; X76567; Integer) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76573 "REC TFR3 TM_Code Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76574; X76574; Code[10]) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76574 "REC TFR3 TM_Code Src Ext" extends "REC TFR3 TM_Code Src"
{
    fields
    {
        field(76574; X76574; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76576 "REC TFR3 TB_Code Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76577; X76577; Code[10]) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76611 "REC TFR3 TM_Text Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76612; X76612; Text[30]) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76612 "REC TFR3 TM_Text Src Ext" extends "REC TFR3 TM_Text Src"
{
    fields
    {
        field(76612; X76612; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76614 "REC TFR3 TB_Text Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76615; X76615; Text[30]) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76637 "REC TFR3 TM_Dec Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76638; X76638; Decimal) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76638 "REC TFR3 TM_Dec Src Ext" extends "REC TFR3 TM_Dec Src"
{
    fields
    {
        field(76638; X76638; Decimal) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76652 "REC TFR3 TB_Dec Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76653; X76653; Decimal) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76659 "REC TFR3 TM_Opt Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76691; X76691; Option) { OptionMembers = None,Alpha,Beta; }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76691 "REC TFR3 TM_Opt Src Ext" extends "REC TFR3 TM_Opt Src"
{
    fields
    {
        field(76691; X76691; Option) { OptionMembers = None,Alpha,Beta; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76693 "REC TFR3 TB_Opt Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76694; X76694; Option) { OptionMembers = None,Alpha,Beta; }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76707 "REC TFR3 TM_Enum Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76708; X76708; Enum "REC TFR2 XA Kind") { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76708 "REC TFR3 TM_Enum Src Ext" extends "REC TFR3 TM_Enum Src"
{
    fields
    {
        field(76708; X76708; Enum "REC TFR2 XA Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76724 "REC TFR3 TB_Enum Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76725; X76725; Enum "REC TFR2 XA Kind") { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76739 "REC TFR3 TM_Date Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76742; X76742; Date) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76742 "REC TFR3 TM_Date Src Ext" extends "REC TFR3 TM_Date Src"
{
    fields
    {
        field(76742; X76742; Date) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 77766 "REC TFR3 TB_Date Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76745; X76745; Date) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 77767 "REC TFR3 TM_DateTime Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76752; X76752; DateTime) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 77768 "REC TFR3 TM_DateTime Src Ext" extends "REC TFR3 TM_DateTime Src"
{
    fields
    {
        field(76752; X76752; DateTime) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76754 "REC TFR3 TB_DateTime Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76755; X76755; DateTime) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76939 "REC TFR3 Main Tgt PkBool"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Boolean) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; F2) { Clustered = true; }
    }
}

codeunit 76940 "REC TFR3 Removed XApp Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Dump(RecVariant: Variant; Nos: Text): Text
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        NoText: Text;
        No: Integer;
        Result: Text;
    begin
        RecRef.GetTable(RecVariant);
        foreach NoText in Nos.Split(',') do begin
            Evaluate(No, NoText);
            FldRef := RecRef.Field(No);
            Result += Format(No) + '=' + Format(FldRef.Value(), 0, 9) + ';';
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryH1BoolCode5(var Tgt: Record "REC TFR3 H1BoolCode5 Tgt"; var Src: Record "REC TFR3 H1BoolCode5 Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunH1BoolCode5(Mode: Integer): Text
    var
        Src: Record "REC TFR3 H1BoolCode5 Src";
        Tgt: Record "REC TFR3 H1BoolCode5 Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76417 := 'KEEP';
        ClearLastError();
        if TryH1BoolCode5(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76417,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76417,9'));
    end;

    [TryFunction]
    local procedure TrySdtBool(var Tgt: Record "REC TFR3 SdtBool Tgt"; var Src: Record "REC TFR3 SdtBool Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunSdtBool(Mode: Integer): Text
    var
        Src: Record "REC TFR3 SdtBool Src";
        Tgt: Record "REC TFR3 SdtBool Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76434 := true;
        ClearLastError();
        if TrySdtBool(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76434,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76434,9'));
    end;

    [TryFunction]
    local procedure TryTT_Bool(var Tgt: Record "REC TFR3 TT_Bool Tgt"; var Src: Record "REC TFR3 TT_Bool Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Bool(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Bool Src";
        Tgt: Record "REC TFR3 TT_Bool Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76522 := true;
        ClearLastError();
        if TryTT_Bool(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76522,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76522,9'));
    end;

    [TryFunction]
    local procedure TryTB_Bool(var Tgt: Record "REC TFR3 TB_Bool Tgt"; var Src: Record "REC TFR3 TB_Bool Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Bool(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Bool Src";
        Tgt: Record "REC TFR3 TB_Bool Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76526 := true;
        ClearLastError();
        if TryTB_Bool(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76526,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76526,9'));
    end;

    [TryFunction]
    local procedure TryTT_Int(var Tgt: Record "REC TFR3 TT_Int Tgt"; var Src: Record "REC TFR3 TT_Int Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Int(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Int Src";
        Tgt: Record "REC TFR3 TT_Int Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76529 := 5;
        ClearLastError();
        if TryTT_Int(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76529,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76529,9'));
    end;

    [TryFunction]
    local procedure TryTM_Int(var Tgt: Record "REC TFR3 TM_Int Tgt"; var Src: Record "REC TFR3 TM_Int Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_Int(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_Int Src";
        Tgt: Record "REC TFR3 TM_Int Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76564 := 5;
        ClearLastError();
        if TryTM_Int(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76564,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76564,9'));
    end;

    [TryFunction]
    local procedure TryTB_Int(var Tgt: Record "REC TFR3 TB_Int Tgt"; var Src: Record "REC TFR3 TB_Int Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Int(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Int Src";
        Tgt: Record "REC TFR3 TB_Int Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76567 := 5;
        ClearLastError();
        if TryTB_Int(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76567,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76567,9'));
    end;

    [TryFunction]
    local procedure TryTT_Code(var Tgt: Record "REC TFR3 TT_Code Tgt"; var Src: Record "REC TFR3 TT_Code Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Code(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Code Src";
        Tgt: Record "REC TFR3 TT_Code Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76570 := 'KEEP';
        ClearLastError();
        if TryTT_Code(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76570,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76570,9'));
    end;

    [TryFunction]
    local procedure TryTM_Code(var Tgt: Record "REC TFR3 TM_Code Tgt"; var Src: Record "REC TFR3 TM_Code Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_Code(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_Code Src";
        Tgt: Record "REC TFR3 TM_Code Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76574 := 'KEEP';
        ClearLastError();
        if TryTM_Code(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76574,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76574,9'));
    end;

    [TryFunction]
    local procedure TryTB_Code(var Tgt: Record "REC TFR3 TB_Code Tgt"; var Src: Record "REC TFR3 TB_Code Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Code(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Code Src";
        Tgt: Record "REC TFR3 TB_Code Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76577 := 'KEEP';
        ClearLastError();
        if TryTB_Code(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76577,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76577,9'));
    end;

    [TryFunction]
    local procedure TryTT_Text(var Tgt: Record "REC TFR3 TT_Text Tgt"; var Src: Record "REC TFR3 TT_Text Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Text(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Text Src";
        Tgt: Record "REC TFR3 TT_Text Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76588 := 'keep text';
        ClearLastError();
        if TryTT_Text(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76588,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76588,9'));
    end;

    [TryFunction]
    local procedure TryTM_Text(var Tgt: Record "REC TFR3 TM_Text Tgt"; var Src: Record "REC TFR3 TM_Text Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_Text(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_Text Src";
        Tgt: Record "REC TFR3 TM_Text Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76612 := 'keep text';
        ClearLastError();
        if TryTM_Text(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76612,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76612,9'));
    end;

    [TryFunction]
    local procedure TryTB_Text(var Tgt: Record "REC TFR3 TB_Text Tgt"; var Src: Record "REC TFR3 TB_Text Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Text(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Text Src";
        Tgt: Record "REC TFR3 TB_Text Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76615 := 'keep text';
        ClearLastError();
        if TryTB_Text(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76615,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76615,9'));
    end;

    [TryFunction]
    local procedure TryTT_Dec(var Tgt: Record "REC TFR3 TT_Dec Tgt"; var Src: Record "REC TFR3 TT_Dec Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Dec(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Dec Src";
        Tgt: Record "REC TFR3 TT_Dec Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76628 := 5.5;
        ClearLastError();
        if TryTT_Dec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76628,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76628,9'));
    end;

    [TryFunction]
    local procedure TryTM_Dec(var Tgt: Record "REC TFR3 TM_Dec Tgt"; var Src: Record "REC TFR3 TM_Dec Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_Dec(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_Dec Src";
        Tgt: Record "REC TFR3 TM_Dec Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76638 := 5.5;
        ClearLastError();
        if TryTM_Dec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76638,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76638,9'));
    end;

    [TryFunction]
    local procedure TryTB_Dec(var Tgt: Record "REC TFR3 TB_Dec Tgt"; var Src: Record "REC TFR3 TB_Dec Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Dec(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Dec Src";
        Tgt: Record "REC TFR3 TB_Dec Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76653 := 5.5;
        ClearLastError();
        if TryTB_Dec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76653,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76653,9'));
    end;

    [TryFunction]
    local procedure TryTT_Opt(var Tgt: Record "REC TFR3 TT_Opt Tgt"; var Src: Record "REC TFR3 TT_Opt Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Opt(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Opt Src";
        Tgt: Record "REC TFR3 TT_Opt Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76656 := Tgt.X76656::Beta;
        ClearLastError();
        if TryTT_Opt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76656,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76656,9'));
    end;

    [TryFunction]
    local procedure TryTM_Opt(var Tgt: Record "REC TFR3 TM_Opt Tgt"; var Src: Record "REC TFR3 TM_Opt Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_Opt(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_Opt Src";
        Tgt: Record "REC TFR3 TM_Opt Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76691 := Tgt.X76691::Beta;
        ClearLastError();
        if TryTM_Opt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76691,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76691,9'));
    end;

    [TryFunction]
    local procedure TryTB_Opt(var Tgt: Record "REC TFR3 TB_Opt Tgt"; var Src: Record "REC TFR3 TB_Opt Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Opt(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Opt Src";
        Tgt: Record "REC TFR3 TB_Opt Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76694 := Tgt.X76694::Beta;
        ClearLastError();
        if TryTB_Opt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76694,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76694,9'));
    end;

    [TryFunction]
    local procedure TryTT_Enum(var Tgt: Record "REC TFR3 TT_Enum Tgt"; var Src: Record "REC TFR3 TT_Enum Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Enum(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Enum Src";
        Tgt: Record "REC TFR3 TT_Enum Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76697 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTT_Enum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76697,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76697,9'));
    end;

    [TryFunction]
    local procedure TryTM_Enum(var Tgt: Record "REC TFR3 TM_Enum Tgt"; var Src: Record "REC TFR3 TM_Enum Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_Enum(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_Enum Src";
        Tgt: Record "REC TFR3 TM_Enum Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76708 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTM_Enum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76708,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76708,9'));
    end;

    [TryFunction]
    local procedure TryTB_Enum(var Tgt: Record "REC TFR3 TB_Enum Tgt"; var Src: Record "REC TFR3 TB_Enum Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Enum(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Enum Src";
        Tgt: Record "REC TFR3 TB_Enum Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76725 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTB_Enum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76725,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76725,9'));
    end;

    [TryFunction]
    local procedure TryTT_Date(var Tgt: Record "REC TFR3 TT_Date Tgt"; var Src: Record "REC TFR3 TT_Date Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_Date(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_Date Src";
        Tgt: Record "REC TFR3 TT_Date Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76728 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTT_Date(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76728,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76728,9'));
    end;

    [TryFunction]
    local procedure TryTM_Date(var Tgt: Record "REC TFR3 TM_Date Tgt"; var Src: Record "REC TFR3 TM_Date Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_Date(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_Date Src";
        Tgt: Record "REC TFR3 TM_Date Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76742 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTM_Date(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76742,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76742,9'));
    end;

    [TryFunction]
    local procedure TryTB_Date(var Tgt: Record "REC TFR3 TB_Date Tgt"; var Src: Record "REC TFR3 TB_Date Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_Date(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_Date Src";
        Tgt: Record "REC TFR3 TB_Date Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76745 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTB_Date(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76745,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76745,9'));
    end;

    [TryFunction]
    local procedure TryTT_DateTime(var Tgt: Record "REC TFR3 TT_DateTime Tgt"; var Src: Record "REC TFR3 TT_DateTime Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTT_DateTime(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TT_DateTime Src";
        Tgt: Record "REC TFR3 TT_DateTime Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76748 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTT_DateTime(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76748,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76748,9'));
    end;

    [TryFunction]
    local procedure TryTM_DateTime(var Tgt: Record "REC TFR3 TM_DateTime Tgt"; var Src: Record "REC TFR3 TM_DateTime Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTM_DateTime(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TM_DateTime Src";
        Tgt: Record "REC TFR3 TM_DateTime Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76752 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTM_DateTime(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76752,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76752,9'));
    end;

    [TryFunction]
    local procedure TryTB_DateTime(var Tgt: Record "REC TFR3 TB_DateTime Tgt"; var Src: Record "REC TFR3 TB_DateTime Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTB_DateTime(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TB_DateTime Src";
        Tgt: Record "REC TFR3 TB_DateTime Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76755 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTB_DateTime(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76755,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76755,9'));
    end;

    [TryFunction]
    local procedure TryState(var Tgt: Record "REC TFR Main Tgt Bool"; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunTempSrc(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed" temporary;
        Tgt: Record "REC TFR Main Tgt Bool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Src.Insert();
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryState(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    procedure RunSrcGet(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        SrcRead: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Bool";
    begin
        Src.DeleteAll();
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Src.Insert();
        SrcRead.Get('S1');
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryState(Tgt, SrcRead, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    procedure RunTgtGet(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Bool";
        TgtRead: Record "REC TFR Main Tgt Bool";
    begin
        Tgt.DeleteAll();
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        Tgt.Insert();
        TgtRead.Get('T1');
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        ClearLastError();
        if TryState(TgtRead, Src, Mode) then
            exit('ok: ' + Dump(TgtRead, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(TgtRead, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryPk(var Tgt: Record "REC TFR3 Main Tgt PkBool"; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    procedure RunPkRemoved(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR3 Main Tgt PkBool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryPk(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    procedure RunSrcInserted(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Bool";
    begin
        Src.DeleteAll();
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Src.Insert();
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryState(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    procedure RunTgtInserted(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Bool";
    begin
        Tgt.DeleteAll();
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        Tgt.Insert();
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        ClearLastError();
        if TryState(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [Test]
    procedure H1BoolCode5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunH1BoolCode5(1));
        Observer.Observe('mode 2', RunH1BoolCode5(2));
        Observer.Observe('mode 3', RunH1BoolCode5(3));
        Observer.Observe('mode 4', RunH1BoolCode5(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76417=KEEP;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76417=KEEP;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76417=KEEP;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76417=KEEP;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure SdtBool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunSdtBool(1));
        Observer.Observe('mode 2', RunSdtBool(2));
        Observer.Observe('mode 3', RunSdtBool(3));
        Observer.Observe('mode 4', RunSdtBool(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76434=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76434=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76434=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76434=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Bool(1));
        Observer.Observe('mode 2', RunTT_Bool(2));
        Observer.Observe('mode 3', RunTT_Bool(3));
        Observer.Observe('mode 4', RunTT_Bool(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76522=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76522=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76522=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76522=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Bool(1));
        Observer.Observe('mode 2', RunTB_Bool(2));
        Observer.Observe('mode 3', RunTB_Bool(3));
        Observer.Observe('mode 4', RunTB_Bool(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76526=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76526=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76526=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76526=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Int()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Int(1));
        Observer.Observe('mode 2', RunTT_Int(2));
        Observer.Observe('mode 3', RunTT_Int(3));
        Observer.Observe('mode 4', RunTT_Int(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76529=5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76529=5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76529=5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76529=5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_Int()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_Int(1));
        Observer.Observe('mode 2', RunTM_Int(2));
        Observer.Observe('mode 3', RunTM_Int(3));
        Observer.Observe('mode 4', RunTM_Int(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76564=5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76564=5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76564=5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76564=5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Int()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Int(1));
        Observer.Observe('mode 2', RunTB_Int(2));
        Observer.Observe('mode 3', RunTB_Int(3));
        Observer.Observe('mode 4', RunTB_Int(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76567=5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76567=5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76567=5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76567=5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Code()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Code(1));
        Observer.Observe('mode 2', RunTT_Code(2));
        Observer.Observe('mode 3', RunTT_Code(3));
        Observer.Observe('mode 4', RunTT_Code(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76570=KEEP;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76570=KEEP;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76570=KEEP;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76570=KEEP;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_Code()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_Code(1));
        Observer.Observe('mode 2', RunTM_Code(2));
        Observer.Observe('mode 3', RunTM_Code(3));
        Observer.Observe('mode 4', RunTM_Code(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76574=KEEP;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76574=KEEP;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76574=KEEP;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76574=KEEP;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Code()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Code(1));
        Observer.Observe('mode 2', RunTB_Code(2));
        Observer.Observe('mode 3', RunTB_Code(3));
        Observer.Observe('mode 4', RunTB_Code(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76577=KEEP;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76577=KEEP;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76577=KEEP;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76577=KEEP;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Text(1));
        Observer.Observe('mode 2', RunTT_Text(2));
        Observer.Observe('mode 3', RunTT_Text(3));
        Observer.Observe('mode 4', RunTT_Text(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76588=keep text;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76588=keep text;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76588=keep text;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76588=keep text;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_Text(1));
        Observer.Observe('mode 2', RunTM_Text(2));
        Observer.Observe('mode 3', RunTM_Text(3));
        Observer.Observe('mode 4', RunTM_Text(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76612=keep text;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76612=keep text;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76612=keep text;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76612=keep text;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Text(1));
        Observer.Observe('mode 2', RunTB_Text(2));
        Observer.Observe('mode 3', RunTB_Text(3));
        Observer.Observe('mode 4', RunTB_Text(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76615=keep text;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76615=keep text;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76615=keep text;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76615=keep text;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Dec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Dec(1));
        Observer.Observe('mode 2', RunTT_Dec(2));
        Observer.Observe('mode 3', RunTT_Dec(3));
        Observer.Observe('mode 4', RunTT_Dec(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76628=5.5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76628=5.5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76628=5.5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76628=5.5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_Dec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_Dec(1));
        Observer.Observe('mode 2', RunTM_Dec(2));
        Observer.Observe('mode 3', RunTM_Dec(3));
        Observer.Observe('mode 4', RunTM_Dec(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76638=5.5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76638=5.5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76638=5.5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76638=5.5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Dec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Dec(1));
        Observer.Observe('mode 2', RunTB_Dec(2));
        Observer.Observe('mode 3', RunTB_Dec(3));
        Observer.Observe('mode 4', RunTB_Dec(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76653=5.5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76653=5.5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76653=5.5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76653=5.5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Opt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Opt(1));
        Observer.Observe('mode 2', RunTT_Opt(2));
        Observer.Observe('mode 3', RunTT_Opt(3));
        Observer.Observe('mode 4', RunTT_Opt(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76656=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76656=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76656=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76656=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_Opt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_Opt(1));
        Observer.Observe('mode 2', RunTM_Opt(2));
        Observer.Observe('mode 3', RunTM_Opt(3));
        Observer.Observe('mode 4', RunTM_Opt(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76691=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76691=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76691=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76691=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Opt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Opt(1));
        Observer.Observe('mode 2', RunTB_Opt(2));
        Observer.Observe('mode 3', RunTB_Opt(3));
        Observer.Observe('mode 4', RunTB_Opt(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76694=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76694=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76694=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76694=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Enum(1));
        Observer.Observe('mode 2', RunTT_Enum(2));
        Observer.Observe('mode 3', RunTT_Enum(3));
        Observer.Observe('mode 4', RunTT_Enum(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76697=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76697=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76697=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76697=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_Enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_Enum(1));
        Observer.Observe('mode 2', RunTM_Enum(2));
        Observer.Observe('mode 3', RunTM_Enum(3));
        Observer.Observe('mode 4', RunTM_Enum(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76708=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76708=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76708=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76708=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Enum(1));
        Observer.Observe('mode 2', RunTB_Enum(2));
        Observer.Observe('mode 3', RunTB_Enum(3));
        Observer.Observe('mode 4', RunTB_Enum(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76725=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76725=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76725=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76725=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_Date()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_Date(1));
        Observer.Observe('mode 2', RunTT_Date(2));
        Observer.Observe('mode 3', RunTT_Date(3));
        Observer.Observe('mode 4', RunTT_Date(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76728=2025-06-05;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76728=2025-06-05;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76728=2025-06-05;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76728=2025-06-05;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_Date()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_Date(1));
        Observer.Observe('mode 2', RunTM_Date(2));
        Observer.Observe('mode 3', RunTM_Date(3));
        Observer.Observe('mode 4', RunTM_Date(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76742=2025-06-05;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76742=2025-06-05;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76742=2025-06-05;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76742=2025-06-05;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_Date()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_Date(1));
        Observer.Observe('mode 2', RunTB_Date(2));
        Observer.Observe('mode 3', RunTB_Date(3));
        Observer.Observe('mode 4', RunTB_Date(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76745=2025-06-05;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76745=2025-06-05;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76745=2025-06-05;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76745=2025-06-05;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TT_DateTime()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTT_DateTime(1));
        Observer.Observe('mode 2', RunTT_DateTime(2));
        Observer.Observe('mode 3', RunTT_DateTime(3));
        Observer.Observe('mode 4', RunTT_DateTime(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76748=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76748=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76748=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76748=2025-06-05T12:00:00Z;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_DateTime()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTM_DateTime(1));
        Observer.Observe('mode 2', RunTM_DateTime(2));
        Observer.Observe('mode 3', RunTM_DateTime(3));
        Observer.Observe('mode 4', RunTM_DateTime(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76752=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76752=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76752=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76752=2025-06-05T12:00:00Z;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TB_DateTime()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTB_DateTime(1));
        Observer.Observe('mode 2', RunTB_DateTime(2));
        Observer.Observe('mode 3', RunTB_DateTime(3));
        Observer.Observe('mode 4', RunTB_DateTime(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76755=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76755=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76755=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76755=2025-06-05T12:00:00Z;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure UnDtoB()
    var
        Observer: Codeunit "Probe Observer";
        Calls: Codeunit "REC TFR3 XC Calls";
    begin
        Observer.Observe('mode 1', Calls.RunUnDtoB(1));
        Observer.Observe('mode 2', Calls.RunUnDtoB(2));
        Observer.Observe('mode 3', Calls.RunUnDtoB(3));
        Observer.Observe('mode 4', Calls.RunUnDtoB(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76438=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76438=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76438=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76438=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure UnBtoD()
    var
        Observer: Codeunit "Probe Observer";
        Calls: Codeunit "REC TFR3 XC Calls";
    begin
        Observer.Observe('mode 1', Calls.RunUnBtoD(1));
        Observer.Observe('mode 2', Calls.RunUnBtoD(2));
        Observer.Observe('mode 3', Calls.RunUnBtoD(3));
        Observer.Observe('mode 4', Calls.RunUnBtoD(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76517=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76517=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76517=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76517=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure State_TempSource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTempSrc(1));
        Observer.Observe('mode 2', RunTempSrc(2));
        Observer.Observe('mode 3', RunTempSrc(3));
        Observer.Observe('mode 4', RunTempSrc(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure State_SourceReadByGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunSrcGet(1));
        Observer.Observe('mode 2', RunSrcGet(2));
        Observer.Observe('mode 3', RunSrcGet(3));
        Observer.Observe('mode 4', RunSrcGet(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure State_TargetReadByGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTgtGet(1));
        Observer.Observe('mode 2', RunTgtGet(2));
        Observer.Observe('mode 3', RunTgtGet(3));
        Observer.Observe('mode 4', RunTgtGet(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure State_RemovedNumberIsTargetPrimaryKeyField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunPkRemoved(1));
        Observer.Observe('mode 2', RunPkRemoved(2));
        Observer.Observe('mode 3', RunPkRemoved(3));
        Observer.Observe('mode 4', RunPkRemoved(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=S1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure State_SourceInserted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunSrcInserted(1));
        Observer.Observe('mode 2', RunSrcInserted(2));
        Observer.Observe('mode 3', RunSrcInserted(3));
        Observer.Observe('mode 4', RunSrcInserted(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure State_TargetInserted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTgtInserted(1));
        Observer.Observe('mode 2', RunTgtInserted(2));
        Observer.Observe('mode 3', RunTgtInserted(3));
        Observer.Observe('mode 4', RunTgtInserted(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;
}
