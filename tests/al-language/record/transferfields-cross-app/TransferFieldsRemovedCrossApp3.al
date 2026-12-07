// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables and table extensions of cross-app fixtures A, B, C and D (tests/al-language-xapp-*/TfrX*3*.al); tables 95840 and 95850 of TransferFieldsRemovedCrossApp.al
// Probe: al-runner issue 6924, third round: the layouts where the app of a field is not the app of its table, and the states of the records (temporary, read from the database, a primary key field).
// Area: Record.TransferFields with a source field declared ObsoleteState = Removed and a live target field of the same number holding a seeded value. Every cell runs the four calls (default, (Src, false), (Src, true, true), (Src, false, true)) on fresh records.
// local object: the owner app of each table and field, and the state of the records, are under test.
// BC versions: 27.5, 28.5, 29.0 by CI

table 76529 "REC TFR3 TM_Int Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76561; X76561; Integer) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76561 "REC TFR3 TM_Int Src Ext" extends "REC TFR3 TM_Int Src"
{
    fields
    {
        field(76561; X76561; Integer) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76567 "REC TFR3 TM_Code Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76568; X76568; Code[10]) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76568 "REC TFR3 TM_Code Src Ext" extends "REC TFR3 TM_Code Src"
{
    fields
    {
        field(76568; X76568; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76574 "REC TFR3 TM_Text Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76575; X76575; Text[30]) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76575 "REC TFR3 TM_Text Src Ext" extends "REC TFR3 TM_Text Src"
{
    fields
    {
        field(76575; X76575; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76589 "REC TFR3 TM_Dec Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76610; X76610; Decimal) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76610 "REC TFR3 TM_Dec Src Ext" extends "REC TFR3 TM_Dec Src"
{
    fields
    {
        field(76610; X76610; Decimal) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76616 "REC TFR3 TM_Opt Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76627; X76627; Option) { OptionMembers = None,Alpha,Beta; }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76627 "REC TFR3 TM_Opt Src Ext" extends "REC TFR3 TM_Opt Src"
{
    fields
    {
        field(76627; X76627; Option) { OptionMembers = None,Alpha,Beta; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76639 "REC TFR3 TM_Enum Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76652; X76652; Enum "REC TFR2 XA Kind") { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76652 "REC TFR3 TM_Enum Src Ext" extends "REC TFR3 TM_Enum Src"
{
    fields
    {
        field(76652; X76652; Enum "REC TFR2 XA Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76658 "REC TFR3 TM_Date Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76659; X76659; Date) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76659 "REC TFR3 TM_Date Src Ext" extends "REC TFR3 TM_Date Src"
{
    fields
    {
        field(76659; X76659; Date) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76696 "REC TFR3 TM_DateTime Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76697; X76697; DateTime) { }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76697 "REC TFR3 TM_DateTime Src Ext" extends "REC TFR3 TM_DateTime Src"
{
    fields
    {
        field(76697; X76697; DateTime) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76749 "REC TFR3 Main Tgt PkBool"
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

codeunit 76750 "REC TFR3 Removed XApp Tests"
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
        Tgt.X76526 := 5;
        ClearLastError();
        if TryTT_Int(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76526,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76526,9'));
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
        Tgt.X76561 := 5;
        ClearLastError();
        if TryTM_Int(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76561,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76561,9'));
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
        Tgt.X76564 := 'KEEP';
        ClearLastError();
        if TryTT_Code(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76564,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76564,9'));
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
        Tgt.X76568 := 'KEEP';
        ClearLastError();
        if TryTM_Code(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76568,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76568,9'));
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
        Tgt.X76571 := 'keep text';
        ClearLastError();
        if TryTT_Text(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76571,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76571,9'));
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
        Tgt.X76575 := 'keep text';
        ClearLastError();
        if TryTM_Text(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76575,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76575,9'));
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
        Tgt.X76578 := 5.5;
        ClearLastError();
        if TryTT_Dec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76578,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76578,9'));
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
        Tgt.X76610 := 5.5;
        ClearLastError();
        if TryTM_Dec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76610,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76610,9'));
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
        Tgt.X76613 := Tgt.X76613::Beta;
        ClearLastError();
        if TryTT_Opt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76613,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76613,9'));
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
        Tgt.X76627 := Tgt.X76627::Beta;
        ClearLastError();
        if TryTM_Opt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76627,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76627,9'));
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
        Tgt.X76636 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTT_Enum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76636,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76636,9'));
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
        Tgt.X76652 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTM_Enum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76652,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76652,9'));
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
        Tgt.X76655 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTT_Date(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76655,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76655,9'));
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
        Tgt.X76659 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTM_Date(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76659,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76659,9'));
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
        Tgt.X76693 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTT_DateTime(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76693,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76693,9'));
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
        Tgt.X76697 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTM_DateTime(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76697,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76697,9'));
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

    [Test]
    procedure H1BoolCode5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunH1BoolCode5(1));
        Observer.Observe('mode 2', RunH1BoolCode5(2));
        Observer.Observe('mode 3', RunH1BoolCode5(3));
        Observer.Observe('mode 4', RunH1BoolCode5(4));
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;
}
