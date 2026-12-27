// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-getrange-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10206, runner pull request 10209. Readings are identical on 27.5, 28.5 and 29.0.
// Facts: List.GetRange(Index, Count) and GetRange(Index, Count, var Result) on a List of [Decimal] with 0 and 2 items (Text, Integer and Decimal also 1 and 5),
//        for every Index from -1 to Count+2 and Count from -1 to Count+1: see the observations (E1 ArgumentOutOfRange, E2 Argument, N/T result with
//        count and first-last item, F false with the unchanged Result count r). The rule is the same for every item type.
// BC versions: 27, 28, 29

codeunit 77798 "LT Coll GetRange Decimal"
{
    Subtype = Test;

    var
        Errs: List of [Text];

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

    local procedure GuidOf(i: Integer): Guid
    var
        g: Guid;
    begin
        Evaluate(g, '{00000000-0000-0000-0000-0000000000' + CopyStr('0' + Format(i), StrLen(Format(i)), 2) + '}');
        exit(g);
    end;

    local procedure Fill(var L: List of [Decimal]; n: Integer)
    var
        i: Integer;
    begin
        Clear(L);
        for i := 1 to n do
            L.Add(i + 0.5);
    end;

    local procedure KeyOf(x: Decimal): Text
    begin
        exit(Format(x));
    end;

    local procedure Sum(L: List of [Decimal]): Text
    begin
        if L.Count() = 0 then
            exit('0');
        exit(Format(L.Count()) + '[' + KeyOf(L.Get(1)) + '-' + KeyOf(L.Get(L.Count())) + ']');
    end;

    [TryFunction]
    local procedure TryGR2(var L: List of [Decimal]; Idx: Integer; Cnt: Integer; var R: List of [Decimal])
    begin
        R := L.GetRange(Idx, Cnt);
    end;

    [TryFunction]
    local procedure TryGR3(var L: List of [Decimal]; Idx: Integer; Cnt: Integer; var R: List of [Decimal]; var Ok: Boolean)
    begin
        Ok := L.GetRange(Idx, Cnt, R);
    end;

    local procedure Cell2(n: Integer; Idx: Integer; Cnt: Integer): Text
    var
        L: List of [Decimal];
        R: List of [Decimal];
    begin
        Fill(L, n);
        ClearLastError();
        if TryGR2(L, Idx, Cnt, R) then
            exit('N' + Sum(R));
        exit(Tag());
    end;

    local procedure Cell3(n: Integer; Idx: Integer; Cnt: Integer): Text
    var
        L: List of [Decimal];
        R: List of [Decimal];
        Ok: Boolean;
    begin
        Fill(L, n);
        Fill(R, 1);
        ClearLastError();
        if not TryGR3(L, Idx, Cnt, R, Ok) then
            exit('X' + Tag());
        if Ok then
            exit('T' + Sum(R));
        exit('F' + Tag() + ' r=' + Format(R.Count()));
    end;

    [Test]
    procedure GetRange_Decimal_N0()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('n0 i-1 form2', 'c-1=' + Cell2(0, -1, -1) + ' ' + 'c0=' + Cell2(0, -1, 0) + ' ' + 'c1=' + Cell2(0, -1, 1) + ' ' + 'c2=' + Cell2(0, -1, 2));
        O.Observe('n0 i-1 form3', 'c-1=' + Cell3(0, -1, -1) + ' ' + 'c0=' + Cell3(0, -1, 0) + ' ' + 'c1=' + Cell3(0, -1, 1) + ' ' + 'c2=' + Cell3(0, -1, 2));
        O.Observe('n0 i0 form2', 'c-1=' + Cell2(0, 0, -1) + ' ' + 'c0=' + Cell2(0, 0, 0) + ' ' + 'c1=' + Cell2(0, 0, 1) + ' ' + 'c2=' + Cell2(0, 0, 2));
        O.Observe('n0 i0 form3', 'c-1=' + Cell3(0, 0, -1) + ' ' + 'c0=' + Cell3(0, 0, 0) + ' ' + 'c1=' + Cell3(0, 0, 1) + ' ' + 'c2=' + Cell3(0, 0, 2));
        O.Observe('n0 i1 form2', 'c-1=' + Cell2(0, 1, -1) + ' ' + 'c0=' + Cell2(0, 1, 0) + ' ' + 'c1=' + Cell2(0, 1, 1) + ' ' + 'c2=' + Cell2(0, 1, 2));
        O.Observe('n0 i1 form3', 'c-1=' + Cell3(0, 1, -1) + ' ' + 'c0=' + Cell3(0, 1, 0) + ' ' + 'c1=' + Cell3(0, 1, 1) + ' ' + 'c2=' + Cell3(0, 1, 2));
        O.Observe('n0 i2 form2', 'c-1=' + Cell2(0, 2, -1) + ' ' + 'c0=' + Cell2(0, 2, 0) + ' ' + 'c1=' + Cell2(0, 2, 1) + ' ' + 'c2=' + Cell2(0, 2, 2));
        O.Observe('n0 i2 form3', 'c-1=' + Cell3(0, 2, -1) + ' ' + 'c0=' + Cell3(0, 2, 0) + ' ' + 'c1=' + Cell3(0, 2, 1) + ' ' + 'c2=' + Cell3(0, 2, 2));
        O.Observe('errors', ErrList());
        O.Expect('n0 i-1 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1');
        O.Expect('n0 i-1 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1');
        O.Expect('n0 i0 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1');
        O.Expect('n0 i0 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1');
        O.Expect('n0 i1 form2', 'c-1=E1 c0=N0 c1=E2 c2=E2');
        O.Expect('n0 i1 form3', 'c-1=FE1 r=1 c0=T0 c1=FE2 r=1 c2=FE2 r=1');
        O.Expect('n0 i2 form2', 'c-1=E1 c0=E2 c1=E2 c2=E2');
        O.Expect('n0 i2 form3', 'c-1=FE1 r=1 c0=FE2 r=1 c1=FE2 r=1 c2=FE2 r=1');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=Argument: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure GetRange_Decimal_N1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('n1 i-1 form2', 'c-1=' + Cell2(1, -1, -1) + ' ' + 'c0=' + Cell2(1, -1, 0) + ' ' + 'c1=' + Cell2(1, -1, 1) + ' ' + 'c2=' + Cell2(1, -1, 2));
        O.Observe('n1 i-1 form3', 'c-1=' + Cell3(1, -1, -1) + ' ' + 'c0=' + Cell3(1, -1, 0) + ' ' + 'c1=' + Cell3(1, -1, 1) + ' ' + 'c2=' + Cell3(1, -1, 2));
        O.Observe('n1 i0 form2', 'c-1=' + Cell2(1, 0, -1) + ' ' + 'c0=' + Cell2(1, 0, 0) + ' ' + 'c1=' + Cell2(1, 0, 1) + ' ' + 'c2=' + Cell2(1, 0, 2));
        O.Observe('n1 i0 form3', 'c-1=' + Cell3(1, 0, -1) + ' ' + 'c0=' + Cell3(1, 0, 0) + ' ' + 'c1=' + Cell3(1, 0, 1) + ' ' + 'c2=' + Cell3(1, 0, 2));
        O.Observe('n1 i1 form2', 'c-1=' + Cell2(1, 1, -1) + ' ' + 'c0=' + Cell2(1, 1, 0) + ' ' + 'c1=' + Cell2(1, 1, 1) + ' ' + 'c2=' + Cell2(1, 1, 2));
        O.Observe('n1 i1 form3', 'c-1=' + Cell3(1, 1, -1) + ' ' + 'c0=' + Cell3(1, 1, 0) + ' ' + 'c1=' + Cell3(1, 1, 1) + ' ' + 'c2=' + Cell3(1, 1, 2));
        O.Observe('n1 i2 form2', 'c-1=' + Cell2(1, 2, -1) + ' ' + 'c0=' + Cell2(1, 2, 0) + ' ' + 'c1=' + Cell2(1, 2, 1) + ' ' + 'c2=' + Cell2(1, 2, 2));
        O.Observe('n1 i2 form3', 'c-1=' + Cell3(1, 2, -1) + ' ' + 'c0=' + Cell3(1, 2, 0) + ' ' + 'c1=' + Cell3(1, 2, 1) + ' ' + 'c2=' + Cell3(1, 2, 2));
        O.Observe('n1 i3 form2', 'c-1=' + Cell2(1, 3, -1) + ' ' + 'c0=' + Cell2(1, 3, 0) + ' ' + 'c1=' + Cell2(1, 3, 1) + ' ' + 'c2=' + Cell2(1, 3, 2));
        O.Observe('n1 i3 form3', 'c-1=' + Cell3(1, 3, -1) + ' ' + 'c0=' + Cell3(1, 3, 0) + ' ' + 'c1=' + Cell3(1, 3, 1) + ' ' + 'c2=' + Cell3(1, 3, 2));
        O.Observe('errors', ErrList());
        O.Expect('n1 i-1 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1');
        O.Expect('n1 i-1 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1');
        O.Expect('n1 i0 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1');
        O.Expect('n1 i0 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1');
        O.Expect('n1 i1 form2', 'c-1=E1 c0=N0 c1=N1[1.5-1.5] c2=E2');
        O.Expect('n1 i1 form3', 'c-1=FE1 r=1 c0=T0 c1=T1[1.5-1.5] c2=FE2 r=1');
        O.Expect('n1 i2 form2', 'c-1=E1 c0=N0 c1=E2 c2=E2');
        O.Expect('n1 i2 form3', 'c-1=FE1 r=1 c0=T0 c1=FE2 r=1 c2=FE2 r=1');
        O.Expect('n1 i3 form2', 'c-1=E1 c0=E2 c1=E2 c2=E2');
        O.Expect('n1 i3 form3', 'c-1=FE1 r=1 c0=FE2 r=1 c1=FE2 r=1 c2=FE2 r=1');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=Argument: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure GetRange_Decimal_N2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('n2 i-1 form2', 'c-1=' + Cell2(2, -1, -1) + ' ' + 'c0=' + Cell2(2, -1, 0) + ' ' + 'c1=' + Cell2(2, -1, 1) + ' ' + 'c2=' + Cell2(2, -1, 2) + ' ' + 'c3=' + Cell2(2, -1, 3));
        O.Observe('n2 i-1 form3', 'c-1=' + Cell3(2, -1, -1) + ' ' + 'c0=' + Cell3(2, -1, 0) + ' ' + 'c1=' + Cell3(2, -1, 1) + ' ' + 'c2=' + Cell3(2, -1, 2) + ' ' + 'c3=' + Cell3(2, -1, 3));
        O.Observe('n2 i0 form2', 'c-1=' + Cell2(2, 0, -1) + ' ' + 'c0=' + Cell2(2, 0, 0) + ' ' + 'c1=' + Cell2(2, 0, 1) + ' ' + 'c2=' + Cell2(2, 0, 2) + ' ' + 'c3=' + Cell2(2, 0, 3));
        O.Observe('n2 i0 form3', 'c-1=' + Cell3(2, 0, -1) + ' ' + 'c0=' + Cell3(2, 0, 0) + ' ' + 'c1=' + Cell3(2, 0, 1) + ' ' + 'c2=' + Cell3(2, 0, 2) + ' ' + 'c3=' + Cell3(2, 0, 3));
        O.Observe('n2 i1 form2', 'c-1=' + Cell2(2, 1, -1) + ' ' + 'c0=' + Cell2(2, 1, 0) + ' ' + 'c1=' + Cell2(2, 1, 1) + ' ' + 'c2=' + Cell2(2, 1, 2) + ' ' + 'c3=' + Cell2(2, 1, 3));
        O.Observe('n2 i1 form3', 'c-1=' + Cell3(2, 1, -1) + ' ' + 'c0=' + Cell3(2, 1, 0) + ' ' + 'c1=' + Cell3(2, 1, 1) + ' ' + 'c2=' + Cell3(2, 1, 2) + ' ' + 'c3=' + Cell3(2, 1, 3));
        O.Observe('n2 i2 form2', 'c-1=' + Cell2(2, 2, -1) + ' ' + 'c0=' + Cell2(2, 2, 0) + ' ' + 'c1=' + Cell2(2, 2, 1) + ' ' + 'c2=' + Cell2(2, 2, 2) + ' ' + 'c3=' + Cell2(2, 2, 3));
        O.Observe('n2 i2 form3', 'c-1=' + Cell3(2, 2, -1) + ' ' + 'c0=' + Cell3(2, 2, 0) + ' ' + 'c1=' + Cell3(2, 2, 1) + ' ' + 'c2=' + Cell3(2, 2, 2) + ' ' + 'c3=' + Cell3(2, 2, 3));
        O.Observe('n2 i3 form2', 'c-1=' + Cell2(2, 3, -1) + ' ' + 'c0=' + Cell2(2, 3, 0) + ' ' + 'c1=' + Cell2(2, 3, 1) + ' ' + 'c2=' + Cell2(2, 3, 2) + ' ' + 'c3=' + Cell2(2, 3, 3));
        O.Observe('n2 i3 form3', 'c-1=' + Cell3(2, 3, -1) + ' ' + 'c0=' + Cell3(2, 3, 0) + ' ' + 'c1=' + Cell3(2, 3, 1) + ' ' + 'c2=' + Cell3(2, 3, 2) + ' ' + 'c3=' + Cell3(2, 3, 3));
        O.Observe('n2 i4 form2', 'c-1=' + Cell2(2, 4, -1) + ' ' + 'c0=' + Cell2(2, 4, 0) + ' ' + 'c1=' + Cell2(2, 4, 1) + ' ' + 'c2=' + Cell2(2, 4, 2) + ' ' + 'c3=' + Cell2(2, 4, 3));
        O.Observe('n2 i4 form3', 'c-1=' + Cell3(2, 4, -1) + ' ' + 'c0=' + Cell3(2, 4, 0) + ' ' + 'c1=' + Cell3(2, 4, 1) + ' ' + 'c2=' + Cell3(2, 4, 2) + ' ' + 'c3=' + Cell3(2, 4, 3));
        O.Observe('errors', ErrList());
        O.Expect('n2 i-1 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1 c3=E1');
        O.Expect('n2 i-1 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1 c3=FE1 r=1');
        O.Expect('n2 i0 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1 c3=E1');
        O.Expect('n2 i0 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1 c3=FE1 r=1');
        O.Expect('n2 i1 form2', 'c-1=E1 c0=N0 c1=N1[1.5-1.5] c2=N2[1.5-2.5] c3=E2');
        O.Expect('n2 i1 form3', 'c-1=FE1 r=1 c0=T0 c1=T1[1.5-1.5] c2=T2[1.5-2.5] c3=FE2 r=1');
        O.Expect('n2 i2 form2', 'c-1=E1 c0=N0 c1=N1[2.5-2.5] c2=E2 c3=E2');
        O.Expect('n2 i2 form3', 'c-1=FE1 r=1 c0=T0 c1=T1[2.5-2.5] c2=FE2 r=1 c3=FE2 r=1');
        O.Expect('n2 i3 form2', 'c-1=E1 c0=N0 c1=E2 c2=E2 c3=E2');
        O.Expect('n2 i3 form3', 'c-1=FE1 r=1 c0=T0 c1=FE2 r=1 c2=FE2 r=1 c3=FE2 r=1');
        O.Expect('n2 i4 form2', 'c-1=E1 c0=E2 c1=E2 c2=E2 c3=E2');
        O.Expect('n2 i4 form3', 'c-1=FE1 r=1 c0=FE2 r=1 c1=FE2 r=1 c2=FE2 r=1 c3=FE2 r=1');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=Argument: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



    [Test]
    procedure GetRange_Decimal_N5()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('n5 i-1 form2', 'c-1=' + Cell2(5, -1, -1) + ' ' + 'c0=' + Cell2(5, -1, 0) + ' ' + 'c1=' + Cell2(5, -1, 1) + ' ' + 'c2=' + Cell2(5, -1, 2) + ' ' + 'c5=' + Cell2(5, -1, 5) + ' ' + 'c6=' + Cell2(5, -1, 6));
        O.Observe('n5 i-1 form3', 'c-1=' + Cell3(5, -1, -1) + ' ' + 'c0=' + Cell3(5, -1, 0) + ' ' + 'c1=' + Cell3(5, -1, 1) + ' ' + 'c2=' + Cell3(5, -1, 2) + ' ' + 'c5=' + Cell3(5, -1, 5) + ' ' + 'c6=' + Cell3(5, -1, 6));
        O.Observe('n5 i0 form2', 'c-1=' + Cell2(5, 0, -1) + ' ' + 'c0=' + Cell2(5, 0, 0) + ' ' + 'c1=' + Cell2(5, 0, 1) + ' ' + 'c2=' + Cell2(5, 0, 2) + ' ' + 'c5=' + Cell2(5, 0, 5) + ' ' + 'c6=' + Cell2(5, 0, 6));
        O.Observe('n5 i0 form3', 'c-1=' + Cell3(5, 0, -1) + ' ' + 'c0=' + Cell3(5, 0, 0) + ' ' + 'c1=' + Cell3(5, 0, 1) + ' ' + 'c2=' + Cell3(5, 0, 2) + ' ' + 'c5=' + Cell3(5, 0, 5) + ' ' + 'c6=' + Cell3(5, 0, 6));
        O.Observe('n5 i1 form2', 'c-1=' + Cell2(5, 1, -1) + ' ' + 'c0=' + Cell2(5, 1, 0) + ' ' + 'c1=' + Cell2(5, 1, 1) + ' ' + 'c2=' + Cell2(5, 1, 2) + ' ' + 'c5=' + Cell2(5, 1, 5) + ' ' + 'c6=' + Cell2(5, 1, 6));
        O.Observe('n5 i1 form3', 'c-1=' + Cell3(5, 1, -1) + ' ' + 'c0=' + Cell3(5, 1, 0) + ' ' + 'c1=' + Cell3(5, 1, 1) + ' ' + 'c2=' + Cell3(5, 1, 2) + ' ' + 'c5=' + Cell3(5, 1, 5) + ' ' + 'c6=' + Cell3(5, 1, 6));
        O.Observe('n5 i2 form2', 'c-1=' + Cell2(5, 2, -1) + ' ' + 'c0=' + Cell2(5, 2, 0) + ' ' + 'c1=' + Cell2(5, 2, 1) + ' ' + 'c2=' + Cell2(5, 2, 2) + ' ' + 'c5=' + Cell2(5, 2, 5) + ' ' + 'c6=' + Cell2(5, 2, 6));
        O.Observe('n5 i2 form3', 'c-1=' + Cell3(5, 2, -1) + ' ' + 'c0=' + Cell3(5, 2, 0) + ' ' + 'c1=' + Cell3(5, 2, 1) + ' ' + 'c2=' + Cell3(5, 2, 2) + ' ' + 'c5=' + Cell3(5, 2, 5) + ' ' + 'c6=' + Cell3(5, 2, 6));
        O.Observe('n5 i5 form2', 'c-1=' + Cell2(5, 5, -1) + ' ' + 'c0=' + Cell2(5, 5, 0) + ' ' + 'c1=' + Cell2(5, 5, 1) + ' ' + 'c2=' + Cell2(5, 5, 2) + ' ' + 'c5=' + Cell2(5, 5, 5) + ' ' + 'c6=' + Cell2(5, 5, 6));
        O.Observe('n5 i5 form3', 'c-1=' + Cell3(5, 5, -1) + ' ' + 'c0=' + Cell3(5, 5, 0) + ' ' + 'c1=' + Cell3(5, 5, 1) + ' ' + 'c2=' + Cell3(5, 5, 2) + ' ' + 'c5=' + Cell3(5, 5, 5) + ' ' + 'c6=' + Cell3(5, 5, 6));
        O.Observe('n5 i6 form2', 'c-1=' + Cell2(5, 6, -1) + ' ' + 'c0=' + Cell2(5, 6, 0) + ' ' + 'c1=' + Cell2(5, 6, 1) + ' ' + 'c2=' + Cell2(5, 6, 2) + ' ' + 'c5=' + Cell2(5, 6, 5) + ' ' + 'c6=' + Cell2(5, 6, 6));
        O.Observe('n5 i6 form3', 'c-1=' + Cell3(5, 6, -1) + ' ' + 'c0=' + Cell3(5, 6, 0) + ' ' + 'c1=' + Cell3(5, 6, 1) + ' ' + 'c2=' + Cell3(5, 6, 2) + ' ' + 'c5=' + Cell3(5, 6, 5) + ' ' + 'c6=' + Cell3(5, 6, 6));
        O.Observe('n5 i7 form2', 'c-1=' + Cell2(5, 7, -1) + ' ' + 'c0=' + Cell2(5, 7, 0) + ' ' + 'c1=' + Cell2(5, 7, 1) + ' ' + 'c2=' + Cell2(5, 7, 2) + ' ' + 'c5=' + Cell2(5, 7, 5) + ' ' + 'c6=' + Cell2(5, 7, 6));
        O.Observe('n5 i7 form3', 'c-1=' + Cell3(5, 7, -1) + ' ' + 'c0=' + Cell3(5, 7, 0) + ' ' + 'c1=' + Cell3(5, 7, 1) + ' ' + 'c2=' + Cell3(5, 7, 2) + ' ' + 'c5=' + Cell3(5, 7, 5) + ' ' + 'c6=' + Cell3(5, 7, 6));
        O.Observe('errors', ErrList());
        O.Expect('n5 i-1 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1 c5=E1 c6=E1');
        O.Expect('n5 i-1 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1 c5=FE1 r=1 c6=FE1 r=1');
        O.Expect('n5 i0 form2', 'c-1=E1 c0=E1 c1=E1 c2=E1 c5=E1 c6=E1');
        O.Expect('n5 i0 form3', 'c-1=FE1 r=1 c0=FE1 r=1 c1=FE1 r=1 c2=FE1 r=1 c5=FE1 r=1 c6=FE1 r=1');
        O.Expect('n5 i1 form2', 'c-1=E1 c0=N0 c1=N1[1.5-1.5] c2=N2[1.5-2.5] c5=N5[1.5-5.5] c6=E2');
        O.Expect('n5 i1 form3', 'c-1=FE1 r=1 c0=T0 c1=T1[1.5-1.5] c2=T2[1.5-2.5] c5=T5[1.5-5.5] c6=FE2 r=1');
        O.Expect('n5 i2 form2', 'c-1=E1 c0=N0 c1=N1[2.5-2.5] c2=N2[2.5-3.5] c5=E2 c6=E2');
        O.Expect('n5 i2 form3', 'c-1=FE1 r=1 c0=T0 c1=T1[2.5-2.5] c2=T2[2.5-3.5] c5=FE2 r=1 c6=FE2 r=1');
        O.Expect('n5 i5 form2', 'c-1=E1 c0=N0 c1=N1[5.5-5.5] c2=E2 c5=E2 c6=E2');
        O.Expect('n5 i5 form3', 'c-1=FE1 r=1 c0=T0 c1=T1[5.5-5.5] c2=FE2 r=1 c5=FE2 r=1 c6=FE2 r=1');
        O.Expect('n5 i6 form2', 'c-1=E1 c0=N0 c1=E2 c2=E2 c5=E2 c6=E2');
        O.Expect('n5 i6 form3', 'c-1=FE1 r=1 c0=T0 c1=FE2 r=1 c2=FE2 r=1 c5=FE2 r=1 c6=FE2 r=1');
        O.Expect('n5 i7 form2', 'c-1=E1 c0=E2 c1=E2 c2=E2 c5=E2 c6=E2');
        O.Expect('n5 i7 form3', 'c-1=FE1 r=1 c0=FE2 r=1 c1=FE2 r=1 c2=FE2 r=1 c5=FE2 r=1 c6=FE2 r=1');
        O.Expect('errors', 'E1=ArgumentOutOfRange: An invalid argument was passed to a ''List'' data type method. | E2=Argument: An invalid argument was passed to a ''List'' data type method. | ');
        O.Verify();
    end;



}
