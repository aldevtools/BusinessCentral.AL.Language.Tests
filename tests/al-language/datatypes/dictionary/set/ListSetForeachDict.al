// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dictionary/dictionary-set-tkey-tvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10206, runner pull request 10209. Readings are identical on 27.5, 28.5 and 29.0.
// Facts: Dictionary.Set (2 and 3 arguments, with the result used) inside a foreach over Keys() and over Values() of a Dictionary of [Text, Integer] with
//        1, 2 and 4 keys, on an existing key and on a new key: see the observations (iterations, result, content). A Dictionary of [Code[5]] and of
//        [Text[3]] takes a longer key as given.
// BC versions: 27, 28, 29


codeunit 77791 "LT Coll Set Foreach Dict"
{
    Subtype = Test;

    var
        Errs: List of [Text];
        Trace: Text;
        Iter: Integer;
        Res: Boolean;
        OldD: Integer;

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

    local procedure Fill(var D: Dictionary of [Text, Integer]; n: Integer)
    var
        i: Integer;
    begin
        Clear(D);
        for i := 1 to n do
            D.Add('k' + Format(i), i * 10);
    end;

    local procedure Join(D: Dictionary of [Text, Integer]): Text
    var
        k: Text;
        s: Text;
    begin
        foreach k in D.Keys() do
            s += k + '=' + Format(D.Get(k)) + ',';
        exit(s);
    end;

    [TryFunction]
    local procedure TryStep(var D: Dictionary of [Text, Integer]; Form: Integer; K: Text)
    begin
        case Form of
            1:
                D.Set(K, 100);
            2:
                D.Set(K + 'x', 100);
            3:
                D.Set(K, 100, OldD);
            4:
                D.Set(K + 'x', 100, OldD);
            5:
                Res := D.Set(K, 100, OldD);
            6:
                Res := D.Set(K + 'x', 100, OldD);
        end;
    end;

    local procedure Step(var D: Dictionary of [Text, Integer]; Form: Integer; K: Text)
    var
        ok: Boolean;
    begin
        Res := false;
        ClearLastError();
        ok := TryStep(D, Form, K);
        if not ok then
            Trace += 'X' + Tag() + ';'
        else
            if Form < 5 then
                Trace += 'o;'
            else
                if Res then
                    Trace += 'T;'
                else
                    Trace += 'F;';
    end;

    [TryFunction]
    local procedure TryRun(var D: Dictionary of [Text, Integer]; Mode: Integer; Form: Integer)
    var
        k: Text;
        v: Integer;
    begin
        case Mode of
            1:
                foreach k in D.Keys() do begin
                    Iter += 1;
                    Step(D, Form, k);
                end;
            2:
                foreach v in D.Values() do begin
                    Iter += 1;
                    Step(D, Form, 'k' + Format(v div 10));
                end;
        end;
    end;

    local procedure Cell(n: Integer; Mode: Integer; Form: Integer): Text
    var
        D: Dictionary of [Text, Integer];
        ok: Boolean;
        Outer: Text;
    begin
        Fill(D, n);
        Iter := 0;
        Trace := '';
        OldD := -1;
        ClearLastError();
        ok := TryRun(D, Mode, Form);
        if ok then
            Outer := 'ok'
        else
            Outer := Tag();
        exit(StrSubstNo('it=%1 %2 D=%3 old=%4 out=%5', Iter, Trace, Join(D), Format(OldD), Outer));
    end;

    [Test]
    procedure DictSet_N1_Keys()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1', Cell(1, 1, 1));
        O.Observe('f2', Cell(1, 1, 2));
        O.Observe('f3', Cell(1, 1, 3));
        O.Observe('f4', Cell(1, 1, 4));
        O.Observe('f5', Cell(1, 1, 5));
        O.Observe('f6', Cell(1, 1, 6));
        O.Observe('errors', ErrList());
        O.Expect('f1', 'it=1 o; D=k1=100, old=-1 out=ok');
        O.Expect('f2', 'it=1 o; D=k1=10,k1x=100, old=-1 out=ok');
        O.Expect('f3', 'it=1 o; D=k1=100, old=10 out=ok');
        O.Expect('f4', 'it=1 o; D=k1=10,k1x=100, old=-1 out=ok');
        O.Expect('f5', 'it=1 T; D=k1=100, old=10 out=ok');
        O.Expect('f6', 'it=1 F; D=k1=10,k1x=100, old=-1 out=ok');
        O.Expect('errors', '');
        O.Verify();
    end;



    [Test]
    procedure DictSet_N1_Values()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1', Cell(1, 2, 1));
        O.Observe('f2', Cell(1, 2, 2));
        O.Observe('f3', Cell(1, 2, 3));
        O.Observe('f4', Cell(1, 2, 4));
        O.Observe('f5', Cell(1, 2, 5));
        O.Observe('f6', Cell(1, 2, 6));
        O.Observe('errors', ErrList());
        O.Expect('f1', 'it=1 o; D=k1=100, old=-1 out=ok');
        O.Expect('f2', 'it=1 o; D=k1=10,k1x=100, old=-1 out=ok');
        O.Expect('f3', 'it=1 o; D=k1=100, old=10 out=ok');
        O.Expect('f4', 'it=1 o; D=k1=10,k1x=100, old=-1 out=ok');
        O.Expect('f5', 'it=1 T; D=k1=100, old=10 out=ok');
        O.Expect('f6', 'it=1 F; D=k1=10,k1x=100, old=-1 out=ok');
        O.Expect('errors', '');
        O.Verify();
    end;



    [Test]
    procedure DictSet_N2_Keys()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1', Cell(2, 1, 1));
        O.Observe('f2', Cell(2, 1, 2));
        O.Observe('f3', Cell(2, 1, 3));
        O.Observe('f4', Cell(2, 1, 4));
        O.Observe('f5', Cell(2, 1, 5));
        O.Observe('f6', Cell(2, 1, 6));
        O.Observe('errors', ErrList());
        O.Expect('f1', 'it=2 o;o; D=k1=100,k2=100, old=-1 out=ok');
        O.Expect('f2', 'it=2 o;o; D=k1=10,k2=20,k1x=100,k2x=100, old=-1 out=ok');
        O.Expect('f3', 'it=2 o;o; D=k1=100,k2=100, old=20 out=ok');
        O.Expect('f4', 'it=2 o;o; D=k1=10,k2=20,k1x=100,k2x=100, old=-1 out=ok');
        O.Expect('f5', 'it=2 T;T; D=k1=100,k2=100, old=20 out=ok');
        O.Expect('f6', 'it=2 F;F; D=k1=10,k2=20,k1x=100,k2x=100, old=-1 out=ok');
        O.Expect('errors', '');
        O.Verify();
    end;



    [Test]
    procedure DictSet_N2_Values()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1', Cell(2, 2, 1));
        O.Observe('f2', Cell(2, 2, 2));
        O.Observe('f3', Cell(2, 2, 3));
        O.Observe('f4', Cell(2, 2, 4));
        O.Observe('f5', Cell(2, 2, 5));
        O.Observe('f6', Cell(2, 2, 6));
        O.Observe('errors', ErrList());
        O.Expect('f1', 'it=2 o;o; D=k1=100,k2=100, old=-1 out=ok');
        O.Expect('f2', 'it=2 o;o; D=k1=10,k2=20,k1x=100,k2x=100, old=-1 out=ok');
        O.Expect('f3', 'it=2 o;o; D=k1=100,k2=100, old=20 out=ok');
        O.Expect('f4', 'it=2 o;o; D=k1=10,k2=20,k1x=100,k2x=100, old=-1 out=ok');
        O.Expect('f5', 'it=2 T;T; D=k1=100,k2=100, old=20 out=ok');
        O.Expect('f6', 'it=2 F;F; D=k1=10,k2=20,k1x=100,k2x=100, old=-1 out=ok');
        O.Expect('errors', '');
        O.Verify();
    end;



    [Test]
    procedure DictSet_N4_Keys()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1', Cell(4, 1, 1));
        O.Observe('f2', Cell(4, 1, 2));
        O.Observe('f3', Cell(4, 1, 3));
        O.Observe('f4', Cell(4, 1, 4));
        O.Observe('f5', Cell(4, 1, 5));
        O.Observe('f6', Cell(4, 1, 6));
        O.Observe('errors', ErrList());
        O.Expect('f1', 'it=4 o;o;o;o; D=k1=100,k2=100,k3=100,k4=100, old=-1 out=ok');
        O.Expect('f2', 'it=4 o;o;o;o; D=k1=10,k2=20,k3=30,k4=40,k1x=100,k2x=100,k3x=100,k4x=100, old=-1 out=ok');
        O.Expect('f3', 'it=4 o;o;o;o; D=k1=100,k2=100,k3=100,k4=100, old=40 out=ok');
        O.Expect('f4', 'it=4 o;o;o;o; D=k1=10,k2=20,k3=30,k4=40,k1x=100,k2x=100,k3x=100,k4x=100, old=-1 out=ok');
        O.Expect('f5', 'it=4 T;T;T;T; D=k1=100,k2=100,k3=100,k4=100, old=40 out=ok');
        O.Expect('f6', 'it=4 F;F;F;F; D=k1=10,k2=20,k3=30,k4=40,k1x=100,k2x=100,k3x=100,k4x=100, old=-1 out=ok');
        O.Expect('errors', '');
        O.Verify();
    end;



    [Test]
    procedure DictSet_N4_Values()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('f1', Cell(4, 2, 1));
        O.Observe('f2', Cell(4, 2, 2));
        O.Observe('f3', Cell(4, 2, 3));
        O.Observe('f4', Cell(4, 2, 4));
        O.Observe('f5', Cell(4, 2, 5));
        O.Observe('f6', Cell(4, 2, 6));
        O.Observe('errors', ErrList());
        O.Expect('f1', 'it=4 o;o;o;o; D=k1=100,k2=100,k3=100,k4=100, old=-1 out=ok');
        O.Expect('f2', 'it=4 o;o;o;o; D=k1=10,k2=20,k3=30,k4=40,k1x=100,k2x=100,k3x=100,k4x=100, old=-1 out=ok');
        O.Expect('f3', 'it=4 o;o;o;o; D=k1=100,k2=100,k3=100,k4=100, old=40 out=ok');
        O.Expect('f4', 'it=4 o;o;o;o; D=k1=10,k2=20,k3=30,k4=40,k1x=100,k2x=100,k3x=100,k4x=100, old=-1 out=ok');
        O.Expect('f5', 'it=4 T;T;T;T; D=k1=100,k2=100,k3=100,k4=100, old=40 out=ok');
        O.Expect('f6', 'it=4 F;F;F;F; D=k1=10,k2=20,k3=30,k4=40,k1x=100,k2x=100,k3x=100,k4x=100, old=-1 out=ok');
        O.Expect('errors', '');
        O.Verify();
    end;



    [Test]
    procedure DictSet_LongKey()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Code[5], Integer];
        E: Dictionary of [Text[3], Integer];
        Old: Integer;
        R: Boolean;
    begin
        Clear(Errs);
        D.Add('abc', 1);
        E.Add('ab', 1);
        O.Observe('code5 set long', DoSetC(D, 'abcdefgh'));
        O.Observe('code5 set long keys', Format(D.Keys().Count()));
        O.Observe('code5 set same prefix', DoSetC(D, 'abcde'));
        O.Observe('code5 keys', Format(D.Keys().Count()));
        O.Observe('text3 set long', DoSetT(E, 'abcdef'));
        O.Observe('text3 keys', Format(E.Keys().Count()));
        O.Observe('errors', ErrList());
        O.Expect('code5 set long', 'ok No old=-1');
        O.Expect('code5 set long keys', '2');
        O.Expect('code5 set same prefix', 'ok No old=-1');
        O.Expect('code5 keys', '3');
        O.Expect('text3 set long', 'ok No old=-1');
        O.Expect('text3 keys', '2');
        O.Expect('errors', '');
        O.Verify();
    end;



    [TryFunction]
    local procedure TryC(var D: Dictionary of [Code[5], Integer]; K: Code[20]; var R: Boolean; var Old: Integer)
    begin
        R := D.Set(K, 7, Old);
    end;

    local procedure DoSetC(var D: Dictionary of [Code[5], Integer]; K: Code[20]): Text
    var
        R: Boolean;
        Old: Integer;
    begin
        ClearLastError();
        Old := -1;
        if TryC(D, K, R, Old) then
            exit('ok ' + Format(R) + ' old=' + Format(Old));
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryT(var D: Dictionary of [Text[3], Integer]; K: Text[20]; var R: Boolean; var Old: Integer)
    begin
        R := D.Set(K, 7, Old);
    end;

    local procedure DoSetT(var D: Dictionary of [Text[3], Integer]; K: Text[20]): Text
    var
        R: Boolean;
        Old: Integer;
    begin
        ClearLastError();
        Old := -1;
        if TryT(D, K, R, Old) then
            exit('ok ' + Format(R) + ' old=' + Format(Old));
        exit(Tag());
    end;

}
