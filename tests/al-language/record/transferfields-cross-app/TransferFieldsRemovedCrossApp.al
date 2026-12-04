// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 95840-95844 of cross-app fixture A and table extensions 95840-95841 of fixture B
//   (tests/al-language-xapp-a/TfrXaTables.al, tests/al-language-xapp-b/TfrXbExtensions.al); own tables 95850-95857, codeunit 95850
// Probe: al-runner issue 6924 (a partner suite transfers fields of Base Application's Sales Header into a table of its own app, and Sales Header's
//   "Coupled to CRM" is declared ObsoleteState = Removed). TransferFieldsRemovedField.al says "Not measured: removed fields of two different apps
//   (cross-app)"; this file measures that area. All 12 tests passed on BC 27.5, 28.5 and 29.0 in the corpus CI (JUnit of each version).
// Area: Record.TransferFields where a field of a table, or of a table extension, is declared ObsoleteState = Removed in ANOTHER app than the table
//   on the other side of the call. No AL code can name a removed field, so only the other fields and the call result are observed: the target
//   field of the same number is seeded with a non-default value, so a copy over it shows. Every cell runs three calls on fresh records:
//   mode 1 = TransferFields(Src), mode 2 = TransferFields(Src, false), mode 3 = TransferFields(Src, true, true). Source: No. = S1, Keep = 3.
//   Target: No. = T1, Keep = 1. Each cell reads whether the call raised (text and code) and the target fields by number (1, 2 or 95840, 9).
//   - P1-P3: removed Boolean field 2 of fixture A's table, live field 2 of the main app's table as Boolean, Integer and Code[5].
//   - C1-C3: control, the same three targets with the removed source field in a table of the main app (one app).
//   - P4-P5: the reverse, a live Boolean source field of the main app into a removed field 2 of fixture A's table (Boolean, Code[5]).
//   - P6: a removed field on both sides, in fixture A (source) and in the main app (target).
//   - P7-P8: the removed field is a field of a table extension of fixture B (extending fixture A's table), as source with a live target field of
//     the main app (P7) and as target with a live source field of the main app (P8); the field number is that of the extension.
//   - P9: P1 with a temporary target record.
// Facts (identical on 27.5, 28.5 and 29.0, same as the one-app cells of TransferFieldsRemovedField.al):
//   - A removed SOURCE field of another app is not copied, with default arguments, with InitPrimaryKeyFields false and with
//     SkipFieldsNotMatchingType true: a live target field of the same number keeps its value, whatever its type (Boolean, Integer, Code[5]), also
//     for a temporary target record, and for a removed field of a table extension of a third app. The call raises nothing and the other fields
//     are copied (Keep = 3). The control with the removed field in the main app (one app) gives the same result.
//   - A removed TARGET field of another app never raises and never blocks the other fields, for a Boolean source into a removed Boolean or a
//     removed Code[5] (no type check), and for a field of a table extension. A removed field on both sides, in two apps, raises nothing.
// Not measured: removed fields of apps with no dependency between them (the cross-app fixtures give every app a dependency on A; a new app is a
//   bigger change, CONTRIBUTING.md "Multi-app fixtures"), a removed field of Base Application's own table (no AL code in a Cloud app can fill it
//   either way; the runner's refusal is about the same call shape).
// local object: the owner app of each removed field and the type of each field are under test.
// BC versions: 27.5, 28.5, 29.0 by CI

