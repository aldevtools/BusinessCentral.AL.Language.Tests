// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// local object: the tests assert trigger order, commit, and need pages with their own triggers.
// singleinstance-shared-on-purpose: one trigger log for five test codeunits; every test resets it first (Initialize), so none reads another's state.
codeunit 67229 "TP CloseSave Log"
{
    SingleInstance = true;

    var
        TempS: Record "TP CloseSave Row" temporary;
        TempT: Record "TP CloseSave Tmp Row";
        Events: Text;
        Notes: Text;
        ResMode: Text;

    procedure Reset(NewRes: Text)
    begin
        Events := '';
        Notes := '';
        ResMode := NewRes;
        TempS.Reset();
        TempS.DeleteAll();
        TempT.Reset();
        TempT.DeleteAll();
    end;

    procedure Res(): Text
    begin
        exit(ResMode);
    end;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := DelChr(Events, '>', ' ');
        Events := '';
    end;

    procedure Note(Entry: Text)
    begin
        Notes += Entry + '|';
    end;

    procedure AllNotes(): Text
    begin
        exit(Notes);
    end;

    procedure KeepS(var Source: Record "TP CloseSave Row" temporary)
    begin
        TempS.Copy(Source, true);
        TempS.Reset();
    end;

    procedure KeepT(var Source: Record "TP CloseSave Tmp Row")
    begin
        TempT.Copy(Source, true);
        TempT.Reset();
    end;

    procedure Rows(Src: Text) Result: Text
    var
        Row: Record "TP CloseSave Row";
        S: Record "TP CloseSave Row" temporary;
        T: Record "TP CloseSave Tmp Row";
    begin
        case Src of
            'N':
                if Row.FindSet() then
                    repeat
                        Result += Row."Code" + '=' + Row.Name + ';';
                    until Row.Next() = 0;
            'S':
                begin
                    S.Copy(TempS, true);
                    S.Reset();
                    if S.FindSet() then
                        repeat
                            Result += S."Code" + '=' + S.Name + ';';
                        until S.Next() = 0;
                end;
            'T':
                begin
                    T.Copy(TempT, true);
                    T.Reset();
                    if T.FindSet() then
                        repeat
                            Result += T."Code" + '=' + T.Name + ';';
                        until T.Next() = 0;
                end;
        end;
    end;

    procedure Err() Result: Text
    begin
        if GetLastErrorText() = 'NOERR' then
            Result := 'none'
        else
            // The action id in "The action with ID = <n> is not found" is replaced: it is a number the compiler makes.
            if StrPos(GetLastErrorText(), 'The action with ID = ') = 1 then
                Result := GetLastErrorCode() + ':The action with ID = <id> is not found on the page.'
            else
                Result := GetLastErrorCode() + ':' + CopyStr(GetLastErrorText(), 1, 110);
        ClearLastError();
    end;
}
