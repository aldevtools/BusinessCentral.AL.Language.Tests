// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables and table extensions of cross-app fixtures A, B, C and D (tests/al-language-xapp-*/TfrX*3*.al); tables 95840 and 95850 of TransferFieldsRemovedCrossApp.al
// Probe: al-runner issue 6924, third round: the layouts where the app of a field is not the app of its table, and the states of the records (temporary, read from the database, a primary key field).
// Area: Record.TransferFields with a source field declared ObsoleteState = Removed and a live target field of the same number holding a seeded value. Every cell runs the four calls (default, (Src, false), (Src, true, true), (Src, false, true)) on fresh records.
// local object: the owner app of each table and field, and the state of the records, are under test.
// BC versions: 27.5, 28.5, 29.0 by CI

table 76529 "REC TFR3 TdsMainExt_Int Tgt"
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

tableextension 76561 "REC TFR3 TdsMainExt_Int Src Ext" extends "REC TFR3 TdsMainExt_Int Src"
{
    fields
    {
        field(76561; X76561; Integer) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76567 "REC TFR3 TdsMainExt_Code Tgt"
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

tableextension 76568 "REC TFR3 TdsMainExt_Code Src Ext" extends "REC TFR3 TdsMainExt_Code Src"
{
    fields
    {
        field(76568; X76568; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76574 "REC TFR3 TdsMainExt_Text Tgt"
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

tableextension 76575 "REC TFR3 TdsMainExt_Text Src Ext" extends "REC TFR3 TdsMainExt_Text Src"
{
    fields
    {
        field(76575; X76575; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76589 "REC TFR3 TdsMainExt_Dec Tgt"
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

tableextension 76610 "REC TFR3 TdsMainExt_Dec Src Ext" extends "REC TFR3 TdsMainExt_Dec Src"
{
    fields
    {
        field(76610; X76610; Decimal) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76616 "REC TFR3 TdsMainExt_Opt Tgt"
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

tableextension 76627 "REC TFR3 TdsMainExt_Opt Src Ext" extends "REC TFR3 TdsMainExt_Opt Src"
{
    fields
    {
        field(76627; X76627; Option) { OptionMembers = None,Alpha,Beta; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76639 "REC TFR3 TdsMainExt_Enum Tgt"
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

tableextension 76652 "REC TFR3 TdsMainExt_Enum Src Ext" extends "REC TFR3 TdsMainExt_Enum Src"
{
    fields
    {
        field(76652; X76652; Enum "REC TFR2 XA Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76658 "REC TFR3 TdsMainExt_Date Tgt"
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

tableextension 76659 "REC TFR3 TdsMainExt_Date Src Ext" extends "REC TFR3 TdsMainExt_Date Src"
{
    fields
    {
        field(76659; X76659; Date) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76696 "REC TFR3 TdsMainExt_DateTime Tgt"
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

tableextension 76697 "REC TFR3 TdsMainExt_DateTime Src Ext" extends "REC TFR3 TdsMainExt_DateTime Src"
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
    local procedure TryH1_BoolCode5(var Tgt: Record "REC TFR3 H1_BoolCode5 Tgt"; var Src: Record "REC TFR3 H1_BoolCode5 Src"; Mode: Integer)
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

    procedure RunH1_BoolCode5(Mode: Integer): Text
    var
        Src: Record "REC TFR3 H1_BoolCode5 Src";
        Tgt: Record "REC TFR3 H1_BoolCode5 Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76417 := 'KEEP';
        ClearLastError();
        if TryH1_BoolCode5(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76417,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76417,9'));
    end;

    [TryFunction]
    local procedure TrySdt_Bool(var Tgt: Record "REC TFR3 Sdt_Bool Tgt"; var Src: Record "REC TFR3 Sdt_Bool Src"; Mode: Integer)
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

    procedure RunSdt_Bool(Mode: Integer): Text
    var
        Src: Record "REC TFR3 Sdt_Bool Src";
        Tgt: Record "REC TFR3 Sdt_Bool Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76434 := true;
        ClearLastError();
        if TrySdt_Bool(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76434,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76434,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Bool(var Tgt: Record "REC TFR3 TdsThird_Bool Tgt"; var Src: Record "REC TFR3 TdsThird_Bool Src"; Mode: Integer)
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

    procedure RunTdsThird_Bool(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Bool Src";
        Tgt: Record "REC TFR3 TdsThird_Bool Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76522 := true;
        ClearLastError();
        if TryTdsThird_Bool(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76522,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76522,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Int(var Tgt: Record "REC TFR3 TdsThird_Int Tgt"; var Src: Record "REC TFR3 TdsThird_Int Src"; Mode: Integer)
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

    procedure RunTdsThird_Int(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Int Src";
        Tgt: Record "REC TFR3 TdsThird_Int Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76526 := 5;
        ClearLastError();
        if TryTdsThird_Int(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76526,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76526,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_Int(var Tgt: Record "REC TFR3 TdsMainExt_Int Tgt"; var Src: Record "REC TFR3 TdsMainExt_Int Src"; Mode: Integer)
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

    procedure RunTdsMainExt_Int(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_Int Src";
        Tgt: Record "REC TFR3 TdsMainExt_Int Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76561 := 5;
        ClearLastError();
        if TryTdsMainExt_Int(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76561,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76561,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Code(var Tgt: Record "REC TFR3 TdsThird_Code Tgt"; var Src: Record "REC TFR3 TdsThird_Code Src"; Mode: Integer)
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

    procedure RunTdsThird_Code(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Code Src";
        Tgt: Record "REC TFR3 TdsThird_Code Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76564 := 'KEEP';
        ClearLastError();
        if TryTdsThird_Code(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76564,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76564,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_Code(var Tgt: Record "REC TFR3 TdsMainExt_Code Tgt"; var Src: Record "REC TFR3 TdsMainExt_Code Src"; Mode: Integer)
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

    procedure RunTdsMainExt_Code(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_Code Src";
        Tgt: Record "REC TFR3 TdsMainExt_Code Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76568 := 'KEEP';
        ClearLastError();
        if TryTdsMainExt_Code(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76568,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76568,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Text(var Tgt: Record "REC TFR3 TdsThird_Text Tgt"; var Src: Record "REC TFR3 TdsThird_Text Src"; Mode: Integer)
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

    procedure RunTdsThird_Text(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Text Src";
        Tgt: Record "REC TFR3 TdsThird_Text Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76571 := 'keep text';
        ClearLastError();
        if TryTdsThird_Text(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76571,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76571,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_Text(var Tgt: Record "REC TFR3 TdsMainExt_Text Tgt"; var Src: Record "REC TFR3 TdsMainExt_Text Src"; Mode: Integer)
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

    procedure RunTdsMainExt_Text(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_Text Src";
        Tgt: Record "REC TFR3 TdsMainExt_Text Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76575 := 'keep text';
        ClearLastError();
        if TryTdsMainExt_Text(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76575,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76575,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Dec(var Tgt: Record "REC TFR3 TdsThird_Dec Tgt"; var Src: Record "REC TFR3 TdsThird_Dec Src"; Mode: Integer)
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

    procedure RunTdsThird_Dec(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Dec Src";
        Tgt: Record "REC TFR3 TdsThird_Dec Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76578 := 5.5;
        ClearLastError();
        if TryTdsThird_Dec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76578,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76578,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_Dec(var Tgt: Record "REC TFR3 TdsMainExt_Dec Tgt"; var Src: Record "REC TFR3 TdsMainExt_Dec Src"; Mode: Integer)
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

    procedure RunTdsMainExt_Dec(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_Dec Src";
        Tgt: Record "REC TFR3 TdsMainExt_Dec Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76610 := 5.5;
        ClearLastError();
        if TryTdsMainExt_Dec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76610,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76610,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Opt(var Tgt: Record "REC TFR3 TdsThird_Opt Tgt"; var Src: Record "REC TFR3 TdsThird_Opt Src"; Mode: Integer)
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

    procedure RunTdsThird_Opt(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Opt Src";
        Tgt: Record "REC TFR3 TdsThird_Opt Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76613 := Tgt.X76613::Beta;
        ClearLastError();
        if TryTdsThird_Opt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76613,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76613,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_Opt(var Tgt: Record "REC TFR3 TdsMainExt_Opt Tgt"; var Src: Record "REC TFR3 TdsMainExt_Opt Src"; Mode: Integer)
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

    procedure RunTdsMainExt_Opt(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_Opt Src";
        Tgt: Record "REC TFR3 TdsMainExt_Opt Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76627 := Tgt.X76627::Beta;
        ClearLastError();
        if TryTdsMainExt_Opt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76627,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76627,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Enum(var Tgt: Record "REC TFR3 TdsThird_Enum Tgt"; var Src: Record "REC TFR3 TdsThird_Enum Src"; Mode: Integer)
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

    procedure RunTdsThird_Enum(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Enum Src";
        Tgt: Record "REC TFR3 TdsThird_Enum Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76636 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTdsThird_Enum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76636,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76636,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_Enum(var Tgt: Record "REC TFR3 TdsMainExt_Enum Tgt"; var Src: Record "REC TFR3 TdsMainExt_Enum Src"; Mode: Integer)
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

    procedure RunTdsMainExt_Enum(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_Enum Src";
        Tgt: Record "REC TFR3 TdsMainExt_Enum Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76652 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTdsMainExt_Enum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76652,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76652,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_Date(var Tgt: Record "REC TFR3 TdsThird_Date Tgt"; var Src: Record "REC TFR3 TdsThird_Date Src"; Mode: Integer)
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

    procedure RunTdsThird_Date(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_Date Src";
        Tgt: Record "REC TFR3 TdsThird_Date Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76655 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTdsThird_Date(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76655,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76655,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_Date(var Tgt: Record "REC TFR3 TdsMainExt_Date Tgt"; var Src: Record "REC TFR3 TdsMainExt_Date Src"; Mode: Integer)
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

    procedure RunTdsMainExt_Date(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_Date Src";
        Tgt: Record "REC TFR3 TdsMainExt_Date Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76659 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTdsMainExt_Date(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76659,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76659,9'));
    end;

    [TryFunction]
    local procedure TryTdsThird_DateTime(var Tgt: Record "REC TFR3 TdsThird_DateTime Tgt"; var Src: Record "REC TFR3 TdsThird_DateTime Src"; Mode: Integer)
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

    procedure RunTdsThird_DateTime(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsThird_DateTime Src";
        Tgt: Record "REC TFR3 TdsThird_DateTime Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76693 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTdsThird_DateTime(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76693,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76693,9'));
    end;

    [TryFunction]
    local procedure TryTdsMainExt_DateTime(var Tgt: Record "REC TFR3 TdsMainExt_DateTime Tgt"; var Src: Record "REC TFR3 TdsMainExt_DateTime Src"; Mode: Integer)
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

    procedure RunTdsMainExt_DateTime(Mode: Integer): Text
    var
        Src: Record "REC TFR3 TdsMainExt_DateTime Src";
        Tgt: Record "REC TFR3 TdsMainExt_DateTime Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76697 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTdsMainExt_DateTime(Tgt, Src, Mode) then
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
    procedure H1_BoolCode5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunH1_BoolCode5(1));
        Observer.Observe('mode 2', RunH1_BoolCode5(2));
        Observer.Observe('mode 3', RunH1_BoolCode5(3));
        Observer.Observe('mode 4', RunH1_BoolCode5(4));
        Observer.Finish();
    end;

    [Test]
    procedure Sdt_Bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunSdt_Bool(1));
        Observer.Observe('mode 2', RunSdt_Bool(2));
        Observer.Observe('mode 3', RunSdt_Bool(3));
        Observer.Observe('mode 4', RunSdt_Bool(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Bool(1));
        Observer.Observe('mode 2', RunTdsThird_Bool(2));
        Observer.Observe('mode 3', RunTdsThird_Bool(3));
        Observer.Observe('mode 4', RunTdsThird_Bool(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Int()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Int(1));
        Observer.Observe('mode 2', RunTdsThird_Int(2));
        Observer.Observe('mode 3', RunTdsThird_Int(3));
        Observer.Observe('mode 4', RunTdsThird_Int(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_Int()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_Int(1));
        Observer.Observe('mode 2', RunTdsMainExt_Int(2));
        Observer.Observe('mode 3', RunTdsMainExt_Int(3));
        Observer.Observe('mode 4', RunTdsMainExt_Int(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Code()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Code(1));
        Observer.Observe('mode 2', RunTdsThird_Code(2));
        Observer.Observe('mode 3', RunTdsThird_Code(3));
        Observer.Observe('mode 4', RunTdsThird_Code(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_Code()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_Code(1));
        Observer.Observe('mode 2', RunTdsMainExt_Code(2));
        Observer.Observe('mode 3', RunTdsMainExt_Code(3));
        Observer.Observe('mode 4', RunTdsMainExt_Code(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Text(1));
        Observer.Observe('mode 2', RunTdsThird_Text(2));
        Observer.Observe('mode 3', RunTdsThird_Text(3));
        Observer.Observe('mode 4', RunTdsThird_Text(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_Text(1));
        Observer.Observe('mode 2', RunTdsMainExt_Text(2));
        Observer.Observe('mode 3', RunTdsMainExt_Text(3));
        Observer.Observe('mode 4', RunTdsMainExt_Text(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Dec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Dec(1));
        Observer.Observe('mode 2', RunTdsThird_Dec(2));
        Observer.Observe('mode 3', RunTdsThird_Dec(3));
        Observer.Observe('mode 4', RunTdsThird_Dec(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_Dec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_Dec(1));
        Observer.Observe('mode 2', RunTdsMainExt_Dec(2));
        Observer.Observe('mode 3', RunTdsMainExt_Dec(3));
        Observer.Observe('mode 4', RunTdsMainExt_Dec(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Opt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Opt(1));
        Observer.Observe('mode 2', RunTdsThird_Opt(2));
        Observer.Observe('mode 3', RunTdsThird_Opt(3));
        Observer.Observe('mode 4', RunTdsThird_Opt(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_Opt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_Opt(1));
        Observer.Observe('mode 2', RunTdsMainExt_Opt(2));
        Observer.Observe('mode 3', RunTdsMainExt_Opt(3));
        Observer.Observe('mode 4', RunTdsMainExt_Opt(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Enum(1));
        Observer.Observe('mode 2', RunTdsThird_Enum(2));
        Observer.Observe('mode 3', RunTdsThird_Enum(3));
        Observer.Observe('mode 4', RunTdsThird_Enum(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_Enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_Enum(1));
        Observer.Observe('mode 2', RunTdsMainExt_Enum(2));
        Observer.Observe('mode 3', RunTdsMainExt_Enum(3));
        Observer.Observe('mode 4', RunTdsMainExt_Enum(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_Date()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_Date(1));
        Observer.Observe('mode 2', RunTdsThird_Date(2));
        Observer.Observe('mode 3', RunTdsThird_Date(3));
        Observer.Observe('mode 4', RunTdsThird_Date(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_Date()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_Date(1));
        Observer.Observe('mode 2', RunTdsMainExt_Date(2));
        Observer.Observe('mode 3', RunTdsMainExt_Date(3));
        Observer.Observe('mode 4', RunTdsMainExt_Date(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsThird_DateTime()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsThird_DateTime(1));
        Observer.Observe('mode 2', RunTdsThird_DateTime(2));
        Observer.Observe('mode 3', RunTdsThird_DateTime(3));
        Observer.Observe('mode 4', RunTdsThird_DateTime(4));
        Observer.Finish();
    end;

    [Test]
    procedure TdsMainExt_DateTime()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTdsMainExt_DateTime(1));
        Observer.Observe('mode 2', RunTdsMainExt_DateTime(2));
        Observer.Observe('mode 3', RunTdsMainExt_DateTime(3));
        Observer.Observe('mode 4', RunTdsMainExt_DateTime(4));
        Observer.Finish();
    end;

    [Test]
    procedure UnrelDtoB_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Calls: Codeunit "REC TFR3 XC Calls";
    begin
        Observer.Observe('mode 1', Calls.RunUnrelDtoB_Bool(1));
        Observer.Observe('mode 2', Calls.RunUnrelDtoB_Bool(2));
        Observer.Observe('mode 3', Calls.RunUnrelDtoB_Bool(3));
        Observer.Observe('mode 4', Calls.RunUnrelDtoB_Bool(4));
        Observer.Finish();
    end;

    [Test]
    procedure UnrelBtoD_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Calls: Codeunit "REC TFR3 XC Calls";
    begin
        Observer.Observe('mode 1', Calls.RunUnrelBtoD_Bool(1));
        Observer.Observe('mode 2', Calls.RunUnrelBtoD_Bool(2));
        Observer.Observe('mode 3', Calls.RunUnrelBtoD_Bool(3));
        Observer.Observe('mode 4', Calls.RunUnrelBtoD_Bool(4));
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