table 95850 "REC TFR Main Tgt Bool"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Boolean) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95851 "REC TFR Main Tgt Int"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Integer) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95852 "REC TFR Main Tgt Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Code[5]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95853 "REC TFR Main Src Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Boolean) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95854 "REC TFR Main Tgt Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95855 "REC TFR Main Src Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95856 "REC TFR Main Tgt Ext Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(9; Keep; Integer) { }
        field(95840; Flag; Boolean) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95857 "REC TFR Main Src Ext Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(9; Keep; Integer) { }
        field(95840; Flag; Boolean) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 95850 "REC TFR Removed XApp Tests"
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
    local procedure TryP1(var Tgt: Record "REC TFR Main Tgt Bool"; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP1(Mode: Integer): Text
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
        if TryP1(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryP2(var Tgt: Record "REC TFR Main Tgt Int"; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP2(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Int";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 5;
        ClearLastError();
        if TryP2(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryP3(var Tgt: Record "REC TFR Main Tgt Code"; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP3(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Code";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 'KEEP';
        ClearLastError();
        if TryP3(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryC1(var Tgt: Record "REC TFR Main Tgt Bool"; var Src: Record "REC TFR Main Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunC1(Mode: Integer): Text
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
        if TryC1(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryC2(var Tgt: Record "REC TFR Main Tgt Int"; var Src: Record "REC TFR Main Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunC2(Mode: Integer): Text
    var
        Src: Record "REC TFR Main Src Removed";
        Tgt: Record "REC TFR Main Tgt Int";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 5;
        ClearLastError();
        if TryC2(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryC3(var Tgt: Record "REC TFR Main Tgt Code"; var Src: Record "REC TFR Main Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunC3(Mode: Integer): Text
    var
        Src: Record "REC TFR Main Src Removed";
        Tgt: Record "REC TFR Main Tgt Code";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := 'KEEP';
        ClearLastError();
        if TryC3(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryP4(var Tgt: Record "REC TFR XA Tgt Removed Bool"; var Src: Record "REC TFR Main Src Live"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP4(Mode: Integer): Text
    var
        Src: Record "REC TFR Main Src Live";
        Tgt: Record "REC TFR XA Tgt Removed Bool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Src.F2 := true;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        ClearLastError();
        if TryP4(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,9'));
    end;

    [TryFunction]
    local procedure TryP5(var Tgt: Record "REC TFR XA Tgt Removed Code"; var Src: Record "REC TFR Main Src Live"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP5(Mode: Integer): Text
    var
        Src: Record "REC TFR Main Src Live";
        Tgt: Record "REC TFR XA Tgt Removed Code";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Src.F2 := true;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        ClearLastError();
        if TryP5(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,9'));
    end;

    [TryFunction]
    local procedure TryP6(var Tgt: Record "REC TFR Main Tgt Removed"; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP6(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Removed";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        ClearLastError();
        if TryP6(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,9'));
    end;

    [TryFunction]
    local procedure TryP7(var Tgt: Record "REC TFR Main Tgt Ext Live"; var Src: Record "REC TFR XA Ext Src"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP7(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Ext Src";
        Tgt: Record "REC TFR Main Tgt Ext Live";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.Flag := true;
        ClearLastError();
        if TryP7(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,95840,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,95840,9'));
    end;

    [TryFunction]
    local procedure TryP8(var Tgt: Record "REC TFR XA Ext Tgt"; var Src: Record "REC TFR Main Src Ext Live"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP8(Mode: Integer): Text
    var
        Src: Record "REC TFR Main Src Ext Live";
        Tgt: Record "REC TFR XA Ext Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Src.Flag := true;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        ClearLastError();
        if TryP8(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,9'));
    end;

    [TryFunction]
    local procedure TryP9(var Tgt: Record "REC TFR Main Tgt Bool" temporary; var Src: Record "REC TFR XA Src Removed"; Mode: Integer)
    begin
        case Mode of
            1:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
        end;
    end;

    local procedure RunP9(Mode: Integer): Text
    var
        Src: Record "REC TFR XA Src Removed";
        Tgt: Record "REC TFR Main Tgt Bool" temporary;
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryP9(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [Test]
    procedure TransferFields_RemovedSourceFieldOfOtherApp_IntoLiveBooleanField_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP1(1));
        Observer.Observe('mode 2', RunP1(2));
        Observer.Observe('mode 3', RunP1(3));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedSourceFieldOfOtherApp_IntoLiveIntegerField_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP2(1));
        Observer.Observe('mode 2', RunP2(2));
        Observer.Observe('mode 3', RunP2(3));
        Observer.Expect('mode 1', 'ok: 1=S1;2=5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedSourceFieldOfOtherApp_IntoLiveCodeField_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP3(1));
        Observer.Observe('mode 2', RunP3(2));
        Observer.Observe('mode 3', RunP3(3));
        Observer.Expect('mode 1', 'ok: 1=S1;2=KEEP;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=KEEP;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=KEEP;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedSourceFieldOfSameApp_IntoLiveBooleanField_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunC1(1));
        Observer.Observe('mode 2', RunC1(2));
        Observer.Observe('mode 3', RunC1(3));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedSourceFieldOfSameApp_IntoLiveIntegerField_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunC2(1));
        Observer.Observe('mode 2', RunC2(2));
        Observer.Observe('mode 3', RunC2(3));
        Observer.Expect('mode 1', 'ok: 1=S1;2=5;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=5;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=5;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedSourceFieldOfSameApp_IntoLiveCodeField_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunC3(1));
        Observer.Observe('mode 2', RunC3(2));
        Observer.Observe('mode 3', RunC3(3));
        Observer.Expect('mode 1', 'ok: 1=S1;2=KEEP;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=KEEP;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=KEEP;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_LiveBooleanSource_IntoRemovedBooleanFieldOfOtherApp_RaisesNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP4(1));
        Observer.Observe('mode 2', RunP4(2));
        Observer.Observe('mode 3', RunP4(3));
        Observer.Expect('mode 1', 'ok: 1=S1;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_LiveBooleanSource_IntoRemovedCodeFieldOfOtherApp_RaisesNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP5(1));
        Observer.Observe('mode 2', RunP5(2));
        Observer.Observe('mode 3', RunP5(3));
        Observer.Expect('mode 1', 'ok: 1=S1;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedFieldsOfTwoApps_SourceAndTarget_RaisesNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP6(1));
        Observer.Observe('mode 2', RunP6(2));
        Observer.Observe('mode 3', RunP6(3));
        Observer.Expect('mode 1', 'ok: 1=S1;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedExtensionFieldOfOtherApp_IntoLiveField_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP7(1));
        Observer.Observe('mode 2', RunP7(2));
        Observer.Observe('mode 3', RunP7(3));
        Observer.Expect('mode 1', 'ok: 1=S1;95840=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;95840=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;95840=true;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_LiveSource_IntoRemovedExtensionFieldOfOtherApp_RaisesNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP8(1));
        Observer.Observe('mode 2', RunP8(2));
        Observer.Observe('mode 3', RunP8(3));
        Observer.Expect('mode 1', 'ok: 1=S1;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;9=3;');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_RemovedSourceFieldOfOtherApp_IntoTemporaryTarget_KeepsTargetValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mode 1', RunP9(1));
        Observer.Observe('mode 2', RunP9(2));
        Observer.Observe('mode 3', RunP9(3));
        Observer.Expect('mode 1', 'ok: 1=S1;2=true;9=3;');
        Observer.Expect('mode 2', 'ok: 1=T1;2=true;9=3;');
        Observer.Expect('mode 3', 'ok: 1=S1;2=true;9=3;');
        Observer.Verify();
    end;
}
