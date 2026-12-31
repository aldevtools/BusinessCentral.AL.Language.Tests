// Reports of H8InitStateTests.al (al-runner issue 8074): when a report variable counts as initialized.
// OnInitReport logs the globals it sees, then does what the log's mode says: 0 returns, 1 Error, 2 CurrReport.Quit
// after it wrote a row. "H8 S Page" has a request page and no layout, "H8 S Rdlc" has an RDLC layout and no request page.
report 98978 "H8 S Page"
{
    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('d');
            end;
        }
    }

    trigger OnInitReport()
    var
        Row: Record "H8 Row";
    begin
        Log.Add('i(' + Own + ',' + P + ')');
        Own += 'o';
        case Log.Mode() of
            1:
                Error('init boom');
            2:
                begin
                    Row."Code" := 'I';
                    Row.Insert();
                    CurrReport.Quit();
                end;
        end;
    end;

    var
        Log: Codeunit "H8 State Log";
        P: Text;
        Own: Text;

    procedure F(): Text
    var
        Row: Record "H8 Row";
    begin
        Row."Code" := 'F';
        Row.Insert();
        P += 'p';
        exit(Own + ',' + P);
    end;
}

report 98979 "H8 S Rdlc"
{
    UseRequestPage = false;
    DefaultRenderingLayout = R;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('d');
            end;
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/H8HtmlSave.rdl'; }
    }

    trigger OnInitReport()
    var
        Row: Record "H8 Row";
    begin
        Log.Add('i(' + Own + ',' + P + ')');
        Own += 'o';
        case Log.Mode() of
            1:
                Error('init boom');
            2:
                begin
                    Row."Code" := 'I';
                    Row.Insert();
                    CurrReport.Quit();
                end;
        end;
    end;

    var
        Log: Codeunit "H8 State Log";
        P: Text;
        Own: Text;

    procedure F(): Text
    var
        Row: Record "H8 Row";
    begin
        Row."Code" := 'F';
        Row.Insert();
        P += 'p';
        exit(Own + ',' + P);
    end;
}
