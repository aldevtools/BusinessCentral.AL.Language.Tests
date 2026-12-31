// Reports of H8HtmlGlobalsTests.al (al-runner issue 8074): globals of a report around a save.
// OnInitReport logs what it sees, then does what the log's mode says: 0 nothing, 1 Error, 2 Error while P is empty,
// 3 Error while Own was empty when the trigger started, 4 Error of a Label with parameters, 5 a failed Get.
report 98970 "H8 G Rdlc"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = filter(1 ..));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
    }

    trigger OnInitReport()
    var
        Row: Record "H8 Row";
        WasEmpty: Boolean;
    begin
        WasEmpty := Own = '';
        Log.Add('i(' + State() + ')');
        Own += 'o';
        if not Tmp.Get('I') then begin
            Tmp."Code" := 'I';
            Tmp.Insert();
        end;
        case Log.Mode() of
            1:
                Error('init boom');
            2:
                if P = '' then
                    Error('init boom');
            3:
                if WasEmpty then
                    Error('init boom');
            4:
                Error(BoomLbl, 'x', 5);
            5:
                Row.Get('NOPE');
        end;
    end;

    var
        Tmp: Record "H8 Row" temporary;
        Log: Codeunit "H8 Globals Log";
        P: Text;
        Own: Text;
        BoomLbl: Label 'boom %1 %2', Comment = '%1 text, %2 number';

    procedure SetP(V: Text)
    begin
        P := V;
    end;

    procedure AddRows()
    begin
        Tmp."Code" := 'A';
        Tmp.Insert();
        Tmp."Code" := 'B';
        Tmp.Insert();
    end;

    // P, the global OnInitReport writes, the codes of the temporary table and the filter of the data item record.
    procedure State(): Text
    var
        Codes: Text;
    begin
        if Tmp.FindSet() then
            repeat
                Codes += Tmp."Code";
            until Tmp.Next() = 0;
        exit(P + ',' + Own + ',' + Codes + ',' + Numbers.GetFilter(Number));
    end;
}

report 98977 "H8 G Word"
{
    UseRequestPage = false;
    DefaultRenderingLayout = W;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(W) { Type = Word; LayoutFile = './reports/H8HtmlSave.docx'; }
    }

    trigger OnInitReport()
    var
        Row: Record "H8 Row";
    begin
        Log.Add('i');
        case Log.Mode() of
            4:
                Error(BoomLbl, 'x', 5);
            5:
                Row.Get('NOPE');
        end;
    end;

    var
        Log: Codeunit "H8 Globals Log";
        BoomLbl: Label 'boom %1 %2', Comment = '%1 text, %2 number';
}
