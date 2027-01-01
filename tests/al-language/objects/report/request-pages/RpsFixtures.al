// Fixtures of the "RPS" tests: reports whose requestpage has a SourceTable. One log codeunit per test codeunit.

table 83170 "RPS Row"
{
    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Descr; Text[50]) { }
        field(3; Amount; Integer) { }
    }
    keys
    {
        key(PK; Code) { }
    }
}

table 83171 "RPS Data"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; No) { }
    }
}

codeunit 83170 "RPS Log A"
{
    SingleInstance = true;

    var
        Txt: Text;
        Rows: Integer;
        Ans: Integer;
        SetMode: Integer;
        EndMode: Integer;
        FilterMode: Integer;
        Queries: Integer;

    procedure Reset(NewRows: Integer; NewAns: Integer; NewSet: Integer; NewEnd: Integer; NewFilter: Integer)
    begin
        Txt := '';
        Rows := NewRows;
        Ans := NewAns;
        SetMode := NewSet;
        EndMode := NewEnd;
        FilterMode := NewFilter;
        Queries := 0;
    end;

    procedure Add(Line: Text)
    begin
        Txt += Line + ';';
    end;

    procedure Joined(): Text
    begin
        exit(Txt);
    end;

    procedure SetKind(): Integer
    begin
        exit(SetMode);
    end;

    procedure EndKind(): Integer
    begin
        exit(EndMode);
    end;

    local procedure State(var R: Record "RPS Row"; V: Text): Text
    var
        Stored: Record "RPS Row";
    begin
        exit(R.Code + '/' + R.Descr + '/' + V + '/n' + Format(R.Count()) + '/db' + Format(Stored.Count()));
    end;

    procedure Open(var R: Record "RPS Row"; var V: Text)
    var
        I: Integer;
    begin
        V := 'v1';
        if R.IsTemporary() then begin
            for I := 1 to Rows do begin
                R.Init();
                R.Code := CopyStr('ABC', I, 1);
                R.Descr := 'd' + Format(I);
                R.Amount := I;
                R.Insert();
            end;
            if R.FindFirst() then;
        end;
        case FilterMode of
            1:
                R.SetFilter(Amount, '2|3');
            2:
                R.SetRange(Amount, 99);
            3:
                begin
                    if R.Get('B') then
                        R.Mark(true);
                    R.MarkedOnly(true);
                end;
        end;
        if FilterMode <> 0 then
            if R.FindFirst() then;
        Add('o');
    end;

    procedure Query(var R: Record "RPS Row"; V: Text; A: Action): Boolean
    begin
        Queries += 1;
        Add('q' + Format(A) + ' ' + State(R, V));
        case Ans of
            1:
                exit(true);
            2:
                exit(false);
            3:
                Error('boom');
            4:
                exit(Queries > 1);
            5, 6:
                begin
                    if R.Count() > 0 then begin
                        R.Amount += 10;
                        if R.Modify() then
                            Add('mod');
                    end;
                    exit(Ans = 6);
                end;
        end;
        exit(true);
    end;

    procedure Close(var R: Record "RPS Row"; V: Text)
    begin
        Add('c ' + State(R, V));
    end;

    procedure Pre(var R: Record "RPS Row"; V: Text)
    begin
        Add('RUN ' + State(R, V) + '/a' + Format(R.Amount));
    end;
}

codeunit 83171 "RPS Log B"
{
    SingleInstance = true;

    var
        Txt: Text;
        Rows: Integer;
        Ans: Integer;
        SetMode: Integer;
        EndMode: Integer;
        Queries: Integer;

    procedure Reset(NewRows: Integer; NewAns: Integer; NewSet: Integer; NewEnd: Integer)
    begin
        Txt := '';
        Rows := NewRows;
        Ans := NewAns;
        SetMode := NewSet;
        EndMode := NewEnd;
        Queries := 0;
    end;

    procedure Add(Line: Text)
    begin
        Txt += Line + ';';
    end;

    procedure Joined(): Text
    begin
        exit(Txt);
    end;

    procedure SetKind(): Integer
    begin
        exit(SetMode);
    end;

    procedure EndKind(): Integer
    begin
        exit(EndMode);
    end;

    local procedure State(var R: Record "RPS Row"; V: Text) T: Text
    var
        C: Record "RPS Row" temporary;
        D: Record "RPS Row";
    begin
        T := R.Code + '/' + R.Descr + '/' + Format(R.Amount) + '/' + V + ' [';
        if R.IsTemporary() then begin
            C.Copy(R, true);
            if C.FindSet() then
                repeat
                    T += C.Code + ':' + C.Descr + ':' + Format(C.Amount) + ',';
                until C.Next() = 0;
        end else
            if D.FindSet() then
                repeat
                    T += D.Code + ':' + D.Descr + ':' + Format(D.Amount) + ',';
                until D.Next() = 0;
        T += ']';
    end;

    procedure Open(var R: Record "RPS Row"; var V: Text)
    var
        I: Integer;
    begin
        V := 'v1';
        if R.IsTemporary() then begin
            for I := 1 to Rows do begin
                R.Init();
                R.Code := CopyStr('ABC', I, 1);
                R.Descr := 'd' + Format(I);
                R.Amount := I;
                R.Insert();
            end;
            if R.FindFirst() then;
        end;
    end;

    procedure Query(var R: Record "RPS Row"; V: Text; A: Action): Boolean
    begin
        Queries += 1;
        Add('q' + Format(A) + ' ' + State(R, V));
        case Ans of
            2:
                exit(false);
            3:
                Error('boom');
            4:
                exit(Queries > 1);
            5, 6:
                begin
                    R.Amount += 10;
                    if R.Modify() then
                        Add('mod');
                    exit(Ans = 6);
                end;
        end;
        exit(true);
    end;

    procedure Close(var R: Record "RPS Row"; V: Text)
    begin
        Add('c ' + State(R, V));
    end;

    procedure Pre(var R: Record "RPS Row"; V: Text)
    begin
        Add('RUN ' + State(R, V));
    end;
}

