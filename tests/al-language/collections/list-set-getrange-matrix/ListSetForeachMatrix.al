// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-set-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10206, runner pull request 10209. Readings are identical on 27.5, 28.5 and 29.0.
// Facts: List.Set (statement, with OldValue, and both with the Boolean result used) on a List of [Integer] and of [Text] with 1, 2 and 4 items,
//        outside a foreach, inside a foreach over the same list and inside a foreach over another list, at index -1, 0, 1, 2, Count, Count+1 and Count+3.
//        An index out of range does not stop the loop: the statement forms raise ArgumentOutOfRange (caught in a try function here), the result forms
//        return false with the same last error, OldValue and the list stay unchanged, and every iteration runs. A write in range (Set at 1..Count) inside
//        a foreach over the same list is done, and the foreach raises AL:InvalidOperation (Collection was modified) at the next step, after the
//        first iteration, also for a list of one item. Over another list an in-range write raises nothing. Integer and Text read the same.
//        Trace letters: o = statement ran, T/F = result, X = raised, E<n> = error number listed in the 'errors' observation.
// BC versions: 27, 28, 29

codeunit 77790 "LT Coll Set Foreach"
{
    Subtype = Test;

    var
        Errs: List of [Text];
        Trace: Text;
        Iter: Integer;
        Res: Boolean;
        OldI: Integer;
        OldT: Text;

    local procedure Tag(): Text
    var
        S: Text;
        I: Integer;
    begin
        S := GetLastErrorCode() + ': ' + GetLastErrorText();
        I := Errs.IndexOf(S);
        if I = 0 then begin
            Errs.Add(S);
            I := Errs.Count();
        end;
        exit('E' + Format(I));
    end;

    local procedure ErrList(): Text
    var
        I: Integer;
        S: Text;
    begin
        for I := 1 to Errs.Count() do
            S += 'E' + Format(I) + '=' + Errs.Get(I) + ' | ';
        exit(S);
    end;

    local procedure FillI(var L: List of [Integer]; n: Integer)
    var
        i: Integer;
    begin
        Clear(L);
        for i := 1 to n do
            L.Add(i * 10);
    end;

    local procedure JoinI(L: List of [Integer]): Text
    var
        v: Integer;
        s: Text;
    begin
        foreach v in L do
            s += Format(v) + ',';
        exit(s);
    end;

    [TryFunction]
    local procedure TryStepI(var L: List of [Integer]; Form: Integer; Idx: Integer)
    begin
        case Form of
            1:
                L.Set(Idx, 99);
            2:
                L.Set(Idx, 99, OldI);
            3:
                Res := L.Set(Idx, 99, OldI);
            4:
                Res := L.Set(Idx, 99);
        end;
    end;

    local procedure StepI(var L: List of [Integer]; Form: Integer; Idx: Integer)
    var
        ok: Boolean;
    begin
        Res := true;
        ClearLastError();
        ok := TryStepI(L, Form, Idx);
        if not ok then
            Trace += 'X' + Tag() + ';'
        else
            if Form < 3 then
                Trace += 'o;'
            else
                if Res then
                    Trace += 'T;'
                else
                    Trace += 'F' + Tag() + ';';
    end;

    [TryFunction]
    local procedure TryRunI(var L: List of [Integer]; var B: List of [Integer]; Mode: Integer; Form: Integer; Idx: Integer)
    var
        x: Integer;
    begin
        case Mode of
            0:
                begin
                    Iter += 1;
                    StepI(L, Form, Idx);
                end;
            1:
                foreach x in L do begin
                    Iter += 1;
                    StepI(L, Form, Idx);
                end;
            2:
                foreach x in B do begin
                    Iter += 1;
                    StepI(L, Form, Idx);
                end;
        end;
    end;

    local procedure CellI(n: Integer; Mode: Integer; Form: Integer; Idx: Integer): Text
    var
        L: List of [Integer];
        B: List of [Integer];
        ok: Boolean;
        Outer: Text;
    begin
        FillI(L, n);
        FillI(B, n);
        Iter := 0;
        Trace := '';
        OldI := -1;
        ClearLastError();
        ok := TryRunI(L, B, Mode, Form, Idx);
        if ok then
            Outer := 'ok'
        else
            Outer := Tag();
        exit(StrSubstNo('it=%1 %2 L=%3 old=%4 out=%5', Iter, Trace, JoinI(L), Format(OldI), Outer));
    end;

    local procedure FillT(var L: List of [Text]; n: Integer)
    var
        i: Integer;
    begin
        Clear(L);
        for i := 1 to n do
            L.Add('v' + Format(i));
    end;

    local procedure JoinT(L: List of [Text]): Text
    var
        v: Text;
        s: Text;
    begin
        foreach v in L do
            s += Format(v) + ',';
        exit(s);
    end;

    [TryFunction]
    local procedure TryStepT(var L: List of [Text]; Form: Integer; Idx: Integer)
    begin
        case Form of
            1:
                L.Set(Idx, 'new');
            2:
                L.Set(Idx, 'new', OldT);
            3:
                Res := L.Set(Idx, 'new', OldT);
            4:
                Res := L.Set(Idx, 'new');
        end;
    end;

    local procedure StepT(var L: List of [Text]; Form: Integer; Idx: Integer)
    var
        ok: Boolean;
    begin
        Res := true;
        ClearLastError();
        ok := TryStepT(L, Form, Idx);
        if not ok then
            Trace += 'X' + Tag() + ';'
        else
            if Form < 3 then
                Trace += 'o;'
            else
                if Res then
                    Trace += 'T;'
                else
                    Trace += 'F' + Tag() + ';';
    end;

    [TryFunction]
    local procedure TryRunT(var L: List of [Text]; var B: List of [Text]; Mode: Integer; Form: Integer; Idx: Integer)
    var
        x: Text;
    begin
        case Mode of
            0:
                begin
                    Iter += 1;
                    StepT(L, Form, Idx);
                end;
            1:
                foreach x in L do begin
                    Iter += 1;
                    StepT(L, Form, Idx);
                end;
            2:
                foreach x in B do begin
                    Iter += 1;
                    StepT(L, Form, Idx);
                end;
        end;
    end;

    local procedure CellT(n: Integer; Mode: Integer; Form: Integer; Idx: Integer): Text
    var
        L: List of [Text];
        B: List of [Text];
        ok: Boolean;
        Outer: Text;
    begin
        FillT(L, n);
        FillT(B, n);
        Iter := 0;
        Trace := '';
        OldT := 'keep';
        ClearLastError();
        ok := TryRunT(L, B, Mode, Form, Idx);
        if ok then
            Outer := 'ok'
        else
            Outer := Tag();
        exit(StrSubstNo('it=%1 %2 L=%3 old=%4 out=%5', Iter, Trace, JoinT(L), Format(OldT), Outer));
    end;

    [Test]
    procedure ListSet_Integer_N1_Outside()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(1, 0, 1, -1));
        O.Observe('f1 i0', CellI(1, 0, 1, 0));
        O.Observe('f1 i1', CellI(1, 0, 1, 1));
        O.Observe('f1 i2', CellI(1, 0, 1, 2));
        O.Observe('f1 i4', CellI(1, 0, 1, 4));
        O.Observe('f2 i-1', CellI(1, 0, 2, -1));
        O.Observe('f2 i0', CellI(1, 0, 2, 0));
        O.Observe('f2 i1', CellI(1, 0, 2, 1));
        O.Observe('f2 i2', CellI(1, 0, 2, 2));
        O.Observe('f2 i4', CellI(1, 0, 2, 4));
        O.Observe('f3 i-1', CellI(1, 0, 3, -1));
        O.Observe('f3 i0', CellI(1, 0, 3, 0));
        O.Observe('f3 i1', CellI(1, 0, 3, 1));
        O.Observe('f3 i2', CellI(1, 0, 3, 2));
        O.Observe('f3 i4', CellI(1, 0, 3, 4));
        O.Observe('f4 i-1', CellI(1, 0, 4, -1));
        O.Observe('f4 i0', CellI(1, 0, 4, 0));
        O.Observe('f4 i1', CellI(1, 0, 4, 1));
        O.Observe('f4 i2', CellI(1, 0, 4, 2));
        O.Observe('f4 i4', CellI(1, 0, 4, 4));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i1', 'it=1 o; L=99, old=-1 out=ok');
        O.Expect('f1 i2', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i4', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i1', 'it=1 o; L=99, old=10 out=ok');
        O.Expect('f2 i2', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i4', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i1', 'it=1 T; L=99, old=10 out=ok');
        O.Expect('f3 i2', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i4', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i1', 'it=1 T; L=99, old=-1 out=ok');
        O.Expect('f4 i2', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i4', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N1_SameList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(1, 1, 1, -1));
        O.Observe('f1 i0', CellI(1, 1, 1, 0));
        O.Observe('f1 i1', CellI(1, 1, 1, 1));
        O.Observe('f1 i2', CellI(1, 1, 1, 2));
        O.Observe('f1 i4', CellI(1, 1, 1, 4));
        O.Observe('f2 i-1', CellI(1, 1, 2, -1));
        O.Observe('f2 i0', CellI(1, 1, 2, 0));
        O.Observe('f2 i1', CellI(1, 1, 2, 1));
        O.Observe('f2 i2', CellI(1, 1, 2, 2));
        O.Observe('f2 i4', CellI(1, 1, 2, 4));
        O.Observe('f3 i-1', CellI(1, 1, 3, -1));
        O.Observe('f3 i0', CellI(1, 1, 3, 0));
        O.Observe('f3 i1', CellI(1, 1, 3, 1));
        O.Observe('f3 i2', CellI(1, 1, 3, 2));
        O.Observe('f3 i4', CellI(1, 1, 3, 4));
        O.Observe('f4 i-1', CellI(1, 1, 4, -1));
        O.Observe('f4 i0', CellI(1, 1, 4, 0));
        O.Observe('f4 i1', CellI(1, 1, 4, 1));
        O.Observe('f4 i2', CellI(1, 1, 4, 2));
        O.Observe('f4 i4', CellI(1, 1, 4, 4));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i1', 'it=1 o; L=99, old=-1 out=E2');
        O.Expect('f1 i2', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i4', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i1', 'it=1 o; L=99, old=10 out=E2');
        O.Expect('f2 i2', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i4', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i1', 'it=1 T; L=99, old=10 out=E2');
        O.Expect('f3 i2', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i4', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i1', 'it=1 T; L=99, old=-1 out=E2');
        O.Expect('f4 i2', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i4', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=AL:InvalidOperation: Collection was modified; enumeration operation may not execute. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N1_OtherList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(1, 2, 1, -1));
        O.Observe('f1 i0', CellI(1, 2, 1, 0));
        O.Observe('f1 i1', CellI(1, 2, 1, 1));
        O.Observe('f1 i2', CellI(1, 2, 1, 2));
        O.Observe('f1 i4', CellI(1, 2, 1, 4));
        O.Observe('f2 i-1', CellI(1, 2, 2, -1));
        O.Observe('f2 i0', CellI(1, 2, 2, 0));
        O.Observe('f2 i1', CellI(1, 2, 2, 1));
        O.Observe('f2 i2', CellI(1, 2, 2, 2));
        O.Observe('f2 i4', CellI(1, 2, 2, 4));
        O.Observe('f3 i-1', CellI(1, 2, 3, -1));
        O.Observe('f3 i0', CellI(1, 2, 3, 0));
        O.Observe('f3 i1', CellI(1, 2, 3, 1));
        O.Observe('f3 i2', CellI(1, 2, 3, 2));
        O.Observe('f3 i4', CellI(1, 2, 3, 4));
        O.Observe('f4 i-1', CellI(1, 2, 4, -1));
        O.Observe('f4 i0', CellI(1, 2, 4, 0));
        O.Observe('f4 i1', CellI(1, 2, 4, 1));
        O.Observe('f4 i2', CellI(1, 2, 4, 2));
        O.Observe('f4 i4', CellI(1, 2, 4, 4));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i1', 'it=1 o; L=99, old=-1 out=ok');
        O.Expect('f1 i2', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f1 i4', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i1', 'it=1 o; L=99, old=10 out=ok');
        O.Expect('f2 i2', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f2 i4', 'it=1 XE1; L=10, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i1', 'it=1 T; L=99, old=10 out=ok');
        O.Expect('f3 i2', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f3 i4', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i1', 'it=1 T; L=99, old=-1 out=ok');
        O.Expect('f4 i2', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('f4 i4', 'it=1 FE1; L=10, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N2_Outside()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(2, 0, 1, -1));
        O.Observe('f1 i0', CellI(2, 0, 1, 0));
        O.Observe('f1 i1', CellI(2, 0, 1, 1));
        O.Observe('f1 i2', CellI(2, 0, 1, 2));
        O.Observe('f1 i3', CellI(2, 0, 1, 3));
        O.Observe('f1 i5', CellI(2, 0, 1, 5));
        O.Observe('f2 i-1', CellI(2, 0, 2, -1));
        O.Observe('f2 i0', CellI(2, 0, 2, 0));
        O.Observe('f2 i1', CellI(2, 0, 2, 1));
        O.Observe('f2 i2', CellI(2, 0, 2, 2));
        O.Observe('f2 i3', CellI(2, 0, 2, 3));
        O.Observe('f2 i5', CellI(2, 0, 2, 5));
        O.Observe('f3 i-1', CellI(2, 0, 3, -1));
        O.Observe('f3 i0', CellI(2, 0, 3, 0));
        O.Observe('f3 i1', CellI(2, 0, 3, 1));
        O.Observe('f3 i2', CellI(2, 0, 3, 2));
        O.Observe('f3 i3', CellI(2, 0, 3, 3));
        O.Observe('f3 i5', CellI(2, 0, 3, 5));
        O.Observe('f4 i-1', CellI(2, 0, 4, -1));
        O.Observe('f4 i0', CellI(2, 0, 4, 0));
        O.Observe('f4 i1', CellI(2, 0, 4, 1));
        O.Observe('f4 i2', CellI(2, 0, 4, 2));
        O.Observe('f4 i3', CellI(2, 0, 4, 3));
        O.Observe('f4 i5', CellI(2, 0, 4, 5));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i1', 'it=1 o; L=99,20, old=-1 out=ok');
        O.Expect('f1 i2', 'it=1 o; L=10,99, old=-1 out=ok');
        O.Expect('f1 i3', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i5', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i1', 'it=1 o; L=99,20, old=10 out=ok');
        O.Expect('f2 i2', 'it=1 o; L=10,99, old=20 out=ok');
        O.Expect('f2 i3', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i5', 'it=1 XE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i1', 'it=1 T; L=99,20, old=10 out=ok');
        O.Expect('f3 i2', 'it=1 T; L=10,99, old=20 out=ok');
        O.Expect('f3 i3', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i5', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i1', 'it=1 T; L=99,20, old=-1 out=ok');
        O.Expect('f4 i2', 'it=1 T; L=10,99, old=-1 out=ok');
        O.Expect('f4 i3', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i5', 'it=1 FE1; L=10,20, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N2_SameList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(2, 1, 1, -1));
        O.Observe('f1 i0', CellI(2, 1, 1, 0));
        O.Observe('f1 i1', CellI(2, 1, 1, 1));
        O.Observe('f1 i2', CellI(2, 1, 1, 2));
        O.Observe('f1 i3', CellI(2, 1, 1, 3));
        O.Observe('f1 i5', CellI(2, 1, 1, 5));
        O.Observe('f2 i-1', CellI(2, 1, 2, -1));
        O.Observe('f2 i0', CellI(2, 1, 2, 0));
        O.Observe('f2 i1', CellI(2, 1, 2, 1));
        O.Observe('f2 i2', CellI(2, 1, 2, 2));
        O.Observe('f2 i3', CellI(2, 1, 2, 3));
        O.Observe('f2 i5', CellI(2, 1, 2, 5));
        O.Observe('f3 i-1', CellI(2, 1, 3, -1));
        O.Observe('f3 i0', CellI(2, 1, 3, 0));
        O.Observe('f3 i1', CellI(2, 1, 3, 1));
        O.Observe('f3 i2', CellI(2, 1, 3, 2));
        O.Observe('f3 i3', CellI(2, 1, 3, 3));
        O.Observe('f3 i5', CellI(2, 1, 3, 5));
        O.Observe('f4 i-1', CellI(2, 1, 4, -1));
        O.Observe('f4 i0', CellI(2, 1, 4, 0));
        O.Observe('f4 i1', CellI(2, 1, 4, 1));
        O.Observe('f4 i2', CellI(2, 1, 4, 2));
        O.Observe('f4 i3', CellI(2, 1, 4, 3));
        O.Observe('f4 i5', CellI(2, 1, 4, 5));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i0', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i1', 'it=1 o; L=99,20, old=-1 out=E2');
        O.Expect('f1 i2', 'it=1 o; L=10,99, old=-1 out=E2');
        O.Expect('f1 i3', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i5', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i0', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i1', 'it=1 o; L=99,20, old=10 out=E2');
        O.Expect('f2 i2', 'it=1 o; L=10,99, old=20 out=E2');
        O.Expect('f2 i3', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i5', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i0', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i1', 'it=1 T; L=99,20, old=10 out=E2');
        O.Expect('f3 i2', 'it=1 T; L=10,99, old=20 out=E2');
        O.Expect('f3 i3', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i5', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i0', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i1', 'it=1 T; L=99,20, old=-1 out=E2');
        O.Expect('f4 i2', 'it=1 T; L=10,99, old=-1 out=E2');
        O.Expect('f4 i3', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i5', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=AL:InvalidOperation: Collection was modified; enumeration operation may not execute. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N2_OtherList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(2, 2, 1, -1));
        O.Observe('f1 i0', CellI(2, 2, 1, 0));
        O.Observe('f1 i1', CellI(2, 2, 1, 1));
        O.Observe('f1 i2', CellI(2, 2, 1, 2));
        O.Observe('f1 i3', CellI(2, 2, 1, 3));
        O.Observe('f1 i5', CellI(2, 2, 1, 5));
        O.Observe('f2 i-1', CellI(2, 2, 2, -1));
        O.Observe('f2 i0', CellI(2, 2, 2, 0));
        O.Observe('f2 i1', CellI(2, 2, 2, 1));
        O.Observe('f2 i2', CellI(2, 2, 2, 2));
        O.Observe('f2 i3', CellI(2, 2, 2, 3));
        O.Observe('f2 i5', CellI(2, 2, 2, 5));
        O.Observe('f3 i-1', CellI(2, 2, 3, -1));
        O.Observe('f3 i0', CellI(2, 2, 3, 0));
        O.Observe('f3 i1', CellI(2, 2, 3, 1));
        O.Observe('f3 i2', CellI(2, 2, 3, 2));
        O.Observe('f3 i3', CellI(2, 2, 3, 3));
        O.Observe('f3 i5', CellI(2, 2, 3, 5));
        O.Observe('f4 i-1', CellI(2, 2, 4, -1));
        O.Observe('f4 i0', CellI(2, 2, 4, 0));
        O.Observe('f4 i1', CellI(2, 2, 4, 1));
        O.Observe('f4 i2', CellI(2, 2, 4, 2));
        O.Observe('f4 i3', CellI(2, 2, 4, 3));
        O.Observe('f4 i5', CellI(2, 2, 4, 5));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i0', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i1', 'it=2 o;o; L=99,20, old=-1 out=ok');
        O.Expect('f1 i2', 'it=2 o;o; L=10,99, old=-1 out=ok');
        O.Expect('f1 i3', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f1 i5', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i0', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i1', 'it=2 o;o; L=99,20, old=99 out=ok');
        O.Expect('f2 i2', 'it=2 o;o; L=10,99, old=99 out=ok');
        O.Expect('f2 i3', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f2 i5', 'it=2 XE1;XE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i0', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i1', 'it=2 T;T; L=99,20, old=99 out=ok');
        O.Expect('f3 i2', 'it=2 T;T; L=10,99, old=99 out=ok');
        O.Expect('f3 i3', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f3 i5', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i0', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i1', 'it=2 T;T; L=99,20, old=-1 out=ok');
        O.Expect('f4 i2', 'it=2 T;T; L=10,99, old=-1 out=ok');
        O.Expect('f4 i3', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('f4 i5', 'it=2 FE1;FE1; L=10,20, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N4_Outside()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(4, 0, 1, -1));
        O.Observe('f1 i0', CellI(4, 0, 1, 0));
        O.Observe('f1 i1', CellI(4, 0, 1, 1));
        O.Observe('f1 i2', CellI(4, 0, 1, 2));
        O.Observe('f1 i4', CellI(4, 0, 1, 4));
        O.Observe('f1 i5', CellI(4, 0, 1, 5));
        O.Observe('f1 i7', CellI(4, 0, 1, 7));
        O.Observe('f2 i-1', CellI(4, 0, 2, -1));
        O.Observe('f2 i0', CellI(4, 0, 2, 0));
        O.Observe('f2 i1', CellI(4, 0, 2, 1));
        O.Observe('f2 i2', CellI(4, 0, 2, 2));
        O.Observe('f2 i4', CellI(4, 0, 2, 4));
        O.Observe('f2 i5', CellI(4, 0, 2, 5));
        O.Observe('f2 i7', CellI(4, 0, 2, 7));
        O.Observe('f3 i-1', CellI(4, 0, 3, -1));
        O.Observe('f3 i0', CellI(4, 0, 3, 0));
        O.Observe('f3 i1', CellI(4, 0, 3, 1));
        O.Observe('f3 i2', CellI(4, 0, 3, 2));
        O.Observe('f3 i4', CellI(4, 0, 3, 4));
        O.Observe('f3 i5', CellI(4, 0, 3, 5));
        O.Observe('f3 i7', CellI(4, 0, 3, 7));
        O.Observe('f4 i-1', CellI(4, 0, 4, -1));
        O.Observe('f4 i0', CellI(4, 0, 4, 0));
        O.Observe('f4 i1', CellI(4, 0, 4, 1));
        O.Observe('f4 i2', CellI(4, 0, 4, 2));
        O.Observe('f4 i4', CellI(4, 0, 4, 4));
        O.Observe('f4 i5', CellI(4, 0, 4, 5));
        O.Observe('f4 i7', CellI(4, 0, 4, 7));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i1', 'it=1 o; L=99,20,30,40, old=-1 out=ok');
        O.Expect('f1 i2', 'it=1 o; L=10,99,30,40, old=-1 out=ok');
        O.Expect('f1 i4', 'it=1 o; L=10,20,30,99, old=-1 out=ok');
        O.Expect('f1 i5', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i7', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i1', 'it=1 o; L=99,20,30,40, old=10 out=ok');
        O.Expect('f2 i2', 'it=1 o; L=10,99,30,40, old=20 out=ok');
        O.Expect('f2 i4', 'it=1 o; L=10,20,30,99, old=40 out=ok');
        O.Expect('f2 i5', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i7', 'it=1 XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i1', 'it=1 T; L=99,20,30,40, old=10 out=ok');
        O.Expect('f3 i2', 'it=1 T; L=10,99,30,40, old=20 out=ok');
        O.Expect('f3 i4', 'it=1 T; L=10,20,30,99, old=40 out=ok');
        O.Expect('f3 i5', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i7', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i1', 'it=1 T; L=99,20,30,40, old=-1 out=ok');
        O.Expect('f4 i2', 'it=1 T; L=10,99,30,40, old=-1 out=ok');
        O.Expect('f4 i4', 'it=1 T; L=10,20,30,99, old=-1 out=ok');
        O.Expect('f4 i5', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i7', 'it=1 FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N4_SameList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(4, 1, 1, -1));
        O.Observe('f1 i0', CellI(4, 1, 1, 0));
        O.Observe('f1 i1', CellI(4, 1, 1, 1));
        O.Observe('f1 i2', CellI(4, 1, 1, 2));
        O.Observe('f1 i4', CellI(4, 1, 1, 4));
        O.Observe('f1 i5', CellI(4, 1, 1, 5));
        O.Observe('f1 i7', CellI(4, 1, 1, 7));
        O.Observe('f2 i-1', CellI(4, 1, 2, -1));
        O.Observe('f2 i0', CellI(4, 1, 2, 0));
        O.Observe('f2 i1', CellI(4, 1, 2, 1));
        O.Observe('f2 i2', CellI(4, 1, 2, 2));
        O.Observe('f2 i4', CellI(4, 1, 2, 4));
        O.Observe('f2 i5', CellI(4, 1, 2, 5));
        O.Observe('f2 i7', CellI(4, 1, 2, 7));
        O.Observe('f3 i-1', CellI(4, 1, 3, -1));
        O.Observe('f3 i0', CellI(4, 1, 3, 0));
        O.Observe('f3 i1', CellI(4, 1, 3, 1));
        O.Observe('f3 i2', CellI(4, 1, 3, 2));
        O.Observe('f3 i4', CellI(4, 1, 3, 4));
        O.Observe('f3 i5', CellI(4, 1, 3, 5));
        O.Observe('f3 i7', CellI(4, 1, 3, 7));
        O.Observe('f4 i-1', CellI(4, 1, 4, -1));
        O.Observe('f4 i0', CellI(4, 1, 4, 0));
        O.Observe('f4 i1', CellI(4, 1, 4, 1));
        O.Observe('f4 i2', CellI(4, 1, 4, 2));
        O.Observe('f4 i4', CellI(4, 1, 4, 4));
        O.Observe('f4 i5', CellI(4, 1, 4, 5));
        O.Observe('f4 i7', CellI(4, 1, 4, 7));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i0', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i1', 'it=1 o; L=99,20,30,40, old=-1 out=E2');
        O.Expect('f1 i2', 'it=1 o; L=10,99,30,40, old=-1 out=E2');
        O.Expect('f1 i4', 'it=1 o; L=10,20,30,99, old=-1 out=E2');
        O.Expect('f1 i5', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i7', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i0', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i1', 'it=1 o; L=99,20,30,40, old=10 out=E2');
        O.Expect('f2 i2', 'it=1 o; L=10,99,30,40, old=20 out=E2');
        O.Expect('f2 i4', 'it=1 o; L=10,20,30,99, old=40 out=E2');
        O.Expect('f2 i5', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i7', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i0', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i1', 'it=1 T; L=99,20,30,40, old=10 out=E2');
        O.Expect('f3 i2', 'it=1 T; L=10,99,30,40, old=20 out=E2');
        O.Expect('f3 i4', 'it=1 T; L=10,20,30,99, old=40 out=E2');
        O.Expect('f3 i5', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i7', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i0', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i1', 'it=1 T; L=99,20,30,40, old=-1 out=E2');
        O.Expect('f4 i2', 'it=1 T; L=10,99,30,40, old=-1 out=E2');
        O.Expect('f4 i4', 'it=1 T; L=10,20,30,99, old=-1 out=E2');
        O.Expect('f4 i5', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i7', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=AL:InvalidOperation: Collection was modified; enumeration operation may not execute. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Integer_N4_OtherList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellI(4, 2, 1, -1));
        O.Observe('f1 i0', CellI(4, 2, 1, 0));
        O.Observe('f1 i1', CellI(4, 2, 1, 1));
        O.Observe('f1 i2', CellI(4, 2, 1, 2));
        O.Observe('f1 i4', CellI(4, 2, 1, 4));
        O.Observe('f1 i5', CellI(4, 2, 1, 5));
        O.Observe('f1 i7', CellI(4, 2, 1, 7));
        O.Observe('f2 i-1', CellI(4, 2, 2, -1));
        O.Observe('f2 i0', CellI(4, 2, 2, 0));
        O.Observe('f2 i1', CellI(4, 2, 2, 1));
        O.Observe('f2 i2', CellI(4, 2, 2, 2));
        O.Observe('f2 i4', CellI(4, 2, 2, 4));
        O.Observe('f2 i5', CellI(4, 2, 2, 5));
        O.Observe('f2 i7', CellI(4, 2, 2, 7));
        O.Observe('f3 i-1', CellI(4, 2, 3, -1));
        O.Observe('f3 i0', CellI(4, 2, 3, 0));
        O.Observe('f3 i1', CellI(4, 2, 3, 1));
        O.Observe('f3 i2', CellI(4, 2, 3, 2));
        O.Observe('f3 i4', CellI(4, 2, 3, 4));
        O.Observe('f3 i5', CellI(4, 2, 3, 5));
        O.Observe('f3 i7', CellI(4, 2, 3, 7));
        O.Observe('f4 i-1', CellI(4, 2, 4, -1));
        O.Observe('f4 i0', CellI(4, 2, 4, 0));
        O.Observe('f4 i1', CellI(4, 2, 4, 1));
        O.Observe('f4 i2', CellI(4, 2, 4, 2));
        O.Observe('f4 i4', CellI(4, 2, 4, 4));
        O.Observe('f4 i5', CellI(4, 2, 4, 5));
        O.Observe('f4 i7', CellI(4, 2, 4, 7));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i0', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i1', 'it=4 o;o;o;o; L=99,20,30,40, old=-1 out=ok');
        O.Expect('f1 i2', 'it=4 o;o;o;o; L=10,99,30,40, old=-1 out=ok');
        O.Expect('f1 i4', 'it=4 o;o;o;o; L=10,20,30,99, old=-1 out=ok');
        O.Expect('f1 i5', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f1 i7', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i-1', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i0', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i1', 'it=4 o;o;o;o; L=99,20,30,40, old=99 out=ok');
        O.Expect('f2 i2', 'it=4 o;o;o;o; L=10,99,30,40, old=99 out=ok');
        O.Expect('f2 i4', 'it=4 o;o;o;o; L=10,20,30,99, old=99 out=ok');
        O.Expect('f2 i5', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f2 i7', 'it=4 XE1;XE1;XE1;XE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i-1', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i0', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i1', 'it=4 T;T;T;T; L=99,20,30,40, old=99 out=ok');
        O.Expect('f3 i2', 'it=4 T;T;T;T; L=10,99,30,40, old=99 out=ok');
        O.Expect('f3 i4', 'it=4 T;T;T;T; L=10,20,30,99, old=99 out=ok');
        O.Expect('f3 i5', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f3 i7', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i-1', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i0', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i1', 'it=4 T;T;T;T; L=99,20,30,40, old=-1 out=ok');
        O.Expect('f4 i2', 'it=4 T;T;T;T; L=10,99,30,40, old=-1 out=ok');
        O.Expect('f4 i4', 'it=4 T;T;T;T; L=10,20,30,99, old=-1 out=ok');
        O.Expect('f4 i5', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('f4 i7', 'it=4 FE1;FE1;FE1;FE1; L=10,20,30,40, old=-1 out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N1_Outside()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(1, 0, 1, -1));
        O.Observe('f1 i0', CellT(1, 0, 1, 0));
        O.Observe('f1 i1', CellT(1, 0, 1, 1));
        O.Observe('f1 i2', CellT(1, 0, 1, 2));
        O.Observe('f1 i4', CellT(1, 0, 1, 4));
        O.Observe('f2 i-1', CellT(1, 0, 2, -1));
        O.Observe('f2 i0', CellT(1, 0, 2, 0));
        O.Observe('f2 i1', CellT(1, 0, 2, 1));
        O.Observe('f2 i2', CellT(1, 0, 2, 2));
        O.Observe('f2 i4', CellT(1, 0, 2, 4));
        O.Observe('f3 i-1', CellT(1, 0, 3, -1));
        O.Observe('f3 i0', CellT(1, 0, 3, 0));
        O.Observe('f3 i1', CellT(1, 0, 3, 1));
        O.Observe('f3 i2', CellT(1, 0, 3, 2));
        O.Observe('f3 i4', CellT(1, 0, 3, 4));
        O.Observe('f4 i-1', CellT(1, 0, 4, -1));
        O.Observe('f4 i0', CellT(1, 0, 4, 0));
        O.Observe('f4 i1', CellT(1, 0, 4, 1));
        O.Observe('f4 i2', CellT(1, 0, 4, 2));
        O.Observe('f4 i4', CellT(1, 0, 4, 4));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i1', 'it=1 o; L=new, old=keep out=ok');
        O.Expect('f1 i2', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i4', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i1', 'it=1 o; L=new, old=v1 out=ok');
        O.Expect('f2 i2', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i4', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i1', 'it=1 T; L=new, old=v1 out=ok');
        O.Expect('f3 i2', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i4', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i1', 'it=1 T; L=new, old=keep out=ok');
        O.Expect('f4 i2', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i4', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N1_SameList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(1, 1, 1, -1));
        O.Observe('f1 i0', CellT(1, 1, 1, 0));
        O.Observe('f1 i1', CellT(1, 1, 1, 1));
        O.Observe('f1 i2', CellT(1, 1, 1, 2));
        O.Observe('f1 i4', CellT(1, 1, 1, 4));
        O.Observe('f2 i-1', CellT(1, 1, 2, -1));
        O.Observe('f2 i0', CellT(1, 1, 2, 0));
        O.Observe('f2 i1', CellT(1, 1, 2, 1));
        O.Observe('f2 i2', CellT(1, 1, 2, 2));
        O.Observe('f2 i4', CellT(1, 1, 2, 4));
        O.Observe('f3 i-1', CellT(1, 1, 3, -1));
        O.Observe('f3 i0', CellT(1, 1, 3, 0));
        O.Observe('f3 i1', CellT(1, 1, 3, 1));
        O.Observe('f3 i2', CellT(1, 1, 3, 2));
        O.Observe('f3 i4', CellT(1, 1, 3, 4));
        O.Observe('f4 i-1', CellT(1, 1, 4, -1));
        O.Observe('f4 i0', CellT(1, 1, 4, 0));
        O.Observe('f4 i1', CellT(1, 1, 4, 1));
        O.Observe('f4 i2', CellT(1, 1, 4, 2));
        O.Observe('f4 i4', CellT(1, 1, 4, 4));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i1', 'it=1 o; L=new, old=keep out=E2');
        O.Expect('f1 i2', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i4', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i1', 'it=1 o; L=new, old=v1 out=E2');
        O.Expect('f2 i2', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i4', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i1', 'it=1 T; L=new, old=v1 out=E2');
        O.Expect('f3 i2', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i4', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i1', 'it=1 T; L=new, old=keep out=E2');
        O.Expect('f4 i2', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i4', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=AL:InvalidOperation: Collection was modified; enumeration operation may not execute. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N1_OtherList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(1, 2, 1, -1));
        O.Observe('f1 i0', CellT(1, 2, 1, 0));
        O.Observe('f1 i1', CellT(1, 2, 1, 1));
        O.Observe('f1 i2', CellT(1, 2, 1, 2));
        O.Observe('f1 i4', CellT(1, 2, 1, 4));
        O.Observe('f2 i-1', CellT(1, 2, 2, -1));
        O.Observe('f2 i0', CellT(1, 2, 2, 0));
        O.Observe('f2 i1', CellT(1, 2, 2, 1));
        O.Observe('f2 i2', CellT(1, 2, 2, 2));
        O.Observe('f2 i4', CellT(1, 2, 2, 4));
        O.Observe('f3 i-1', CellT(1, 2, 3, -1));
        O.Observe('f3 i0', CellT(1, 2, 3, 0));
        O.Observe('f3 i1', CellT(1, 2, 3, 1));
        O.Observe('f3 i2', CellT(1, 2, 3, 2));
        O.Observe('f3 i4', CellT(1, 2, 3, 4));
        O.Observe('f4 i-1', CellT(1, 2, 4, -1));
        O.Observe('f4 i0', CellT(1, 2, 4, 0));
        O.Observe('f4 i1', CellT(1, 2, 4, 1));
        O.Observe('f4 i2', CellT(1, 2, 4, 2));
        O.Observe('f4 i4', CellT(1, 2, 4, 4));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i1', 'it=1 o; L=new, old=keep out=ok');
        O.Expect('f1 i2', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f1 i4', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i1', 'it=1 o; L=new, old=v1 out=ok');
        O.Expect('f2 i2', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f2 i4', 'it=1 XE1; L=v1, old=keep out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i1', 'it=1 T; L=new, old=v1 out=ok');
        O.Expect('f3 i2', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f3 i4', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i1', 'it=1 T; L=new, old=keep out=ok');
        O.Expect('f4 i2', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('f4 i4', 'it=1 FE1; L=v1, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N2_Outside()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(2, 0, 1, -1));
        O.Observe('f1 i0', CellT(2, 0, 1, 0));
        O.Observe('f1 i1', CellT(2, 0, 1, 1));
        O.Observe('f1 i2', CellT(2, 0, 1, 2));
        O.Observe('f1 i3', CellT(2, 0, 1, 3));
        O.Observe('f1 i5', CellT(2, 0, 1, 5));
        O.Observe('f2 i-1', CellT(2, 0, 2, -1));
        O.Observe('f2 i0', CellT(2, 0, 2, 0));
        O.Observe('f2 i1', CellT(2, 0, 2, 1));
        O.Observe('f2 i2', CellT(2, 0, 2, 2));
        O.Observe('f2 i3', CellT(2, 0, 2, 3));
        O.Observe('f2 i5', CellT(2, 0, 2, 5));
        O.Observe('f3 i-1', CellT(2, 0, 3, -1));
        O.Observe('f3 i0', CellT(2, 0, 3, 0));
        O.Observe('f3 i1', CellT(2, 0, 3, 1));
        O.Observe('f3 i2', CellT(2, 0, 3, 2));
        O.Observe('f3 i3', CellT(2, 0, 3, 3));
        O.Observe('f3 i5', CellT(2, 0, 3, 5));
        O.Observe('f4 i-1', CellT(2, 0, 4, -1));
        O.Observe('f4 i0', CellT(2, 0, 4, 0));
        O.Observe('f4 i1', CellT(2, 0, 4, 1));
        O.Observe('f4 i2', CellT(2, 0, 4, 2));
        O.Observe('f4 i3', CellT(2, 0, 4, 3));
        O.Observe('f4 i5', CellT(2, 0, 4, 5));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i1', 'it=1 o; L=new,v2, old=keep out=ok');
        O.Expect('f1 i2', 'it=1 o; L=v1,new, old=keep out=ok');
        O.Expect('f1 i3', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i5', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i1', 'it=1 o; L=new,v2, old=v1 out=ok');
        O.Expect('f2 i2', 'it=1 o; L=v1,new, old=v2 out=ok');
        O.Expect('f2 i3', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i5', 'it=1 XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i1', 'it=1 T; L=new,v2, old=v1 out=ok');
        O.Expect('f3 i2', 'it=1 T; L=v1,new, old=v2 out=ok');
        O.Expect('f3 i3', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i5', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i1', 'it=1 T; L=new,v2, old=keep out=ok');
        O.Expect('f4 i2', 'it=1 T; L=v1,new, old=keep out=ok');
        O.Expect('f4 i3', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i5', 'it=1 FE1; L=v1,v2, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N2_SameList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(2, 1, 1, -1));
        O.Observe('f1 i0', CellT(2, 1, 1, 0));
        O.Observe('f1 i1', CellT(2, 1, 1, 1));
        O.Observe('f1 i2', CellT(2, 1, 1, 2));
        O.Observe('f1 i3', CellT(2, 1, 1, 3));
        O.Observe('f1 i5', CellT(2, 1, 1, 5));
        O.Observe('f2 i-1', CellT(2, 1, 2, -1));
        O.Observe('f2 i0', CellT(2, 1, 2, 0));
        O.Observe('f2 i1', CellT(2, 1, 2, 1));
        O.Observe('f2 i2', CellT(2, 1, 2, 2));
        O.Observe('f2 i3', CellT(2, 1, 2, 3));
        O.Observe('f2 i5', CellT(2, 1, 2, 5));
        O.Observe('f3 i-1', CellT(2, 1, 3, -1));
        O.Observe('f3 i0', CellT(2, 1, 3, 0));
        O.Observe('f3 i1', CellT(2, 1, 3, 1));
        O.Observe('f3 i2', CellT(2, 1, 3, 2));
        O.Observe('f3 i3', CellT(2, 1, 3, 3));
        O.Observe('f3 i5', CellT(2, 1, 3, 5));
        O.Observe('f4 i-1', CellT(2, 1, 4, -1));
        O.Observe('f4 i0', CellT(2, 1, 4, 0));
        O.Observe('f4 i1', CellT(2, 1, 4, 1));
        O.Observe('f4 i2', CellT(2, 1, 4, 2));
        O.Observe('f4 i3', CellT(2, 1, 4, 3));
        O.Observe('f4 i5', CellT(2, 1, 4, 5));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i0', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i1', 'it=1 o; L=new,v2, old=keep out=E2');
        O.Expect('f1 i2', 'it=1 o; L=v1,new, old=keep out=E2');
        O.Expect('f1 i3', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i5', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i-1', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i0', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i1', 'it=1 o; L=new,v2, old=v1 out=E2');
        O.Expect('f2 i2', 'it=1 o; L=v1,new, old=v2 out=E2');
        O.Expect('f2 i3', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i5', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i-1', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i0', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i1', 'it=1 T; L=new,v2, old=v1 out=E2');
        O.Expect('f3 i2', 'it=1 T; L=v1,new, old=v2 out=E2');
        O.Expect('f3 i3', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i5', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i-1', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i0', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i1', 'it=1 T; L=new,v2, old=keep out=E2');
        O.Expect('f4 i2', 'it=1 T; L=v1,new, old=keep out=E2');
        O.Expect('f4 i3', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i5', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=AL:InvalidOperation: Collection was modified; enumeration operation may not execute. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N2_OtherList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(2, 2, 1, -1));
        O.Observe('f1 i0', CellT(2, 2, 1, 0));
        O.Observe('f1 i1', CellT(2, 2, 1, 1));
        O.Observe('f1 i2', CellT(2, 2, 1, 2));
        O.Observe('f1 i3', CellT(2, 2, 1, 3));
        O.Observe('f1 i5', CellT(2, 2, 1, 5));
        O.Observe('f2 i-1', CellT(2, 2, 2, -1));
        O.Observe('f2 i0', CellT(2, 2, 2, 0));
        O.Observe('f2 i1', CellT(2, 2, 2, 1));
        O.Observe('f2 i2', CellT(2, 2, 2, 2));
        O.Observe('f2 i3', CellT(2, 2, 2, 3));
        O.Observe('f2 i5', CellT(2, 2, 2, 5));
        O.Observe('f3 i-1', CellT(2, 2, 3, -1));
        O.Observe('f3 i0', CellT(2, 2, 3, 0));
        O.Observe('f3 i1', CellT(2, 2, 3, 1));
        O.Observe('f3 i2', CellT(2, 2, 3, 2));
        O.Observe('f3 i3', CellT(2, 2, 3, 3));
        O.Observe('f3 i5', CellT(2, 2, 3, 5));
        O.Observe('f4 i-1', CellT(2, 2, 4, -1));
        O.Observe('f4 i0', CellT(2, 2, 4, 0));
        O.Observe('f4 i1', CellT(2, 2, 4, 1));
        O.Observe('f4 i2', CellT(2, 2, 4, 2));
        O.Observe('f4 i3', CellT(2, 2, 4, 3));
        O.Observe('f4 i5', CellT(2, 2, 4, 5));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i0', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i1', 'it=2 o;o; L=new,v2, old=keep out=ok');
        O.Expect('f1 i2', 'it=2 o;o; L=v1,new, old=keep out=ok');
        O.Expect('f1 i3', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f1 i5', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i-1', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i0', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i1', 'it=2 o;o; L=new,v2, old=new out=ok');
        O.Expect('f2 i2', 'it=2 o;o; L=v1,new, old=new out=ok');
        O.Expect('f2 i3', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f2 i5', 'it=2 XE1;XE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i-1', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i0', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i1', 'it=2 T;T; L=new,v2, old=new out=ok');
        O.Expect('f3 i2', 'it=2 T;T; L=v1,new, old=new out=ok');
        O.Expect('f3 i3', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f3 i5', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i-1', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i0', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i1', 'it=2 T;T; L=new,v2, old=keep out=ok');
        O.Expect('f4 i2', 'it=2 T;T; L=v1,new, old=keep out=ok');
        O.Expect('f4 i3', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('f4 i5', 'it=2 FE1;FE1; L=v1,v2, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N4_Outside()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(4, 0, 1, -1));
        O.Observe('f1 i0', CellT(4, 0, 1, 0));
        O.Observe('f1 i1', CellT(4, 0, 1, 1));
        O.Observe('f1 i2', CellT(4, 0, 1, 2));
        O.Observe('f1 i4', CellT(4, 0, 1, 4));
        O.Observe('f1 i5', CellT(4, 0, 1, 5));
        O.Observe('f1 i7', CellT(4, 0, 1, 7));
        O.Observe('f2 i-1', CellT(4, 0, 2, -1));
        O.Observe('f2 i0', CellT(4, 0, 2, 0));
        O.Observe('f2 i1', CellT(4, 0, 2, 1));
        O.Observe('f2 i2', CellT(4, 0, 2, 2));
        O.Observe('f2 i4', CellT(4, 0, 2, 4));
        O.Observe('f2 i5', CellT(4, 0, 2, 5));
        O.Observe('f2 i7', CellT(4, 0, 2, 7));
        O.Observe('f3 i-1', CellT(4, 0, 3, -1));
        O.Observe('f3 i0', CellT(4, 0, 3, 0));
        O.Observe('f3 i1', CellT(4, 0, 3, 1));
        O.Observe('f3 i2', CellT(4, 0, 3, 2));
        O.Observe('f3 i4', CellT(4, 0, 3, 4));
        O.Observe('f3 i5', CellT(4, 0, 3, 5));
        O.Observe('f3 i7', CellT(4, 0, 3, 7));
        O.Observe('f4 i-1', CellT(4, 0, 4, -1));
        O.Observe('f4 i0', CellT(4, 0, 4, 0));
        O.Observe('f4 i1', CellT(4, 0, 4, 1));
        O.Observe('f4 i2', CellT(4, 0, 4, 2));
        O.Observe('f4 i4', CellT(4, 0, 4, 4));
        O.Observe('f4 i5', CellT(4, 0, 4, 5));
        O.Observe('f4 i7', CellT(4, 0, 4, 7));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i0', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i1', 'it=1 o; L=new,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i2', 'it=1 o; L=v1,new,v3,v4, old=keep out=ok');
        O.Expect('f1 i4', 'it=1 o; L=v1,v2,v3,new, old=keep out=ok');
        O.Expect('f1 i5', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i7', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i-1', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i0', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i1', 'it=1 o; L=new,v2,v3,v4, old=v1 out=ok');
        O.Expect('f2 i2', 'it=1 o; L=v1,new,v3,v4, old=v2 out=ok');
        O.Expect('f2 i4', 'it=1 o; L=v1,v2,v3,new, old=v4 out=ok');
        O.Expect('f2 i5', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i7', 'it=1 XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i-1', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i0', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i1', 'it=1 T; L=new,v2,v3,v4, old=v1 out=ok');
        O.Expect('f3 i2', 'it=1 T; L=v1,new,v3,v4, old=v2 out=ok');
        O.Expect('f3 i4', 'it=1 T; L=v1,v2,v3,new, old=v4 out=ok');
        O.Expect('f3 i5', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i7', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i-1', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i0', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i1', 'it=1 T; L=new,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i2', 'it=1 T; L=v1,new,v3,v4, old=keep out=ok');
        O.Expect('f4 i4', 'it=1 T; L=v1,v2,v3,new, old=keep out=ok');
        O.Expect('f4 i5', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i7', 'it=1 FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N4_SameList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(4, 1, 1, -1));
        O.Observe('f1 i0', CellT(4, 1, 1, 0));
        O.Observe('f1 i1', CellT(4, 1, 1, 1));
        O.Observe('f1 i2', CellT(4, 1, 1, 2));
        O.Observe('f1 i4', CellT(4, 1, 1, 4));
        O.Observe('f1 i5', CellT(4, 1, 1, 5));
        O.Observe('f1 i7', CellT(4, 1, 1, 7));
        O.Observe('f2 i-1', CellT(4, 1, 2, -1));
        O.Observe('f2 i0', CellT(4, 1, 2, 0));
        O.Observe('f2 i1', CellT(4, 1, 2, 1));
        O.Observe('f2 i2', CellT(4, 1, 2, 2));
        O.Observe('f2 i4', CellT(4, 1, 2, 4));
        O.Observe('f2 i5', CellT(4, 1, 2, 5));
        O.Observe('f2 i7', CellT(4, 1, 2, 7));
        O.Observe('f3 i-1', CellT(4, 1, 3, -1));
        O.Observe('f3 i0', CellT(4, 1, 3, 0));
        O.Observe('f3 i1', CellT(4, 1, 3, 1));
        O.Observe('f3 i2', CellT(4, 1, 3, 2));
        O.Observe('f3 i4', CellT(4, 1, 3, 4));
        O.Observe('f3 i5', CellT(4, 1, 3, 5));
        O.Observe('f3 i7', CellT(4, 1, 3, 7));
        O.Observe('f4 i-1', CellT(4, 1, 4, -1));
        O.Observe('f4 i0', CellT(4, 1, 4, 0));
        O.Observe('f4 i1', CellT(4, 1, 4, 1));
        O.Observe('f4 i2', CellT(4, 1, 4, 2));
        O.Observe('f4 i4', CellT(4, 1, 4, 4));
        O.Observe('f4 i5', CellT(4, 1, 4, 5));
        O.Observe('f4 i7', CellT(4, 1, 4, 7));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i0', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i1', 'it=1 o; L=new,v2,v3,v4, old=keep out=E2');
        O.Expect('f1 i2', 'it=1 o; L=v1,new,v3,v4, old=keep out=E2');
        O.Expect('f1 i4', 'it=1 o; L=v1,v2,v3,new, old=keep out=E2');
        O.Expect('f1 i5', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i7', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i-1', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i0', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i1', 'it=1 o; L=new,v2,v3,v4, old=v1 out=E2');
        O.Expect('f2 i2', 'it=1 o; L=v1,new,v3,v4, old=v2 out=E2');
        O.Expect('f2 i4', 'it=1 o; L=v1,v2,v3,new, old=v4 out=E2');
        O.Expect('f2 i5', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i7', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i-1', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i0', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i1', 'it=1 T; L=new,v2,v3,v4, old=v1 out=E2');
        O.Expect('f3 i2', 'it=1 T; L=v1,new,v3,v4, old=v2 out=E2');
        O.Expect('f3 i4', 'it=1 T; L=v1,v2,v3,new, old=v4 out=E2');
        O.Expect('f3 i5', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i7', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i-1', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i0', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i1', 'it=1 T; L=new,v2,v3,v4, old=keep out=E2');
        O.Expect('f4 i2', 'it=1 T; L=v1,new,v3,v4, old=keep out=E2');
        O.Expect('f4 i4', 'it=1 T; L=v1,v2,v3,new, old=keep out=E2');
        O.Expect('f4 i5', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i7', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=AL:InvalidOperation: Collection was modified; enumeration operation may not execute. | ');
        O.Verify();
    end;



    [Test]
    procedure ListSet_Text_N4_OtherList()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1 i-1', CellT(4, 2, 1, -1));
        O.Observe('f1 i0', CellT(4, 2, 1, 0));
        O.Observe('f1 i1', CellT(4, 2, 1, 1));
        O.Observe('f1 i2', CellT(4, 2, 1, 2));
        O.Observe('f1 i4', CellT(4, 2, 1, 4));
        O.Observe('f1 i5', CellT(4, 2, 1, 5));
        O.Observe('f1 i7', CellT(4, 2, 1, 7));
        O.Observe('f2 i-1', CellT(4, 2, 2, -1));
        O.Observe('f2 i0', CellT(4, 2, 2, 0));
        O.Observe('f2 i1', CellT(4, 2, 2, 1));
        O.Observe('f2 i2', CellT(4, 2, 2, 2));
        O.Observe('f2 i4', CellT(4, 2, 2, 4));
        O.Observe('f2 i5', CellT(4, 2, 2, 5));
        O.Observe('f2 i7', CellT(4, 2, 2, 7));
        O.Observe('f3 i-1', CellT(4, 2, 3, -1));
        O.Observe('f3 i0', CellT(4, 2, 3, 0));
        O.Observe('f3 i1', CellT(4, 2, 3, 1));
        O.Observe('f3 i2', CellT(4, 2, 3, 2));
        O.Observe('f3 i4', CellT(4, 2, 3, 4));
        O.Observe('f3 i5', CellT(4, 2, 3, 5));
        O.Observe('f3 i7', CellT(4, 2, 3, 7));
        O.Observe('f4 i-1', CellT(4, 2, 4, -1));
        O.Observe('f4 i0', CellT(4, 2, 4, 0));
        O.Observe('f4 i1', CellT(4, 2, 4, 1));
        O.Observe('f4 i2', CellT(4, 2, 4, 2));
        O.Observe('f4 i4', CellT(4, 2, 4, 4));
        O.Observe('f4 i5', CellT(4, 2, 4, 5));
        O.Observe('f4 i7', CellT(4, 2, 4, 7));
        O.Observe('errors', ErrList());
        O.Expect('f1 i-1', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i0', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i1', 'it=4 o;o;o;o; L=new,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i2', 'it=4 o;o;o;o; L=v1,new,v3,v4, old=keep out=ok');
        O.Expect('f1 i4', 'it=4 o;o;o;o; L=v1,v2,v3,new, old=keep out=ok');
        O.Expect('f1 i5', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f1 i7', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i-1', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i0', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i1', 'it=4 o;o;o;o; L=new,v2,v3,v4, old=new out=ok');
        O.Expect('f2 i2', 'it=4 o;o;o;o; L=v1,new,v3,v4, old=new out=ok');
        O.Expect('f2 i4', 'it=4 o;o;o;o; L=v1,v2,v3,new, old=new out=ok');
        O.Expect('f2 i5', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f2 i7', 'it=4 XE1;XE1;XE1;XE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i-1', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i0', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i1', 'it=4 T;T;T;T; L=new,v2,v3,v4, old=new out=ok');
        O.Expect('f3 i2', 'it=4 T;T;T;T; L=v1,new,v3,v4, old=new out=ok');
        O.Expect('f3 i4', 'it=4 T;T;T;T; L=v1,v2,v3,new, old=new out=ok');
        O.Expect('f3 i5', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f3 i7', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i-1', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i0', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i1', 'it=4 T;T;T;T; L=new,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i2', 'it=4 T;T;T;T; L=v1,new,v3,v4, old=keep out=ok');
        O.Expect('f4 i4', 'it=4 T;T;T;T; L=v1,v2,v3,new, old=keep out=ok');
        O.Expect('f4 i5', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('f4 i7', 'it=4 FE1;FE1;FE1;FE1; L=v1,v2,v3,v4, old=keep out=ok');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



}
