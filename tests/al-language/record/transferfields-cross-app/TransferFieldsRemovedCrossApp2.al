// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 76530-76541 of cross-app fixture A, 76542-76545 of B, codeunit 76546 of C, tables 76547-76548 of D
//   (tests/al-language-xapp-{a,b,c,d}/TfrXa2Tables.al, TfrXb2Objects.al, TfrXc2Calls.al, TfrXd2Tables.al), tables 95850-95857 of
//   TransferFieldsRemovedCrossApp.al; own tables 77764-77765, 76552-76558 and 76560, table extension 76549, codeunit 76559
// Probe: al-runner issue 6924 (a partner suite transfers fields of Base Application's Sales Header, whose "Coupled to CRM" is declared
//   ObsoleteState = Removed, into a table of its own app). TransferFieldsRemovedCrossApp.al measures the Boolean source with default arguments,
//   (Src, false) and (Src, true, true). This file measures the shapes that file lists as not measured, and the fourth argument form.
// Area: Record.TransferFields where the SOURCE field is declared ObsoleteState = Removed and the target field of the same number is live and
//   holds a seeded value, so a copy over it shows. Every cell runs four calls on fresh records: mode 1 = TransferFields(Src),
//   mode 2 = (Src, false), mode 3 = (Src, true, true), mode 4 = (Src, false, true). Each cell reads whether the call raised and the fields by number.
//   - XA_Removed_<Type>: removed field 2 of fixture A's table (Integer, Code[10], Text[30], Decimal, Option, Enum, Date, DateTime) into a live field 2
//     of the same type in the main app.
//   - XA_Removed_Boolean and OneApp_Removed_Boolean: the cells of TransferFieldsRemovedCrossApp.al (P1, C1) with mode 4.
//   - XB_Removed_Boolean_IntoXaLive: the source app (B) depends on the target app (A).
//   - XaTable_XbRemovedField: both tables are of A; the removed field and the live field are fields of B's table extensions.
//   - XaTable_MainRemovedField: the removed field is a field of a table extension of the main app (the target's app) on A's table.
//   - BaseApp_SalesHeader_Removed: Base Application's "Sales Header", field 720 "Coupled to CRM", into a live Boolean field 720 of the main app.
//   - XD_..._NoDependency and XB_..._NoDependency: the source and the target are tables of D and B, neither depends on the other; the call
//     sites are in fixture C, which depends on both.
// local object: the owner app of the removed field and the type of each field are under test.
// BC versions: 27.5, 28.5, 29.0 by CI

table 77764 "REC TFR2 Main Tgt Int"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Integer) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 77765 "REC TFR2 Main Tgt Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Code[10]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76552 "REC TFR2 Main Tgt Text"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Text[30]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76553 "REC TFR2 Main Tgt Dec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Decimal) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76554 "REC TFR2 Main Tgt Opt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Option) { OptionMembers = None,Alpha,Beta; }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76555 "REC TFR2 Main Tgt Enum"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Enum "REC TFR2 XA Kind") {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76556 "REC TFR2 Main Tgt Date"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Date) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76557 "REC TFR2 Main Tgt DateTime"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; DateTime) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76558 "REC TFR2 Main Tgt Sales"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Document Type"; Enum "Sales Document Type") {  }
        field(3; "No."; Code[20]) {  }
        field(720; F720; Boolean) {  }
    }

    keys
    {
        key(PK; "Document Type", "No.") { Clustered = true; }
    }
}

