// Fixtures of ClearAllKindsRecTests.al. The page and report that use the log stand above the first codeunit.

page 94345 "CAK Rec Page"
{
    SourceTable = "CAK Row";

    layout
    {
        area(Content)
        {
            field(NoF; Rec."No.") { ApplicationArea = All; }
            field(AmountF; Rec.Amount) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DoIt)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "CAK Rec Log";
                begin
                    if Log.Mode() = 'own' then begin
                        Def.SetValue('Y');
                        Cur := Def;
                    end else
                        Cur := Log.Shared();
                    N := 7;
                    Log.Add('{before}' + Info());
                    ClearAll();
                    Log.Add('{after}' + Info());
                    Log.Add('{def}' + Def.State());
                    Log.Add('{cur}' + CurState());
                end;
            }
        }
    }

    var
        Def: Codeunit "CAK Handler";
        Cur: Interface "CAK IFace";
        N: Integer;

    procedure Position()
    begin
        Rec.Get('B');
        Rec.SetRange("No.", 'B');
        Rec.Amount := 5;
        N := 7;
    end;

    procedure Use(H: Interface "CAK IFace")
    begin
        Cur := H;
    end;

    procedure ShareOwn()
    begin
        Def.SetValue('Y');
        Cur := Def;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure Info(): Text
    begin
        exit(StrSubstNo('no=%1 amt=%2 f=%3 n=%4', Rec."No.", Rec.Amount, Rec.GetFilters(), N));
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;

    [TryFunction]
    local procedure TryCur(var S: Text)
    begin
        S := Cur.State();
    end;

    procedure CurState(): Text
    var
        S: Text;
    begin
        if TryCur(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;
}

report 94341 "CAK Rec Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "CAK Row")
        {
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "CAK Rec Log";
            begin
                Log.Add('{rec}' + Info());
                if (Log.Mode() = 'rec') and Log.First() then begin
                    Cur := Log.Shared();
                    ClearAll();
                    Log.Add('{recafter}' + Info());
                    Log.Add('{cur}' + CurState());
                end;
            end;

            trigger OnPostDataItem()
            var
                Log: Codeunit "CAK Rec Log";
            begin
                Log.Add('{postitem}' + Info());
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqF; ReqVal) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "CAK Rec Log";
    begin
        Log.Add('{pre}' + Info());
        if Log.Mode() = 'pre' then begin
            Cur := Log.Shared();
            ClearAll();
            Log.Add('{preafter}' + Info());
            Log.Add('{cur}' + CurState());
        end;
    end;

    var
        Def: Codeunit "CAK Handler";
        Cur: Interface "CAK IFace";
        ReqVal: Text;
        N: Integer;

    procedure Position()
    begin
        Row.Get('B');
        Row.SetRange("No.", 'B');
        Row.Amount := 5;
        ReqVal := 'set';
        N := 7;
    end;

    procedure Use(H: Interface "CAK IFace")
    begin
        Cur := H;
    end;

    procedure ShareOwn()
    begin
        Def.SetValue('Y');
        Cur := Def;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure Info(): Text
    begin
        exit(StrSubstNo('no=%1 amt=%2 f=%3 n=%4 q=%5', Row."No.", Row.Amount, Row.GetFilters(), N, ReqVal));
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;

    [TryFunction]
    local procedure TryCur(var S: Text)
    begin
        S := Cur.State();
    end;

    procedure CurState(): Text
    var
        S: Text;
    begin
        if TryCur(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;
}

codeunit 94353 "CAK Rec Log"
{
    SingleInstance = true;

    var
        Cur: Interface "CAK IFace";
        T: Text;
        M: Text;
        Seen: Integer;

    procedure Reset(NewMode: Text; H: Interface "CAK IFace")
    begin
        T := '';
        M := NewMode;
        Seen := 0;
        Cur := H;
    end;

    procedure Shared(): Interface "CAK IFace"
    begin
        exit(Cur);
    end;

    procedure Mode(): Text
    begin
        exit(M);
    end;

    procedure First(): Boolean
    begin
        Seen += 1;
        exit(Seen = 1);
    end;

    procedure Add(S: Text)
    begin
        T += ' ' + S;
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;
}
