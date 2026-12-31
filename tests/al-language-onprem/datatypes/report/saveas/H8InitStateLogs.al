// The log codeunit of H8InitStateTests.al.
codeunit 98982 "H8 State Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        InitMode: Integer;

    procedure Add(V: Text)
    begin
        Txt += V;
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := Txt;
        Txt := '';
        exit(R);
    end;

    procedure SetMode(M: Integer)
    begin
        InitMode := M;
    end;

    procedure Mode(): Integer
    begin
        exit(InitMode);
    end;
}
