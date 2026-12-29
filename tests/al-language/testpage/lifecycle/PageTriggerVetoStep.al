// One call on one of the pages of PageTriggerVetoPages.al, named by a short code.
codeunit 81901 "PTA V4 Step"
{
    var
        CU0P: TestPage "PTA V4 CU0";
        CU1P: TestPage "PTA V4 CU1";
        LU0P: TestPage "PTA V4 LU0";
        LU1P: TestPage "PTA V4 LU1";
        CN0P: TestPage "PTA V4 CN0";
        CN1P: TestPage "PTA V4 CN1";
        LN0P: TestPage "PTA V4 LN0";
        LN1P: TestPage "PTA V4 LN1";
        CX0P: TestPage "PTA V4 CX0";
        CX1P: TestPage "PTA V4 CX1";
        LX0P: TestPage "PTA V4 LX0";
        LX1P: TestPage "PTA V4 LX1";
        PN0P: TestPage "PTA V4 PN0";
        PN1P: TestPage "PTA V4 PN1";
        PX0P: TestPage "PTA V4 PX0";
        PX1P: TestPage "PTA V4 PX1";
        S: Codeunit "PTA V4 State";
        Shape: Text;
        Op_: Text;

    procedure SetUp(NewShape: Text; NewOp: Text)
    begin
        Shape := NewShape;
        Op_ := NewOp;
    end;

    trigger OnRun()
    var
        Row: Record "PTA V4 Row";
    begin
        case Op_ of
            'T1', 'T2':
                begin
                    if Op_ = 'T1' then Row.Get(1) else Row.Get(2);
                    Row.Other := 'z';
                    Row.Modify();
                end;
            'md':
                RunIt(true);
            'pr':
                RunIt(false);
            else
                Dispatch(Op_);
        end;
    end;

    local procedure RunIt(Modal: Boolean)
    var
        N: Integer;
    begin
        case Shape of
            'CN0': N := Page::"PTA V4 CN0";
            'CN1': N := Page::"PTA V4 CN1";
            'LN0': N := Page::"PTA V4 LN0";
            'LN1': N := Page::"PTA V4 LN1";
            'CX0': N := Page::"PTA V4 CX0";
            'CX1': N := Page::"PTA V4 CX1";
            'LX0': N := Page::"PTA V4 LX0";
            'LX1': N := Page::"PTA V4 LX1";
            'PN0': N := Page::"PTA V4 PN0";
            'PN1': N := Page::"PTA V4 PN1";
            'PX0': N := Page::"PTA V4 PX0";
            'PX1': N := Page::"PTA V4 PX1";
        end;
        if Modal then
            Page.RunModal(N)
        else
            Page.Run(N);
    end;

    local procedure Dispatch(Op: Text)
    begin
        case Shape of
            'CU0': CU0(CU0P, Op);
            'CU1': CU1(CU1P, Op);
            'LU0': LU0(LU0P, Op);
            'LU1': LU1(LU1P, Op);
            'CN0': CN0(CN0P, Op);
            'CN1': CN1(CN1P, Op);
            'LN0': LN0(LN0P, Op);
            'LN1': LN1(LN1P, Op);
            'CX0': CX0(CX0P, Op);
            'CX1': CX1(CX1P, Op);
            'LX0': LX0(LX0P, Op);
            'LX1': LX1(LX1P, Op);
            'PN0': PN0(PN0P, Op);
            'PN1': PN1(PN1P, Op);
            'PX0': PX0(PX0P, Op);
            'PX1': PX1(PX1P, Op);
        end;
    end;

    local procedure Moved(Op: Text; Ok: Boolean)
    begin
        if not Ok then
            S.Out(Op + '=No');
    end;

    local procedure Shown(A: Text; B: Text; C: Text)
    begin
        S.Out('v=' + A + '/' + B + '/' + C);
    end;

    local procedure GoRow(var Row: Record "PTA V4 Row")
    begin
        Row.Get(3);
    end;

    procedure CU0(var T: TestPage "PTA V4 CU0"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'n': T.Name.SetValue('b');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure CU1(var T: TestPage "PTA V4 CU1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'n': T.Name.SetValue('b');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure LU0(var T: TestPage "PTA V4 LU0"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'n': T.Name.SetValue('b');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure LU1(var T: TestPage "PTA V4 LU1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'n': T.Name.SetValue('b');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure CN0(var T: TestPage "PTA V4 CN0"; Op: Text)
    var
        Row: Record "PTA V4 Row";
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'm': T.Name.SetValue('d'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'K': T.OK().Invoke(); 'X': Moved(Op, T.Next()); 'P': Moved(Op, T.Previous()); 'F': Moved(Op, T.First()); 'L': Moved(Op, T.Last());
            'G1': Moved(Op, T.GoToKey(1)); 'G2': Moved(Op, T.GoToKey(2)); 'G3': Moved(Op, T.GoToKey(3)); 'R3': begin GoRow(Row); Moved(Op, T.GoToRecord(Row)); end;
            'Q': T.Filter.SetFilter(Id, '<>99'); 'Z': T.Expand(true); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure LN0(var T: TestPage "PTA V4 LN0"; Op: Text)
    var
        Row: Record "PTA V4 Row";
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'm': T.Name.SetValue('d'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'K': T.OK().Invoke(); 'X': Moved(Op, T.Next()); 'P': Moved(Op, T.Previous()); 'F': Moved(Op, T.First()); 'L': Moved(Op, T.Last());
            'G1': Moved(Op, T.GoToKey(1)); 'G2': Moved(Op, T.GoToKey(2)); 'G3': Moved(Op, T.GoToKey(3)); 'R3': begin GoRow(Row); Moved(Op, T.GoToRecord(Row)); end;
            'Q': T.Filter.SetFilter(Id, '<>99'); 'Z': T.Expand(true); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure PN0(var T: TestPage "PTA V4 PN0"; Op: Text)
    var
        Row: Record "PTA V4 Row";
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.Lines.New(); 'k1': T.Lines.Id.SetValue(1); 'k2': T.Lines.Id.SetValue(2); 'n': T.Lines.Name.SetValue('b'); 'm': T.Lines.Name.SetValue('d'); 'S': T.Lines.Other.SetValue('c');
            'V': begin asserterror T.Lines.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Lines.Other.SetValue('bad'); 'E': begin asserterror T.Lines.Err.Invoke(); S.Err(Op); end;
            'A': T.Lines.Act.Invoke(); 'C': T.Close(); 'K': T.OK().Invoke(); 'h': T.Txt.SetValue('t'); 'a': T.Act.Invoke();
            'X': Moved(Op, T.Lines.Next()); 'P': Moved(Op, T.Lines.Previous()); 'F': Moved(Op, T.Lines.First()); 'L': Moved(Op, T.Lines.Last());
            'G1': Moved(Op, T.Lines.GoToKey(1)); 'G2': Moved(Op, T.Lines.GoToKey(2)); 'G3': Moved(Op, T.Lines.GoToKey(3)); 'R3': begin GoRow(Row); Moved(Op, T.Lines.GoToRecord(Row)); end;
            'Q': T.Lines.Filter.SetFilter(Id, '<>99'); 'Z': T.Lines.Expand(true); 'v': Shown(T.Lines.Id.Value, T.Lines.Name.Value, T.Lines.Other.Value);
        end;
    end;

    procedure CN1(var T: TestPage "PTA V4 CN1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure LN1(var T: TestPage "PTA V4 LN1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure CX0(var T: TestPage "PTA V4 CX0"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure CX1(var T: TestPage "PTA V4 CX1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure LX0(var T: TestPage "PTA V4 LX0"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure LX1(var T: TestPage "PTA V4 LX1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.New(); 'k1': T.Id.SetValue(1); 'k2': T.Id.SetValue(2); 'n': T.Name.SetValue('b'); 'S': T.Other.SetValue('c');
            'V': begin asserterror T.Other.SetValue('bad'); S.Err(Op); end; 'W': T.Other.SetValue('bad'); 'E': begin asserterror T.Err.Invoke(); S.Err(Op); end;
            'A': T.Act.Invoke(); 'C': T.Close(); 'X': Moved(Op, T.Next()); 'v': Shown(T.Id.Value, T.Name.Value, T.Other.Value);
        end;
    end;

    procedure PN1(var T: TestPage "PTA V4 PN1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.Lines.New(); 'k2': T.Lines.Id.SetValue(2); 'n': T.Lines.Name.SetValue('b'); 'S': T.Lines.Other.SetValue('c');
            'C': T.Close(); 'v': Shown(T.Lines.Id.Value, T.Lines.Name.Value, T.Lines.Other.Value);
        end;
    end;

    procedure PX0(var T: TestPage "PTA V4 PX0"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.Lines.New(); 'k2': T.Lines.Id.SetValue(2); 'n': T.Lines.Name.SetValue('b'); 'S': T.Lines.Other.SetValue('c');
            'C': T.Close(); 'v': Shown(T.Lines.Id.Value, T.Lines.Name.Value, T.Lines.Other.Value);
        end;
    end;

    procedure PX1(var T: TestPage "PTA V4 PX1"; Op: Text)
    begin
        case Op of
            'oe': T.OpenEdit(); 'on': T.OpenNew(); 'w': T.Lines.New(); 'k2': T.Lines.Id.SetValue(2); 'n': T.Lines.Name.SetValue('b'); 'S': T.Lines.Other.SetValue('c');
            'C': T.Close(); 'v': Shown(T.Lines.Id.Value, T.Lines.Name.Value, T.Lines.Other.Value);
        end;
    end;

    procedure RunCN0(var T: TestPage "PTA V4 CN0")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror CN0(T, Op); S.Err(Op); end else CN0(T, Op);
    end;

    procedure RunCN1(var T: TestPage "PTA V4 CN1")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror CN1(T, Op); S.Err(Op); end else CN1(T, Op);
    end;

    procedure RunLN0(var T: TestPage "PTA V4 LN0")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror LN0(T, Op); S.Err(Op); end else LN0(T, Op);
    end;

    procedure RunLN1(var T: TestPage "PTA V4 LN1")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror LN1(T, Op); S.Err(Op); end else LN1(T, Op);
    end;

    procedure RunCX0(var T: TestPage "PTA V4 CX0")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror CX0(T, Op); S.Err(Op); end else CX0(T, Op);
    end;

    procedure RunCX1(var T: TestPage "PTA V4 CX1")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror CX1(T, Op); S.Err(Op); end else CX1(T, Op);
    end;

    procedure RunLX0(var T: TestPage "PTA V4 LX0")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror LX0(T, Op); S.Err(Op); end else LX0(T, Op);
    end;

    procedure RunLX1(var T: TestPage "PTA V4 LX1")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror LX1(T, Op); S.Err(Op); end else LX1(T, Op);
    end;

    procedure RunPN0(var T: TestPage "PTA V4 PN0")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror PN0(T, Op); S.Err(Op); end else PN0(T, Op);
    end;

    procedure RunPN1(var T: TestPage "PTA V4 PN1")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror PN1(T, Op); S.Err(Op); end else PN1(T, Op);
    end;

    procedure RunPX0(var T: TestPage "PTA V4 PX0")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror PX0(T, Op); S.Err(Op); end else PX0(T, Op);
    end;

    procedure RunPX1(var T: TestPage "PTA V4 PX1")
    var
        Op: Text;
    begin
        foreach Op in S.HandlerOps() do
            if S.Caught(Op) then begin asserterror PX1(T, Op); S.Err(Op); end else PX1(T, Op);
    end;
}
