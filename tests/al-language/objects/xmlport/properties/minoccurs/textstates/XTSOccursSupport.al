// Support objects of the "XTSOccurs" tests (XmlPort text export). Tables: XTSTables.al.

codeunit 61915 "XTSO Run"
{
    trigger OnRun()
    var
        S: Codeunit "XTSO State";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Data: Text;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Xmlport.Export(S.GetPort(), OutS);
        if TempBlob.HasValue() then begin
            TempBlob.CreateInStream(InS, TextEncoding::UTF8);
            InS.Read(Data);
        end;
        S.SetData(Data);
    end;
}

codeunit 61916 "XTSO State"
{
    SingleInstance = true;

    var
        Port: Integer;
        Mode: Text;
        Log: Text;
        Data: Text;
        HNo: Integer;
        CNo: Integer;

    procedure GetPort(): Integer
    begin
        exit(Port);
    end;

    procedure SetData(D: Text)
    begin
        Data := D;
    end;

    procedure RunCell(P: Integer; M: Text; D: Text): Text
    var
        CrLf: Text[2];
    begin
        Port := P;
        Mode := M;
        Log := '';
        Data := '';
        HNo := 0;
        CNo := 0;
        Seed(D);
        Commit();
        CrLf[1] := 13;
        CrLf[2] := 10;
        if not Codeunit.Run(Codeunit::"XTSO Run") then
            Data := 'ERR ' + CopyStr(GetLastErrorText(), 1, 90);
        exit(M + '.' + D + '=' + Data.Replace(CrLf, '|').Replace('#', '@') + '~' + Log);
    end;

    local procedure Seed(D: Text)
    var
        H: Record "XTS Head";
        C: Record "XTS Line";
        I: Integer;
        K: Integer;
        N: Integer;
    begin
        H.DeleteAll();
        C.DeleteAll();
        case D of
            '-':
                exit;
            '-o':
                AddLine(110, 10);
            '-z':
                begin
                    AddLine(110, 0);
                    AddLine(120, 0);
                end;
            else
                for I := 1 to StrLen(D) do begin
                    H.Init();
                    H.Id := I * 10;
                    H.Name := CopyStr('ABC', I, 1);
                    H.Insert();
                    Evaluate(N, CopyStr(D, I, 1));
                    for K := 1 to N do
                        AddLine(I * 100 + K * 10, I * 10);
                end;
        end;
    end;

    local procedure AddLine(Id: Integer; Parent: Integer)
    var
        C: Record "XTS Line";
    begin
        C.Id := Id;
        C.ParentId := Parent;
        C.Note := 'n' + Format((Id mod 100) div 10);
        C.Insert();
    end;

    procedure PreH(): Boolean
    begin
        Log += 'p';
        exit(Mode = 'HP');
    end;

    procedure PreC(): Boolean
    begin
        Log += 'q';
        CNo := 0;
        exit(Mode = 'CP');
    end;

    procedure Post(var H: Record "XTS Head"; var C: Record "XTS Line")
    begin
        Log += 'P' + Format(H.Id) + H.Name + '/' + Format(C.Id) + C.Note;
    end;

    procedure GetH(var H: Record "XTS Head"; var C: Record "XTS Line"): Integer
    var
        O: Record "XTS Head";
    begin
        HNo += 1;
        Log += 'h' + Format(H.Id) + '/' + Format(C.Id) + ' ';
        if CopyStr(Mode, 1, 1) <> 'H' then
            exit(0);
        if Mode = 'HSA' then
            exit(1);
        if (Mode = 'HB2') and (HNo = 2) then
            exit(2);
        if (Mode = 'HQ2') and (HNo = 2) then
            exit(3);
        if HNo > 1 then
            exit(0);
        case Mode of
            'HS1':
                exit(1);
            'HB1':
                exit(2);
            'HQ1':
                exit(3);
            'HD2':
                if O.Get(H.Id + 10) then
                    O.Delete();
            'HM2':
                if O.Get(H.Id + 10) then begin
                    O.Name := 'M';
                    O.Modify();
                end;
            'HI':
                begin
                    O.Id := H.Id + 5;
                    O.Name := 'I';
                    O.Insert();
                end;
            'HDC':
                begin
                    O.Get(H.Id);
                    O.Delete();
                end;
            'HNX':
                exit(4);
            'HFL':
                exit(5);
        end;
        exit(0);
    end;

    procedure GetC(var H: Record "XTS Head"; var C: Record "XTS Line"): Integer
    var
        O: Record "XTS Line";
        OH: Record "XTS Head";
    begin
        CNo += 1;
        Log += 'c' + Format(C.Id) + '/' + Format(H.Id) + ' ';
        if CopyStr(Mode, 1, 1) <> 'C' then
            exit(0);
        if Mode = 'CSA' then
            exit(1);
        if (Mode = 'CB2') and (CNo = 2) then
            exit(2);
        if (Mode = 'CQ2') and (CNo = 2) then
            exit(3);
        if CNo > 1 then
            exit(0);
        case Mode of
            'CS1':
                exit(1);
            'CB1':
                exit(2);
            'CQ1':
                exit(3);
            'CD2':
                if O.Get(C.Id + 10) then
                    O.Delete();
            'CM2':
                if O.Get(C.Id + 10) then begin
                    O.Note := 'M';
                    O.Modify();
                end;
            'CI':
                begin
                    O.Id := C.Id + 5;
                    O.ParentId := C.ParentId;
                    O.Note := 'I';
                    O.Insert();
                end;
            'CDC':
                begin
                    O.Get(C.Id);
                    O.Delete();
                end;
            'CNX':
                exit(4);
            'CFL':
                exit(5);
            'CH2':
                if OH.Get(C.ParentId + 10) then
                    OH.Delete();
        end;
        exit(0);
    end;
}
