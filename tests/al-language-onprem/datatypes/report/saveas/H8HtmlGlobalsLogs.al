// The log codeunit of H8HtmlGlobalsTests.al.
codeunit 98976 "H8 Globals Log"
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