codeunit 83172 "RPS Log E"
{
    SingleInstance = true;

    var
        Txt: Text;
        Ans: Integer;
        EndMode: Integer;
        Before: Integer;
        Queries: Integer;

    procedure Reset(NewAns: Integer; NewEnd: Integer; NewBefore: Integer)
    begin
        Txt := '';
        Ans := NewAns;
        EndMode := NewEnd;
        Before := NewBefore;
        Queries := 0;
    end;

    procedure Add(Line: Text)
    begin
        Txt += Line + ';';
    end;

    procedure Joined(): Text
    begin
        exit(Txt);
    end;

    procedure EndKind(): Integer
    begin
        exit(EndMode);
    end;

    procedure BeforeKind(): Integer
    begin
        exit(Before);
    end;

    procedure AnswerKind(): Integer
    begin
        exit(Ans);
    end;

    procedure Lec(Where: Text)
    begin
        Add(Where + ' ' + GetLastErrorCode() + '|' + CopyStr(GetLastErrorText(), 1, 80));
    end;

    procedure Open(var R: Record "RPS Row")
    begin
        if R.IsTemporary() then begin
            R.Init();
            R.Code := 'A';
            R.Descr := 'd1';
            R.Amount := 1;
            R.Insert();
            if R.FindFirst() then;
        end;
    end;

    procedure Query(A: Action): Boolean
    begin
        Queries += 1;
        Add('q' + Format(A));
        case Ans of
            2:
                exit(false);
            3:
                Error('boom');
            4:
                exit(Queries > 1);
        end;
        exit(true);
    end;
}

report 83170 "RPS TQ"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
                field(AmountCtl; Rec.Amount) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83171 "RPS TN"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
                field(AmountCtl; Rec.Amount) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83172 "RPS SQ"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
                field(AmountCtl; Rec.Amount) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83173 "RPS SN"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
                field(AmountCtl; Rec.Amount) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83174 "RPS DQ"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Item; "RPS Data")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('item ' + Item.GetFilters());
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83175 "RPS DN"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Item; "RPS Data")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('item ' + Item.GetFilters());
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83176 "RPS VQ"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;
        SourceTableView = where(Amount = filter(2 | 3));

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83177 "RPS VS"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableView = where(Amount = filter(2 | 3));

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83178 "RPS AT"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnAfterGetCurrRecord()
        begin
            Log.Add('agc ' + Rec.Code);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83179 "RPS AS"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnAfterGetCurrRecord()
        begin
            Log.Add('agc ' + Rec.Code);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
}

report 83180 "RPS TY"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(BlCtl; Bl) { }
                field(InCtl; Int) { }
                field(DtCtl; Dt) { }
                field(DcCtl; Dc) { }
                field(TmCtl; Tm) { }
                field(CdCtl; Cd) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
            Bl := true;
            Int := 7;
            Dt := 20260102D;
            Dc := 1.5;
            Tm := 010203T;
            Cd := 'OPEN';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
        Log.Add('types ' + Format(Bl, 0, 9) + ' ' + Format(Int) + ' ' + Format(Dt, 0, 9) + ' ' + Format(Dc, 0, 9) + ' ' + Format(Tm, 0, 9) + ' ' + Cd);
    end;

    var
        Log: Codeunit "RPS Log A";
        G: Text;
        Bl: Boolean;
        Int: Integer;
        Dt: Date;
        Dc: Decimal;
        Tm: Time;
        Cd: Code[10];
}

report 83181 "RPS Typed Temp"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log B";
        G: Text;
}

report 83182 "RPS Typed Stored"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";

        layout
        {
            area(Content)
            {
                field(VarCtl; V) { }
                field(GCtl; G) { }
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        var
            V: Text;

        trigger OnOpenPage()
        begin
            Log.Open(Rec, V);
            G := V;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, V, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, V);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log B";
        G: Text;
}

// No variable of the requestpage section: the review's HIGH 1.

report 83183 "RPS Typed NoVar"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(GCtl; G) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Open(Rec, G);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, G, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec, G);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Pre(Rec, G);
    end;

    var
        Log: Codeunit "RPS Log B";
        G: Text;
}

report 83184 "RPS Lec Temp"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(DescrCtl; Rec.Descr) { }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Open(Rec);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Add('c');
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "RPS Log E";
}

report 83185 "RPS Lec Stored"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RPS Row";

        layout
        {
            area(Content)
            {
                field(DescrCtl; Rec.Descr) { }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Open(Rec);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Add('c');
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "RPS Log E";
}