table 76560 "REC TFR2 Main Tgt Flag"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(76549; "Main Flag"; Boolean) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76549 "REC TFR2 Main Two Src Ext" extends "REC TFR2 XA Two Src"
{
    fields
    {
        field(76549; "Main Removed Flag"; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

codeunit 76559 "REC TFR2 Removed XApp Tests"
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
    local procedure TryTInt(var Tgt: Record "REC TFR2 Main Tgt Int"; var Src: Record "REC TFR2 XA Src Int"; Mode: Integer)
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

    procedure RunTInt(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src Int";
        Tgt: Record "REC TFR2 Main Tgt Int";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 5;
        ClearLastError();
        if TryTInt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTCode(var Tgt: Record "REC TFR2 Main Tgt Code"; var Src: Record "REC TFR2 XA Src Code"; Mode: Integer)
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

    procedure RunTCode(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src Code";
        Tgt: Record "REC TFR2 Main Tgt Code";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 'KEEP';
        ClearLastError();
        if TryTCode(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTText(var Tgt: Record "REC TFR2 Main Tgt Text"; var Src: Record "REC TFR2 XA Src Text"; Mode: Integer)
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

    procedure RunTText(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src Text";
        Tgt: Record "REC TFR2 Main Tgt Text";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 'keep text';
        ClearLastError();
        if TryTText(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTDec(var Tgt: Record "REC TFR2 Main Tgt Dec"; var Src: Record "REC TFR2 XA Src Dec"; Mode: Integer)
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

    procedure RunTDec(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src Dec";
        Tgt: Record "REC TFR2 Main Tgt Dec";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 5.5;
        ClearLastError();
        if TryTDec(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTOpt(var Tgt: Record "REC TFR2 Main Tgt Opt"; var Src: Record "REC TFR2 XA Src Opt"; Mode: Integer)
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

    procedure RunTOpt(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src Opt";
        Tgt: Record "REC TFR2 Main Tgt Opt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := Tgt.F2::Beta;
        ClearLastError();
        if TryTOpt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTEnum(var Tgt: Record "REC TFR2 Main Tgt Enum"; var Src: Record "REC TFR2 XA Src Enum"; Mode: Integer)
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

    procedure RunTEnum(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src Enum";
        Tgt: Record "REC TFR2 Main Tgt Enum";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := "REC TFR2 XA Kind"::Beta;
        ClearLastError();
        if TryTEnum(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTDate(var Tgt: Record "REC TFR2 Main Tgt Date"; var Src: Record "REC TFR2 XA Src Date"; Mode: Integer)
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

    procedure RunTDate(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src Date";
        Tgt: Record "REC TFR2 Main Tgt Date";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := DMY2Date(5, 6, 2025);
        ClearLastError();
        if TryTDate(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTDateTime(var Tgt: Record "REC TFR2 Main Tgt DateTime"; var Src: Record "REC TFR2 XA Src DateTime"; Mode: Integer)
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

    procedure RunTDateTime(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Src DateTime";
        Tgt: Record "REC TFR2 Main Tgt DateTime";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := CreateDateTime(DMY2Date(5, 6, 2025), 120000T);
        ClearLastError();
        if TryTDateTime(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryXaBool(var Tgt: Record "REC TFR Main Tgt Bool"; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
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

    procedure RunXaBool(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Bool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryXaBool(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryOneApp(var Tgt: Record "REC TFR Main Tgt Bool"; var Src: Record "REC TFR Main Src Removed"; Mode: Integer)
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

    procedure RunOneApp(Mode: Integer): Text
    var
        Src: Record "REC TFR Main Src Removed";
        Tgt: Record "REC TFR Main Tgt Bool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryOneApp(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryBtoA(var Tgt: Record "REC TFR2 XA Tgt Bool"; var Src: Record "REC TFR2 XB Src Bool"; Mode: Integer)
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

    procedure RunBtoA(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XB Src Bool";
        Tgt: Record "REC TFR2 XA Tgt Bool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryBtoA(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryTwo(var Tgt: Record "REC TFR2 XA Two Tgt"; var Src: Record "REC TFR2 XA Two Src"; Mode: Integer)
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

    procedure RunTwo(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Two Src";
        Tgt: Record "REC TFR2 XA Two Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt."XB Flag" := true;
        ClearLastError();
        if TryTwo(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76542,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76542,9'));
    end;

    [TryFunction]
    local procedure TryMainExt(var Tgt: Record "REC TFR2 Main Tgt Flag"; var Src: Record "REC TFR2 XA Two Src"; Mode: Integer)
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

    procedure RunMainExt(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XA Two Src";
        Tgt: Record "REC TFR2 Main Tgt Flag";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt."Main Flag" := true;
        ClearLastError();
        if TryMainExt(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76549,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76549,9'));
    end;

    [TryFunction]
    local procedure TrySales(var Tgt: Record "REC TFR2 Main Tgt Sales"; var Src: Record "Sales Header"; Mode: Integer)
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

    procedure RunSales(Mode: Integer): Text
    var
        Src: Record "Sales Header";
        Tgt: Record "REC TFR2 Main Tgt Sales";
    begin
        Src.Init();
        Src."No." := 'S1';
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.F720 := true;
        ClearLastError();
        if TrySales(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '3,720'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '3,720'));
    end;

    [Test]
    procedure XA_Removed_Int_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTInt(1));
        Observer.Observe('mode 2', RunTInt(2));
        Observer.Observe('mode 3', RunTInt(3));
        Observer.Observe('mode 4', RunTInt(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_Code_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTCode(1));
        Observer.Observe('mode 2', RunTCode(2));
        Observer.Observe('mode 3', RunTCode(3));
        Observer.Observe('mode 4', RunTCode(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=KEEP;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=KEEP;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=KEEP;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=KEEP;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_Text_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTText(1));
        Observer.Observe('mode 2', RunTText(2));
        Observer.Observe('mode 3', RunTText(3));
        Observer.Observe('mode 4', RunTText(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=keep text;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=keep text;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=keep text;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=keep text;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_Dec_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTDec(1));
        Observer.Observe('mode 2', RunTDec(2));
        Observer.Observe('mode 3', RunTDec(3));
        Observer.Observe('mode 4', RunTDec(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=5.5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=5.5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=5.5;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=5.5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_Opt_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTOpt(1));
        Observer.Observe('mode 2', RunTOpt(2));
        Observer.Observe('mode 3', RunTOpt(3));
        Observer.Observe('mode 4', RunTOpt(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_Enum_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTEnum(1));
        Observer.Observe('mode 2', RunTEnum(2));
        Observer.Observe('mode 3', RunTEnum(3));
        Observer.Observe('mode 4', RunTEnum(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=2;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_Date_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTDate(1));
        Observer.Observe('mode 2', RunTDate(2));
        Observer.Observe('mode 3', RunTDate(3));
        Observer.Observe('mode 4', RunTDate(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=2025-06-05;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=2025-06-05;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=2025-06-05;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=2025-06-05;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_DateTime_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTDateTime(1));
        Observer.Observe('mode 2', RunTDateTime(2));
        Observer.Observe('mode 3', RunTDateTime(3));
        Observer.Observe('mode 4', RunTDateTime(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=2025-06-05T12:00:00Z;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=2025-06-05T12:00:00Z;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XA_Removed_Boolean_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunXaBool(1));
        Observer.Observe('mode 2', RunXaBool(2));
        Observer.Observe('mode 3', RunXaBool(3));
        Observer.Observe('mode 4', RunXaBool(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure OneApp_Removed_Boolean_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunOneApp(1));
        Observer.Observe('mode 2', RunOneApp(2));
        Observer.Observe('mode 3', RunOneApp(3));
        Observer.Observe('mode 4', RunOneApp(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XB_Removed_Boolean_IntoXaLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunBtoA(1));
        Observer.Observe('mode 2', RunBtoA(2));
        Observer.Observe('mode 3', RunBtoA(3));
        Observer.Observe('mode 4', RunBtoA(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XaTable_XbRemovedField_IntoXaTableXbLiveField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunTwo(1));
        Observer.Observe('mode 2', RunTwo(2));
        Observer.Observe('mode 3', RunTwo(3));
        Observer.Observe('mode 4', RunTwo(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76542=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76542=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76542=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76542=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XaTable_MainRemovedField_IntoMainLiveField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunMainExt(1));
        Observer.Observe('mode 2', RunMainExt(2));
        Observer.Observe('mode 3', RunMainExt(3));
        Observer.Observe('mode 4', RunMainExt(4));
        Observer.Expect('mode 1', 'ok: 1=S1;76549=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;76549=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;76549=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;76549=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseApp_SalesHeader_Removed_IntoMainLive()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunSales(1));
        Observer.Observe('mode 2', RunSales(2));
        Observer.Observe('mode 3', RunSales(3));
        Observer.Observe('mode 4', RunSales(4));
        Observer.Expect('mode 1', 'ok: 3=S1;720=true;');
        Observer.Expect('mode 2', 'ok: 3=T1;720=true;');
        Observer.Expect('mode 3', 'ok: 3=S1;720=true;');
        Observer.Expect('mode 4', 'ok: 3=T1;720=true;');
        Observer.Verify();
    end;

    [Test]
    procedure XD_Removed_Boolean_IntoXbLive_NoDependency()
    var
        Observer: Codeunit "Probe Observer";
        Calls: Codeunit "REC TFR2 XC Calls";
    begin
        Observer.Observe('mode 1', Calls.RunDtoB(1));
        Observer.Observe('mode 2', Calls.RunDtoB(2));
        Observer.Observe('mode 3', Calls.RunDtoB(3));
        Observer.Observe('mode 4', Calls.RunDtoB(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure XB_Removed_Boolean_IntoXdLive_NoDependency()
    var
        Observer: Codeunit "Probe Observer";
        Calls: Codeunit "REC TFR2 XC Calls";
    begin
        Observer.Observe('mode 1', Calls.RunBtoD(1));
        Observer.Observe('mode 2', Calls.RunBtoD(2));
        Observer.Observe('mode 3', Calls.RunBtoD(3));
        Observer.Observe('mode 4', Calls.RunBtoD(4));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;2=true;9=3;');
        Observer.Verify();
    end;
}
