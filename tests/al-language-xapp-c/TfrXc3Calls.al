// Call sites in cross-app fixture C for the third TransferFields probe (al-runner issue 6924): C depends on A, B and D, so it can name the tables of B and D, which the main test app cannot (it depends on A, B and C only).
// local object: the call site and the owner apps are under test.

codeunit 76751 "REC TFR3 XC Calls"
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
    local procedure TryUnDtoB(var Tgt: Record "REC TFR3 UnDtoB Tgt"; var Src: Record "REC TFR3 UnDtoB Src"; Mode: Integer)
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

    procedure RunUnDtoB(Mode: Integer): Text
    var
        Src: Record "REC TFR3 UnDtoB Src";
        Tgt: Record "REC TFR3 UnDtoB Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76438 := true;
        ClearLastError();
        if TryUnDtoB(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76438,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76438,9'));
    end;

    [TryFunction]
    local procedure TryUnBtoD(var Tgt: Record "REC TFR3 UnBtoD Tgt"; var Src: Record "REC TFR3 UnBtoD Src"; Mode: Integer)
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

    procedure RunUnBtoD(Mode: Integer): Text
    var
        Src: Record "REC TFR3 UnBtoD Src";
        Tgt: Record "REC TFR3 UnBtoD Tgt";
    begin
        Src.Init();
        Src."No." := 'S1';
        Src.Keep := 3;
        Tgt.Init();
        Tgt."No." := 'T1';
        Tgt.Keep := 1;
        Tgt.X76517 := true;
        ClearLastError();
        if TryUnBtoD(Tgt, Src, Mode) then
            exit('ok: ' + Dump(Tgt, '1,76517,9'));
        exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | ' + Dump(Tgt, '1,76517,9'));
    end;

}
