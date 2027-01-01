// A header control's filter with CurrPage.Update(false) on a List: which row the page shows afterwards.
// In every case here it is the row the page stood on, else the next one, else the previous one, else none.
// The compared text is `row at open > row after each step > row after the action | trigger trace`; `0` = no row.
// TwoEnds*/SecondFilter*: "LT ORS Rows", rows 1 to 4 with Batch 1, 1, 3, 3.
// M_<first>_<move>_<second>: "LT ORS All", rows 1 to 8 with Batch = No.; first filter K (1..7, keeps row 1) or
// D (2..7); move N = Next, L = Last, G = GoToKey; second filter K keeps, N next, P previous, E empty.
// H_<triggers>_<n>: opened on row 1, GoToKey(4), then a filter that keeps (1), moves next (2), previous (3), empties (4);
// triggers All, G = OnAfterGetRecord, C = OnAfterGetCurrRecord, N = OnNewRecord alone, None.
// Not measured: OnOpenPage filter with a move, other page kinds, view mode, Previous and First.

codeunit 79902 "LT ORS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORS Log";

    local procedure Insert(Count: Integer; TwoBatches: Boolean)
    var
        Row: Record "LT ORS Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := I;
            Row.Batch := I;
            if TwoBatches then begin
                Row.Batch := 1;
                if I > 2 then
                    Row.Batch := 3;
            end;
            Row.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Check(Expected: Text; Shown: Text)
    begin
        Assert.AreEqual(Expected, Shown + '|' + Log.Get(), 'shown rows and triggers');
    end;

    local procedure Runner(First: Integer; Second: Integer; Expected: Text)
    var
        P: TestPage "LT ORS Rows";
        S: Text;
    begin
        Insert(4, true);
        P.OpenEdit();
        S := P.NoCtl.Value();
        P.SelCtl.SetValue(First);
        S += '>' + P.NoCtl.Value();
        if Second <> 0 then begin
            P.SelCtl.SetValue(Second);
            S += '>' + P.NoCtl.Value();
        end;
        P.Look.Invoke();
        S += '>' + P.NoCtl.Value();
        Check(Expected, S);
    end;

    local procedure Moved(First: Text; Move: Text; Second: Text; Expected: Text)
    var
        P: TestPage "LT ORS All";
        S: Text;
        At: Integer;
    begin
        Insert(8, false);
        P.OpenEdit();
        S := P.NoCtl.Value();
        if First = 'K' then
            Log.SetExpr('1..7')
        else
            Log.SetExpr('2..7');
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        case Move of
            'N':
                P.Next();
            'L':
                P.Last();
            'G':
                if First = 'K' then
                    P.GoToKey(4)
                else
                    P.GoToKey(5);
        end;
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        Evaluate(At, P.NoCtl.Value());
        case Second of
            'K':
                Log.SetExpr('1..8');
            'N':
                Log.SetExpr(StrSubstNo('1..%1|%2..8', At - 1, At + 1));
            'P':
                Log.SetExpr(StrSubstNo('1..%1', At - 1));
            'E':
                Log.SetExpr('0');
        end;
        P.SelCtl.SetValue(2);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        P.Look.Invoke();
        S += '>' + P.NoCtl.Value();
        Check(Expected, S);
    end;

    local procedure Filter(Outc: Integer): Text
    begin
        case Outc of
            1:
                exit('3..8');
            2:
                exit('1..3|5..8');
            3:
                exit('1..3');
        end;
        exit('0');
    end;

    local procedure GoAll(Outc: Integer; Expected: Text)
    var
        P: TestPage "LT ORS All";
        S: Text;
    begin
        Insert(8, false);
        P.OpenEdit();
        S := P.NoCtl.Value();
        Log.Add('|');
        P.GoToKey(4);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        Log.SetExpr(Filter(Outc));
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        P.Look.Invoke();
        S += '>' + P.NoCtl.Value();
        Check(Expected, S);
    end;

    local procedure GoG(Outc: Integer; Expected: Text)
    var
        P: TestPage "LT ORS Get";
        S: Text;
    begin
        Insert(8, false);
        P.OpenEdit();
        S := P.NoCtl.Value();
        Log.Add('|');
        P.GoToKey(4);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        Log.SetExpr(Filter(Outc));
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        P.Look.Invoke();
        S += '>' + P.NoCtl.Value();
        Check(Expected, S);
    end;

    local procedure GoC(Outc: Integer; Expected: Text)
    var
        P: TestPage "LT ORS Curr";
        S: Text;
    begin
        Insert(8, false);
        P.OpenEdit();
        S := P.NoCtl.Value();
        Log.Add('|');
        P.GoToKey(4);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        Log.SetExpr(Filter(Outc));
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        P.Look.Invoke();
        S += '>' + P.NoCtl.Value();
        Check(Expected, S);
    end;

    local procedure GoN(Outc: Integer; Expected: Text)
    var
        P: TestPage "LT ORS New";
        S: Text;
    begin
        Insert(8, false);
        P.OpenEdit();
        S := P.NoCtl.Value();
        Log.Add('|');
        P.GoToKey(4);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        Log.SetExpr(Filter(Outc));
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        P.Look.Invoke();
        S += '>' + P.NoCtl.Value();
        Check(Expected, S);
    end;

    local procedure GoNone(Outc: Integer; Expected: Text)
    var
        P: TestPage "LT ORS None";
        S: Text;
    begin
        Insert(8, false);
        P.OpenEdit();
        S := P.NoCtl.Value();
        Log.Add('|');
        P.GoToKey(4);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        Log.SetExpr(Filter(Outc));
        P.SelCtl.SetValue(1);
        S += '>' + P.NoCtl.Value();
        Log.Add('|');
        P.Look.Invoke();
        S += '>' + P.NoCtl.Value();
        Check(Expected, S);
    end;

    [Test]
    procedure TwoEndsDropped()
    begin
        Runner(4, 0, '1>3>3|O;R1;R2;R1;V1;v1;R3;R4;R3;R3;A3 Batch: 3..4;R3;R3;R4;R3;');
    end;

    [Test]
    procedure TwoEndsKept()
    begin
        Runner(5, 0, '1>1>1|O;R1;R2;R1;V1;v1;R1;R2;R1;R1;A1 Batch: 0..1;R1;R1;R2;R1;');
    end;

    [Test]
    procedure SecondFilterAfterAMove()
    begin
        Runner(3, 1, '1>3>2>2|O;R1;R2;R1;V1;v1;R3;R4;R3;V3;v3;R2;R1;R2;R2;A2 Batch: 1;R2;R2;R1;');
    end;

    [Test]
    procedure M_K_N_K()
    begin
        Moved('K', 'N', 'K', '1>1>2>2>2|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;|;V2;v2;R2;R3;R4;R5;R6;R7;R8;R2;R1;R2;R2;C2;|;R2;A2 Batch: 1..8;R2;R2;R3;R4;R5;R6;R7;R8;R2;R1;R2;R2;C2;');
    end;

    [Test]
    procedure M_K_N_N()
    begin
        Moved('K', 'N', 'N', '1>1>2>3>3|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;|;V2;v2;R3;R4;R5;R6;R7;R8;R3;R1;R3;R3;C3;|;R3;A3 Batch: 1..1|3..8;R3;R3;R4;R5;R6;R7;R8;R3;R1;R3;R3;C3;');
    end;

    [Test]
    procedure M_K_N_P()
    begin
        Moved('K', 'N', 'P', '1>1>2>1>1|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;|;V2;v2;R1;R1;C1;|;R1;A1 Batch: 1..1;R1;R1;R1;C1;');
    end;

    [Test]
    procedure M_K_N_E()
    begin
        Moved('K', 'N', 'E', '1>1>2>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;|;V2;v2;N0;C0;N0;C0;|;A0 Batch: 0;N0;C0;N0;C0;');
    end;

    [Test]
    procedure M_K_L_K()
    begin
        Moved('K', 'L', 'K', '1>1>7>7>7|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;N0;C0;R7;R7;C7;|;V7;v7;R7;R8;R7;R6;R5;R4;R3;R2;R1;R7;R7;C7;|;R7;A7 Batch: 1..8;R7;R7;R8;R7;R6;R5;R4;R3;R2;R1;R7;R7;C7;');
    end;

    [Test]
    procedure M_K_L_N()
    begin
        Moved('K', 'L', 'N', '1>1>7>8>8|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;N0;C0;R7;R7;C7;|;V7;v7;R8;R6;R5;R4;R3;R2;R1;R8;R8;C8;|;R8;A8 Batch: 1..6|8..8;R8;R8;R6;R5;R4;R3;R2;R1;R8;R8;C8;');
    end;

    [Test]
    procedure M_K_L_P()
    begin
        Moved('K', 'L', 'P', '1>1>7>6>6|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;N0;C0;R7;R7;C7;|;V7;v7;R6;R5;R4;R3;R2;R1;R6;R6;C6;|;R6;A6 Batch: 1..6;R6;R6;R5;R4;R3;R2;R1;R6;R6;C6;');
    end;

    [Test]
    procedure M_K_L_E()
    begin
        Moved('K', 'L', 'E', '1>1>7>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;N0;C0;R7;R7;C7;|;V7;v7;N0;C0;N0;C0;|;A0 Batch: 0;N0;C0;N0;C0;');
    end;

    [Test]
    procedure M_K_G_K()
    begin
        Moved('K', 'G', 'K', '1>1>4>4>4|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;R4;R5;R6;R7;R8;R4;R3;R2;R1;R4;R4;C4;|;R4;A4 Batch: 1..8;R4;R4;R5;R6;R7;R8;R4;R3;R2;R1;R4;R4;C4;');
    end;

    [Test]
    procedure M_K_G_N()
    begin
        Moved('K', 'G', 'N', '1>1>4>5>5|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;R5;R6;R7;R8;R5;R3;R2;R1;R5;R5;C5;|;R5;A5 Batch: 1..3|5..8;R5;R5;R6;R7;R8;R5;R3;R2;R1;R5;R5;C5;');
    end;

    [Test]
    procedure M_K_G_P()
    begin
        Moved('K', 'G', 'P', '1>1>4>3>3|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;R3;R2;R1;R3;R3;C3;|;R3;A3 Batch: 1..3;R3;R3;R2;R1;R3;R3;C3;');
    end;

    [Test]
    procedure M_K_G_E()
    begin
        Moved('K', 'G', 'E', '1>1>4>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R1;R2;R3;R4;R5;R6;R7;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;N0;C0;N0;C0;|;A0 Batch: 0;N0;C0;N0;C0;');
    end;

    [Test]
    procedure M_D_N_K()
    begin
        Moved('D', 'N', 'K', '1>2>3>3>3|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;|;V3;v3;R3;R4;R5;R6;R7;R8;R3;R2;R1;R3;R3;C3;|;R3;A3 Batch: 1..8;R3;R3;R4;R5;R6;R7;R8;R3;R2;R1;R3;R3;C3;');
    end;

    [Test]
    procedure M_D_N_N()
    begin
        Moved('D', 'N', 'N', '1>2>3>4>4|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;|;V3;v3;R4;R5;R6;R7;R8;R4;R2;R1;R4;R4;C4;|;R4;A4 Batch: 1..2|4..8;R4;R4;R5;R6;R7;R8;R4;R2;R1;R4;R4;C4;');
    end;

    [Test]
    procedure M_D_N_P()
    begin
        Moved('D', 'N', 'P', '1>2>3>2>2|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;|;V3;v3;R2;R1;R2;R2;C2;|;R2;A2 Batch: 1..2;R2;R2;R1;R2;R2;C2;');
    end;

    [Test]
    procedure M_D_N_E()
    begin
        Moved('D', 'N', 'E', '1>2>3>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;|;V3;v3;N0;C0;N0;C0;|;A0 Batch: 0;N0;C0;N0;C0;');
    end;

    [Test]
    procedure M_D_L_K()
    begin
        Moved('D', 'L', 'K', '1>2>7>7>7|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;N0;C0;R7;R7;C7;|;V7;v7;R7;R8;R7;R6;R5;R4;R3;R2;R1;R7;R7;C7;|;R7;A7 Batch: 1..8;R7;R7;R8;R7;R6;R5;R4;R3;R2;R1;R7;R7;C7;');
    end;

    [Test]
    procedure M_D_L_N()
    begin
        Moved('D', 'L', 'N', '1>2>7>8>8|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;N0;C0;R7;R7;C7;|;V7;v7;R8;R6;R5;R4;R3;R2;R1;R8;R8;C8;|;R8;A8 Batch: 1..6|8..8;R8;R8;R6;R5;R4;R3;R2;R1;R8;R8;C8;');
    end;

    [Test]
    procedure M_D_L_P()
    begin
        Moved('D', 'L', 'P', '1>2>7>6>6|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;N0;C0;R7;R7;C7;|;V7;v7;R6;R5;R4;R3;R2;R1;R6;R6;C6;|;R6;A6 Batch: 1..6;R6;R6;R5;R4;R3;R2;R1;R6;R6;C6;');
    end;

    [Test]
    procedure M_D_L_E()
    begin
        Moved('D', 'L', 'E', '1>2>7>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;N0;C0;R7;R7;C7;|;V7;v7;N0;C0;N0;C0;|;A0 Batch: 0;N0;C0;N0;C0;');
    end;

    [Test]
    procedure M_D_G_K()
    begin
        Moved('D', 'G', 'K', '1>2>5>5>5|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;R4;R4;C4;R5;R5;C5;|;V5;v5;R5;R6;R7;R8;R5;R4;R3;R2;R1;R5;R5;C5;|;R5;A5 Batch: 1..8;R5;R5;R6;R7;R8;R5;R4;R3;R2;R1;R5;R5;C5;');
    end;

    [Test]
    procedure M_D_G_N()
    begin
        Moved('D', 'G', 'N', '1>2>5>6>6|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;R4;R4;C4;R5;R5;C5;|;V5;v5;R6;R7;R8;R6;R4;R3;R2;R1;R6;R6;C6;|;R6;A6 Batch: 1..4|6..8;R6;R6;R7;R8;R6;R4;R3;R2;R1;R6;R6;C6;');
    end;

    [Test]
    procedure M_D_G_P()
    begin
        Moved('D', 'G', 'P', '1>2>5>4>4|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;R4;R4;C4;R5;R5;C5;|;V5;v5;R4;R3;R2;R1;R4;R4;C4;|;R4;A4 Batch: 1..4;R4;R4;R3;R2;R1;R4;R4;C4;');
    end;

    [Test]
    procedure M_D_G_E()
    begin
        Moved('D', 'G', 'E', '1>2>5>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;V1;v1;R2;R3;R4;R5;R6;R7;R2;R2;C2;|;R3;R3;C3;R4;R4;C4;R5;R5;C5;|;V5;v5;N0;C0;N0;C0;|;A0 Batch: 0;N0;C0;N0;C0;');
    end;

    [Test]
    procedure H_All_1()
    begin
        GoAll(1, '1>4>4>4|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;R4;R5;R6;R7;R8;R4;R3;R4;R4;C4;|;R4;A4 Batch: 3..8;R4;R4;R5;R6;R7;R8;R4;R3;R4;R4;C4;');
    end;

    [Test]
    procedure H_All_2()
    begin
        GoAll(2, '1>4>5>5|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;R5;R6;R7;R8;R5;R3;R2;R1;R5;R5;C5;|;R5;A5 Batch: 1..3|5..8;R5;R5;R6;R7;R8;R5;R3;R2;R1;R5;R5;C5;');
    end;

    [Test]
    procedure H_All_3()
    begin
        GoAll(3, '1>4>3>3|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;R3;R2;R1;R3;R3;C3;|;R3;A3 Batch: 1..3;R3;R3;R2;R1;R3;R3;C3;');
    end;

    [Test]
    procedure H_All_4()
    begin
        GoAll(4, '1>4>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;R1;C1;|;R2;R2;C2;R3;R3;C3;R4;R4;C4;|;V4;v4;N0;C0;N0;C0;|;A0 Batch: 0;N0;C0;N0;C0;');
    end;

    [Test]
    procedure H_G_1()
    begin
        GoG(1, '1>4>4>4|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;|;|;R4;V4;v4;R4;R5;R6;R7;R8;R4;R3;|;R4;R4;A4 Batch: 3..8;R4;R4;R5;R6;R7;R8;R4;R3;');
    end;

    [Test]
    procedure H_G_2()
    begin
        GoG(2, '1>4>5>5|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;|;|;R4;V4;v4;R5;R6;R7;R8;R5;R3;R2;R1;|;R5;R5;A5 Batch: 1..3|5..8;R5;R5;R6;R7;R8;R5;R3;R2;R1;');
    end;

    [Test]
    procedure H_G_3()
    begin
        GoG(3, '1>4>3>3|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;|;|;R4;V4;v4;R3;R2;R1;|;R3;R3;A3 Batch: 1..3;R3;R3;R2;R1;');
    end;

    [Test]
    procedure H_G_4()
    begin
        GoG(4, '1>4>0>0|O;R1;R2;R3;R4;R5;R6;R7;R8;R1;|;|;R4;V4;v4;|;A0 Batch: 0;');
    end;

    [Test]
    procedure H_C_1()
    begin
        GoC(1, '1>4>4>4|O;C1;|;C2;C3;C4;|;V4;v4;C4;|;A4 Batch: 3..8;C4;');
    end;

    [Test]
    procedure H_C_2()
    begin
        GoC(2, '1>4>5>5|O;C1;|;C2;C3;C4;|;V4;v4;C5;|;A5 Batch: 1..3|5..8;C5;');
    end;

    [Test]
    procedure H_C_3()
    begin
        GoC(3, '1>4>3>3|O;C1;|;C2;C3;C4;|;V4;v4;C3;|;A3 Batch: 1..3;C3;');
    end;

    [Test]
    procedure H_C_4()
    begin
        GoC(4, '1>4>0>0|O;C1;|;C2;C3;C4;|;V4;v4;C0;C0;|;A0 Batch: 0;C0;C0;');
    end;

    [Test]
    procedure H_N_1()
    begin
        GoN(1, '1>4>4>4|O;|;|;V4;v4;|;A4 Batch: 3..8;');
    end;

    [Test]
    procedure H_N_2()
    begin
        GoN(2, '1>4>5>5|O;|;|;V4;v4;|;A5 Batch: 1..3|5..8;');
    end;

    [Test]
    procedure H_N_3()
    begin
        GoN(3, '1>4>3>3|O;|;|;V4;v4;|;A3 Batch: 1..3;');
    end;

    [Test]
    procedure H_N_4()
    begin
        GoN(4, '1>4>0>0|O;|;|;V4;v4;N0;N0;|;A0 Batch: 0;N0;N0;');
    end;

    [Test]
    procedure H_None_1()
    begin
        GoNone(1, '1>4>4>4|O;|;|;V4;v4;|;A4 Batch: 3..8;');
    end;

    [Test]
    procedure H_None_2()
    begin
        GoNone(2, '1>4>5>5|O;|;|;V4;v4;|;A5 Batch: 1..3|5..8;');
    end;

    [Test]
    procedure H_None_3()
    begin
        GoNone(3, '1>4>3>3|O;|;|;V4;v4;|;A3 Batch: 1..3;');
    end;

    [Test]
    procedure H_None_4()
    begin
        GoNone(4, '1>4>0>0|O;|;|;V4;v4;|;A0 Batch: 0;');
    end;
}
