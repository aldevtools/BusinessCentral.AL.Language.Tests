// Call sites in cross-app fixture C for the second TransferFields probe (al-runner issue 6924): C depends on A, B and D, so it can name the
// tables of B and D, which the main test app cannot (it depends on A, B and C only). Tests:
// tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp2.al.
// local object: the call site and the owner apps of the removed field are under test.

codeunit 76546 "REC TFR2 XC Calls"
{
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
    local procedure TryDtoB(var Tgt: Record "REC TFR2 XB Tgt Bool"; var Src: Record "REC TFR2 XD Src Bool"; Mode: Integer)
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

    procedure RunDtoB(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XD Src Bool";
        Tgt: Record "REC TFR2 XB Tgt Bool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryDtoB(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

    [TryFunction]
    local procedure TryBtoD(var Tgt: Record "REC TFR2 XD Tgt Bool"; var Src: Record "REC TFR2 XB Src Bool"; Mode: Integer)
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

    procedure RunBtoD(Mode: Integer): Text
    var
        Src: Record "REC TFR2 XB Src Bool";
        Tgt: Record "REC TFR2 XD Tgt Bool";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.F2 := true;
        ClearLastError();
        if TryBtoD(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,2,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,2,9'));
    end;

}
