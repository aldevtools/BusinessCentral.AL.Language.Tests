// The log, mark table and trigger body of H8UseTests.al.
table 98984 "H8 Use Mark"
{
    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Data; Blob) { }
    }
}

codeunit 98985 "H8 Use Log"
{
    SingleInstance = true;

    var
        TempStream: Record "H8 Use Mark" temporary;
        Txt: Text;
        InitMode: Integer;

    procedure Reset()
    begin
        Txt := '';
        InitMode := 0;
    end;

    procedure SetMode(M: Integer)
    begin
        InitMode := M;
    end;

    procedure Mode(): Integer
    begin
        exit(InitMode);
    end;

    procedure Add(Part: Text)
    begin
        Txt += Part + ';';
    end;

    procedure Get(): Text
    begin
        exit(Txt);
    end;

    procedure Out(var O: OutStream)
    begin
        Clear(TempStream);
        TempStream.Data.CreateOutStream(O, TextEncoding::UTF8);
    end;
}

codeunit 98986 "H8 Use Hook"
{
    procedure Init()
    var
        Mark: Record "H8 Use Mark";
        Log: Codeunit "H8 Use Log";
    begin
        Log.Add('i');
        if (Log.Mode() = 2) or (Log.Mode() = 4) then
            Mark.Insert(true);
        if Log.Mode() = 1 then
            Error('BOOM');
    end;
}

// Runs one sequence on one report variable. A digit sets the mode of OnInitReport, a letter is a use:
// g Language read, s Language := 1031, r Run, e Execute(''), t Touch, x SaveAs Xml, u SaveAs Xml with the result used,
// h SaveAsHtml to a file, H the same with its result used. Kind P is ProcessingOnly, R RDLC without a request page,
// Q RDLC with a request page, N a request page and no layout.
// The log is <use>: <trigger log> <result> w<rows>.
codeunit 98987 "H8 Use Run"
{
    var
        Log: Codeunit "H8 Use Log";
        P: Report "H8 U PO";
        R: Report "H8 U Rdlc";
        Q: Report "H8 U RdlcPage";
        N: Report "H8 U Page";
        Kind: Code[1];

    procedure Go(K: Code[1]; Seq: Text): Text
    var
        Mark: Record "H8 Use Mark";
        Op: Text[1];
        I: Integer;
        Mode: Integer;
    begin
        Mark.DeleteAll();
        Commit();
        Clear(P);
        Clear(R);
        Clear(Q);
        Clear(N);
        ClearLastError();
        Kind := K;
        Log.Reset();
        for I := 1 to StrLen(Seq) do begin
            Op := CopyStr(Seq, I, 1);
            if Evaluate(Mode, Op) then
                Log.SetMode(Mode)
            else begin
                Log.Add(Op + ':');
                if (Log.Mode() = 2) or (Log.Mode() = 4) then
                    Run1(Op)
                else
                    if not Try1(Op) then
                        Log.Add(ErrorName());
                Log.Add('w' + Format(Mark.Count()));
            end;
        end;
        exit(Log.Get());
    end;

    // !B the error of OnInitReport, !U format not supported, !R already run, !N no layout, !PO processing-only.
    procedure ErrorName(): Text
    var
        T: Text;
    begin
        T := GetLastErrorText();
        if T = '' then
            exit('');
        if T = 'BOOM' then
            exit('!B');
        if T = 'The Html output format is not supported by the current report layout format.' then
            exit('!U');
        if T = 'The object has been run. Use the function CLEAR(Report).' then
            exit('!R');
        if T.StartsWith('Report ' + Format(Report::"H8 U Page", 0, 9) + ' does not have a valid layout.') then
            exit('!N');
        if T = 'Report ' + Format(Report::"H8 U PO", 0, 9) + ' is a processing-only report. Output cannot be rendered and saved to a file.' then
            exit('!PO');
        exit('!{' + T + '}');
    end;

    local procedure Used(Ok: Boolean): Text
    begin
        if Ok then
            exit('=T' + ErrorName());
        exit('=F' + ErrorName());
    end;

    local procedure FileName(): Text
    begin
        exit(TemporaryPath() + 'h8-8074-use.html');
    end;

    [TryFunction]
    local procedure Try1(Op: Text[1])
    begin
        Run1(Op);
    end;

    local procedure Run1(Op: Text[1])
    var
        O: OutStream;
        Ok: Boolean;
    begin
        Log.Out(O);
        case Kind of
            'P':
                case Op of
                    'g':
                        Log.Add('=' + Format(P.Language));
                    's':
                        P.Language := 1031;
                    'r':
                        P.Run();
                    'e':
                        P.Execute('');
                    't':
                        P.Touch();
                    'x':
                        P.SaveAs('', ReportFormat::Xml, O);
                    'u':
                        begin
                            Ok := P.SaveAs('', ReportFormat::Xml, O);
                            Log.Add(Used(Ok));
                        end;
                end;
            'R':
                case Op of
                    'g':
                        Log.Add('=' + Format(R.Language));
                    's':
                        R.Language := 1031;
                    'r':
                        R.Run();
                    'e':
                        R.Execute('');
                    't':
                        R.Touch();
                    'x':
                        R.SaveAs('', ReportFormat::Xml, O);
                    'u':
                        begin
                            Ok := R.SaveAs('', ReportFormat::Xml, O);
                            Log.Add(Used(Ok));
                        end;
                    'h':
                        R.SaveAsHtml(FileName());
                    'H':
                        begin
                            Ok := R.SaveAsHtml(FileName());
                            Log.Add(Used(Ok));
                        end;
                end;
            'Q':
                case Op of
                    'e':
                        Q.Execute('');
                    't':
                        Q.Touch();
                    'x':
                        Q.SaveAs('', ReportFormat::Xml, O);
                    'h':
                        Q.SaveAsHtml(FileName());
                    'H':
                        begin
                            Ok := Q.SaveAsHtml(FileName());
                            Log.Add(Used(Ok));
                        end;
                end;
            'N':
                case Op of
                    'e':
                        N.Execute('');
                    't':
                        N.Touch();
                    'x':
                        N.SaveAs('', ReportFormat::Xml, O);
                    'h':
                        N.SaveAsHtml(FileName());
                    'H':
                        begin
                            Ok := N.SaveAsHtml(FileName());
                            Log.Add(Used(Ok));
                        end;
                end;
        end;
    end;
}
