// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runtime-rs issue 6924 (runner issue 10200, a lost pass): a removed Option source field into a live Enum target field of the same number, both tables in this app.
// Area: Record.TransferFields with a source field declared ObsoleteState = Removed and a live target field of the same number holding a seeded value, source and target type Option or Enum (the shape of IC Outbox Transaction field 3 into Handled IC Outbox Trans. field 3). Every cell runs the four calls (default, (Src, false), (Src, true, true), (Src, false, true)) on fresh records. Observed on a local BC 27.5, 28.5 and 29.0 (not the oracle): every cell is identical, nothing raises, and the target field keeps its value (Sales Document); the CI run of this pull request is the evidence.
// local object: tables, enum and test codeunit of this file; the removed field and the live field are declared by the table of this app.
// BC versions: 27.5, 28.5, 29.0 by CI

enum 76990 "REC TFR4 Kind"
{
    value(0; " ") { }
    value(1; "Journal Line") { }
    value(2; "Sales Document") { }
    value(3; "Purchase Document") { }
}

table 76990 "REC TFR4 OE Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Option) { OptionMembers = " ","Journal Line","Sales Document","Purchase Document"; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '29.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76991 "REC TFR4 OE Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Enum "REC TFR4 Kind") { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76992 "REC TFR4 EO Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Enum "REC TFR4 Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '29.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76993 "REC TFR4 EO Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Option) { OptionMembers = " ","Journal Line","Sales Document","Purchase Document"; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76994 "REC TFR4 OO Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Option) { OptionMembers = " ","Journal Line","Sales Document","Purchase Document"; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '29.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76995 "REC TFR4 OO Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Option) { OptionMembers = " ","Journal Line","Sales Document","Purchase Document"; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76996 "REC TFR4 EE Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Enum "REC TFR4 Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '29.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76997 "REC TFR4 EE Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(3; X3; Enum "REC TFR4 Kind") { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 76990 "REC TFR4 Removed Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Dump(RecVariant: Variant): Text
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        NoText: Text;
        No: Integer;
        Result: Text;
    begin
        RecRef.GetTable(RecVariant);
        foreach NoText in '1,3,9'.Split(',') do begin
            Evaluate(No, NoText);
            FldRef := RecRef.Field(No);
            Result += Format(No) + '=' + Format(FldRef.Value(), 0, 9) + ';';
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryOE(var Tgt: Record "REC TFR4 OE Tgt"; var Src: Record "REC TFR4 OE Src"; Mode: Integer)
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

    local procedure RunOE(Mode: Integer): Text
    var
        Src: Record "REC TFR4 OE Src";
        Tgt: Record "REC TFR4 OE Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X3 := Tgt.X3::"Sales Document";
        ClearLastError();
        if TryOE(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt));
    end;

    [Test]
    procedure OE()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunOE(1));
        Observer.Observe('mode 2', RunOE(2));
        Observer.Observe('mode 3', RunOE(3));
        Observer.Observe('mode 4', RunOE(4));
        Observer.Expect('mode 1', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;3=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;3=2;9=3;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEO(var Tgt: Record "REC TFR4 EO Tgt"; var Src: Record "REC TFR4 EO Src"; Mode: Integer)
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

    local procedure RunEO(Mode: Integer): Text
    var
        Src: Record "REC TFR4 EO Src";
        Tgt: Record "REC TFR4 EO Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X3 := 2;
        ClearLastError();
        if TryEO(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt));
    end;

    [Test]
    procedure EO()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunEO(1));
        Observer.Observe('mode 2', RunEO(2));
        Observer.Observe('mode 3', RunEO(3));
        Observer.Observe('mode 4', RunEO(4));
        Observer.Expect('mode 1', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;3=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;3=2;9=3;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOO(var Tgt: Record "REC TFR4 OO Tgt"; var Src: Record "REC TFR4 OO Src"; Mode: Integer)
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

    local procedure RunOO(Mode: Integer): Text
    var
        Src: Record "REC TFR4 OO Src";
        Tgt: Record "REC TFR4 OO Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X3 := 2;
        ClearLastError();
        if TryOO(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt));
    end;

    [Test]
    procedure OO()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunOO(1));
        Observer.Observe('mode 2', RunOO(2));
        Observer.Observe('mode 3', RunOO(3));
        Observer.Observe('mode 4', RunOO(4));
        Observer.Expect('mode 1', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;3=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;3=2;9=3;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEE(var Tgt: Record "REC TFR4 EE Tgt"; var Src: Record "REC TFR4 EE Src"; Mode: Integer)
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

    local procedure RunEE(Mode: Integer): Text
    var
        Src: Record "REC TFR4 EE Src";
        Tgt: Record "REC TFR4 EE Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X3 := Tgt.X3::"Sales Document";
        ClearLastError();
        if TryEE(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt));
    end;

    [Test]
    procedure EE()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunEE(1));
        Observer.Observe('mode 2', RunEE(2));
        Observer.Observe('mode 3', RunEE(3));
        Observer.Observe('mode 4', RunEE(4));
        Observer.Expect('mode 1', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;3=2;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;3=2;9=3;');
        Observer.Expect('mode 4', 'ok: 1=T1;3=2;9=3;');
        Observer.Verify();
    end;
}
