// The log codeunits of H8HtmlSaveMatrixFixtures.al, one for each test codeunit. They are in a file of their own, so
// that the reports of the fixtures belong to neither of them.

codeunit 98973 "H8 Matrix Log"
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

    procedure Init(): Boolean
    var
        Row: Record "H8 Row";
    begin
        Add('i');
        case InitMode of
            2:
                Error('init boom');
            3, 4:
                begin
                    Row."Code" := 'INIT';
                    Row.Insert();
                end;
        end;
        exit(InitMode = 1);
    end;
}

codeunit 98974 "H8 Format Log"
{
    SingleInstance = true;

    var
        Txt: Text;

    procedure Add(V: Text; F: ReportFormat)
    begin
        Txt += V + '=' + CopyStr(Format(F), 1, 2) + ',';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := Txt;
        Txt := '';
        exit(R);
    end;
}
