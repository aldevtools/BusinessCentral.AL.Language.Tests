// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-string-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10206, runner pull request 10209. Readings are identical on 27.5, 28.5 and 29.0.
// Facts: Format(Value, Length, FormatString) with <Standard Format,N> and an invalid format code (<Foo>, <Number,x>, an unclosed <Number>) in the same
//        string, both orders, N 0..10, also lower and upper case code names, on Boolean, Integer, Decimal and Date, Length 0 and 5, GlobalLanguage 1033
//        and 1031 (N 2 and 5): see the observations. Format(Value, 0, N) with N outside the standard formats (11, -1, 99) compiles, also as a
//        literal. The error text carries the format string after the backslash; it is shown as <fmt> here.
// BC versions: 27, 28, 29

codeunit 77793 "LT Format Std Invalid"
{
    Subtype = Test;

    var
        Errs: List of [Text];
        CurFmt: Text;

    local procedure Tag(): Text
    var
        S: Text;
        I: Integer;
    begin
        S := GetLastErrorCode() + ': ' + GetLastErrorText().Replace(CurFmt, '<fmt>');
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

    [TryFunction]
    local procedure TryFB(V: Boolean; Len: Integer; S: Text; var R: Text)
    begin
        R := Format(V, Len, S);
    end;

    local procedure FB(V: Boolean; Len: Integer; S: Text): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := S;
        if TryFB(V, Len, S, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryNB(V: Boolean; Len: Integer; N: Integer; var R: Text)
    begin
        R := Format(V, Len, N);
    end;

    local procedure NB(V: Boolean; Len: Integer; N: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := 'FMTNONE';
        if TryNB(V, Len, N, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryFI(V: Integer; Len: Integer; S: Text; var R: Text)
    begin
        R := Format(V, Len, S);
    end;

    local procedure FI(V: Integer; Len: Integer; S: Text): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := S;
        if TryFI(V, Len, S, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryNI(V: Integer; Len: Integer; N: Integer; var R: Text)
    begin
        R := Format(V, Len, N);
    end;

    local procedure NI(V: Integer; Len: Integer; N: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := 'FMTNONE';
        if TryNI(V, Len, N, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryFD(V: Decimal; Len: Integer; S: Text; var R: Text)
    begin
        R := Format(V, Len, S);
    end;

    local procedure FD(V: Decimal; Len: Integer; S: Text): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := S;
        if TryFD(V, Len, S, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryND(V: Decimal; Len: Integer; N: Integer; var R: Text)
    begin
        R := Format(V, Len, N);
    end;

    local procedure ND(V: Decimal; Len: Integer; N: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := 'FMTNONE';
        if TryND(V, Len, N, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryFDt(V: Date; Len: Integer; S: Text; var R: Text)
    begin
        R := Format(V, Len, S);
    end;

    local procedure FDt(V: Date; Len: Integer; S: Text): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := S;
        if TryFDt(V, Len, S, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [TryFunction]
    local procedure TryNDt(V: Date; Len: Integer; N: Integer; var R: Text)
    begin
        R := Format(V, Len, N);
    end;

    local procedure NDt(V: Date; Len: Integer; N: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        CurFmt := 'FMTNONE';
        if TryNDt(V, Len, N, R) then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [Test]
    procedure Format_Boolean_1033_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,0> L0', FB(true, 0, '<Standard Format,0>') + ' ' + FB(false, 0, '<Standard Format,0>'));
        O.Observe('<Standard Format,0> L5', FB(true, 5, '<Standard Format,0>') + ' ' + FB(false, 5, '<Standard Format,0>'));
        O.Observe('<Standard Format,1> L0', FB(true, 0, '<Standard Format,1>') + ' ' + FB(false, 0, '<Standard Format,1>'));
        O.Observe('<Standard Format,1> L5', FB(true, 5, '<Standard Format,1>') + ' ' + FB(false, 5, '<Standard Format,1>'));
        O.Observe('<Standard Format,2> L0', FB(true, 0, '<Standard Format,2>') + ' ' + FB(false, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FB(true, 5, '<Standard Format,2>') + ' ' + FB(false, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,3> L0', FB(true, 0, '<Standard Format,3>') + ' ' + FB(false, 0, '<Standard Format,3>'));
        O.Observe('<Standard Format,3> L5', FB(true, 5, '<Standard Format,3>') + ' ' + FB(false, 5, '<Standard Format,3>'));
        O.Observe('<Standard Format,4> L0', FB(true, 0, '<Standard Format,4>') + ' ' + FB(false, 0, '<Standard Format,4>'));
        O.Observe('<Standard Format,4> L5', FB(true, 5, '<Standard Format,4>') + ' ' + FB(false, 5, '<Standard Format,4>'));
        O.Observe('<Standard Format,5> L0', FB(true, 0, '<Standard Format,5>') + ' ' + FB(false, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FB(true, 5, '<Standard Format,5>') + ' ' + FB(false, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,6> L0', FB(true, 0, '<Standard Format,6>') + ' ' + FB(false, 0, '<Standard Format,6>'));
        O.Observe('<Standard Format,6> L5', FB(true, 5, '<Standard Format,6>') + ' ' + FB(false, 5, '<Standard Format,6>'));
        O.Observe('<Standard Format,7> L0', FB(true, 0, '<Standard Format,7>') + ' ' + FB(false, 0, '<Standard Format,7>'));
        O.Observe('<Standard Format,7> L5', FB(true, 5, '<Standard Format,7>') + ' ' + FB(false, 5, '<Standard Format,7>'));
        O.Observe('<Standard Format,8> L0', FB(true, 0, '<Standard Format,8>') + ' ' + FB(false, 0, '<Standard Format,8>'));
        O.Observe('<Standard Format,8> L5', FB(true, 5, '<Standard Format,8>') + ' ' + FB(false, 5, '<Standard Format,8>'));
        O.Observe('<Standard Format,9> L0', FB(true, 0, '<Standard Format,9>') + ' ' + FB(false, 0, '<Standard Format,9>'));
        O.Observe('<Standard Format,9> L5', FB(true, 5, '<Standard Format,9>') + ' ' + FB(false, 5, '<Standard Format,9>'));
        O.Observe('<Standard Format,10> L0', FB(true, 0, '<Standard Format,10>') + ' ' + FB(false, 0, '<Standard Format,10>'));
        O.Observe('<Standard Format,10> L5', FB(true, 5, '<Standard Format,10>') + ' ' + FB(false, 5, '<Standard Format,10>'));
        O.Observe('<Standard Format,11> L0', FB(true, 0, '<Standard Format,11>') + ' ' + FB(false, 0, '<Standard Format,11>'));
        O.Observe('<Standard Format,11> L5', FB(true, 5, '<Standard Format,11>') + ' ' + FB(false, 5, '<Standard Format,11>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,0> L0', '[Yes] [No]');
        O.Expect('<Standard Format,0> L5', '[Yes  ] [No   ]');
        O.Expect('<Standard Format,1> L0', '[Yes] [No]');
        O.Expect('<Standard Format,1> L5', '[Yes  ] [No   ]');
        O.Expect('<Standard Format,2> L0', '[1] [0]');
        O.Expect('<Standard Format,2> L5', '[1    ] [0    ]');
        O.Expect('<Standard Format,3> L0', 'E1 E1');
        O.Expect('<Standard Format,3> L5', 'E1 E1');
        O.Expect('<Standard Format,4> L0', 'E2 E2');
        O.Expect('<Standard Format,4> L5', 'E2 E2');
        O.Expect('<Standard Format,5> L0', 'E3 E3');
        O.Expect('<Standard Format,5> L5', 'E3 E3');
        O.Expect('<Standard Format,6> L0', 'E4 E4');
        O.Expect('<Standard Format,6> L5', 'E4 E4');
        O.Expect('<Standard Format,7> L0', 'E5 E5');
        O.Expect('<Standard Format,7> L5', 'E5 E5');
        O.Expect('<Standard Format,8> L0', 'E6 E6');
        O.Expect('<Standard Format,8> L5', 'E6 E6');
        O.Expect('<Standard Format,9> L0', '[true] [false]');
        O.Expect('<Standard Format,9> L5', '[true ] [false]');
        O.Expect('<Standard Format,10> L0', 'E7 E7');
        O.Expect('<Standard Format,10> L5', 'E7 E7');
        O.Expect('<Standard Format,11> L0', 'E8 E8');
        O.Expect('<Standard Format,11> L5', 'E8 E8');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 3 does not exist for the type ''Char''. | E2=InvalidStandardFormat: Standard format number 4 does not exist for the type ''Char''. | E3=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Char''. | E4=InvalidStandardFormat: Standard format number 6 does not exist for the type ''Char''. | E5=InvalidStandardFormat: Standard format number 7 does not exist for the type ''Char''. | E6=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Char''. | E7=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Char''. | E8=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Char''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1033_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,99> L0', FB(true, 0, '<Standard Format,99>') + ' ' + FB(false, 0, '<Standard Format,99>'));
        O.Observe('<Standard Format,99> L5', FB(true, 5, '<Standard Format,99>') + ' ' + FB(false, 5, '<Standard Format,99>'));
        O.Observe('<Standard Format,0><Foo> L0', FB(true, 0, '<Standard Format,0><Foo>') + ' ' + FB(false, 0, '<Standard Format,0><Foo>'));
        O.Observe('<Standard Format,0><Foo> L5', FB(true, 5, '<Standard Format,0><Foo>') + ' ' + FB(false, 5, '<Standard Format,0><Foo>'));
        O.Observe('<Foo><Standard Format,0> L0', FB(true, 0, '<Foo><Standard Format,0>') + ' ' + FB(false, 0, '<Foo><Standard Format,0>'));
        O.Observe('<Foo><Standard Format,0> L5', FB(true, 5, '<Foo><Standard Format,0>') + ' ' + FB(false, 5, '<Foo><Standard Format,0>'));
        O.Observe('<Standard Format,1><Foo> L0', FB(true, 0, '<Standard Format,1><Foo>') + ' ' + FB(false, 0, '<Standard Format,1><Foo>'));
        O.Observe('<Standard Format,1><Foo> L5', FB(true, 5, '<Standard Format,1><Foo>') + ' ' + FB(false, 5, '<Standard Format,1><Foo>'));
        O.Observe('<Foo><Standard Format,1> L0', FB(true, 0, '<Foo><Standard Format,1>') + ' ' + FB(false, 0, '<Foo><Standard Format,1>'));
        O.Observe('<Foo><Standard Format,1> L5', FB(true, 5, '<Foo><Standard Format,1>') + ' ' + FB(false, 5, '<Foo><Standard Format,1>'));
        O.Observe('<Standard Format,2><Foo> L0', FB(true, 0, '<Standard Format,2><Foo>') + ' ' + FB(false, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FB(true, 5, '<Standard Format,2><Foo>') + ' ' + FB(false, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FB(true, 0, '<Foo><Standard Format,2>') + ' ' + FB(false, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FB(true, 5, '<Foo><Standard Format,2>') + ' ' + FB(false, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,3><Foo> L0', FB(true, 0, '<Standard Format,3><Foo>') + ' ' + FB(false, 0, '<Standard Format,3><Foo>'));
        O.Observe('<Standard Format,3><Foo> L5', FB(true, 5, '<Standard Format,3><Foo>') + ' ' + FB(false, 5, '<Standard Format,3><Foo>'));
        O.Observe('<Foo><Standard Format,3> L0', FB(true, 0, '<Foo><Standard Format,3>') + ' ' + FB(false, 0, '<Foo><Standard Format,3>'));
        O.Observe('<Foo><Standard Format,3> L5', FB(true, 5, '<Foo><Standard Format,3>') + ' ' + FB(false, 5, '<Foo><Standard Format,3>'));
        O.Observe('<Standard Format,4><Foo> L0', FB(true, 0, '<Standard Format,4><Foo>') + ' ' + FB(false, 0, '<Standard Format,4><Foo>'));
        O.Observe('<Standard Format,4><Foo> L5', FB(true, 5, '<Standard Format,4><Foo>') + ' ' + FB(false, 5, '<Standard Format,4><Foo>'));
        O.Observe('<Foo><Standard Format,4> L0', FB(true, 0, '<Foo><Standard Format,4>') + ' ' + FB(false, 0, '<Foo><Standard Format,4>'));
        O.Observe('<Foo><Standard Format,4> L5', FB(true, 5, '<Foo><Standard Format,4>') + ' ' + FB(false, 5, '<Foo><Standard Format,4>'));
        O.Observe('<Standard Format,5><Foo> L0', FB(true, 0, '<Standard Format,5><Foo>') + ' ' + FB(false, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FB(true, 5, '<Standard Format,5><Foo>') + ' ' + FB(false, 5, '<Standard Format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,99> L0', 'E1 E1');
        O.Expect('<Standard Format,99> L5', 'E1 E1');
        O.Expect('<Standard Format,0><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,0><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,0> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,0> L5', 'E2 E2');
        O.Expect('<Standard Format,1><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,1><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,1> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,1> L5', 'E2 E2');
        O.Expect('<Standard Format,2><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,2><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,2> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,2> L5', 'E2 E2');
        O.Expect('<Standard Format,3><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,3><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,3> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,3> L5', 'E2 E2');
        O.Expect('<Standard Format,4><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,4><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,4> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,4> L5', 'E2 E2');
        O.Expect('<Standard Format,5><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,5><Foo> L5', 'E2 E2');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 99 does not exist for the type ''Char''. | E2=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1033_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><Standard Format,5> L0', FB(true, 0, '<Foo><Standard Format,5>') + ' ' + FB(false, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FB(true, 5, '<Foo><Standard Format,5>') + ' ' + FB(false, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,6><Foo> L0', FB(true, 0, '<Standard Format,6><Foo>') + ' ' + FB(false, 0, '<Standard Format,6><Foo>'));
        O.Observe('<Standard Format,6><Foo> L5', FB(true, 5, '<Standard Format,6><Foo>') + ' ' + FB(false, 5, '<Standard Format,6><Foo>'));
        O.Observe('<Foo><Standard Format,6> L0', FB(true, 0, '<Foo><Standard Format,6>') + ' ' + FB(false, 0, '<Foo><Standard Format,6>'));
        O.Observe('<Foo><Standard Format,6> L5', FB(true, 5, '<Foo><Standard Format,6>') + ' ' + FB(false, 5, '<Foo><Standard Format,6>'));
        O.Observe('<Standard Format,7><Foo> L0', FB(true, 0, '<Standard Format,7><Foo>') + ' ' + FB(false, 0, '<Standard Format,7><Foo>'));
        O.Observe('<Standard Format,7><Foo> L5', FB(true, 5, '<Standard Format,7><Foo>') + ' ' + FB(false, 5, '<Standard Format,7><Foo>'));
        O.Observe('<Foo><Standard Format,7> L0', FB(true, 0, '<Foo><Standard Format,7>') + ' ' + FB(false, 0, '<Foo><Standard Format,7>'));
        O.Observe('<Foo><Standard Format,7> L5', FB(true, 5, '<Foo><Standard Format,7>') + ' ' + FB(false, 5, '<Foo><Standard Format,7>'));
        O.Observe('<Standard Format,8><Foo> L0', FB(true, 0, '<Standard Format,8><Foo>') + ' ' + FB(false, 0, '<Standard Format,8><Foo>'));
        O.Observe('<Standard Format,8><Foo> L5', FB(true, 5, '<Standard Format,8><Foo>') + ' ' + FB(false, 5, '<Standard Format,8><Foo>'));
        O.Observe('<Foo><Standard Format,8> L0', FB(true, 0, '<Foo><Standard Format,8>') + ' ' + FB(false, 0, '<Foo><Standard Format,8>'));
        O.Observe('<Foo><Standard Format,8> L5', FB(true, 5, '<Foo><Standard Format,8>') + ' ' + FB(false, 5, '<Foo><Standard Format,8>'));
        O.Observe('<Standard Format,9><Foo> L0', FB(true, 0, '<Standard Format,9><Foo>') + ' ' + FB(false, 0, '<Standard Format,9><Foo>'));
        O.Observe('<Standard Format,9><Foo> L5', FB(true, 5, '<Standard Format,9><Foo>') + ' ' + FB(false, 5, '<Standard Format,9><Foo>'));
        O.Observe('<Foo><Standard Format,9> L0', FB(true, 0, '<Foo><Standard Format,9>') + ' ' + FB(false, 0, '<Foo><Standard Format,9>'));
        O.Observe('<Foo><Standard Format,9> L5', FB(true, 5, '<Foo><Standard Format,9>') + ' ' + FB(false, 5, '<Foo><Standard Format,9>'));
        O.Observe('<Standard Format,10><Foo> L0', FB(true, 0, '<Standard Format,10><Foo>') + ' ' + FB(false, 0, '<Standard Format,10><Foo>'));
        O.Observe('<Standard Format,10><Foo> L5', FB(true, 5, '<Standard Format,10><Foo>') + ' ' + FB(false, 5, '<Standard Format,10><Foo>'));
        O.Observe('<Foo><Standard Format,10> L0', FB(true, 0, '<Foo><Standard Format,10>') + ' ' + FB(false, 0, '<Foo><Standard Format,10>'));
        O.Observe('<Foo><Standard Format,10> L5', FB(true, 5, '<Foo><Standard Format,10>') + ' ' + FB(false, 5, '<Foo><Standard Format,10>'));
        O.Observe('<Standard Format,2><Number,x> L0', FB(true, 0, '<Standard Format,2><Number,x>') + ' ' + FB(false, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FB(true, 5, '<Standard Format,2><Number,x>') + ' ' + FB(false, 5, '<Standard Format,2><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,6><Foo> L0', 'E1 E1');
        O.Expect('<Standard Format,6><Foo> L5', 'E1 E1');
        O.Expect('<Foo><Standard Format,6> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,6> L5', 'E1 E1');
        O.Expect('<Standard Format,7><Foo> L0', 'E1 E1');
        O.Expect('<Standard Format,7><Foo> L5', 'E1 E1');
        O.Expect('<Foo><Standard Format,7> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,7> L5', 'E1 E1');
        O.Expect('<Standard Format,8><Foo> L0', 'E1 E1');
        O.Expect('<Standard Format,8><Foo> L5', 'E1 E1');
        O.Expect('<Foo><Standard Format,8> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,8> L5', 'E1 E1');
        O.Expect('<Standard Format,9><Foo> L0', 'E1 E1');
        O.Expect('<Standard Format,9><Foo> L5', 'E1 E1');
        O.Expect('<Foo><Standard Format,9> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,9> L5', 'E1 E1');
        O.Expect('<Standard Format,10><Foo> L0', 'E1 E1');
        O.Expect('<Standard Format,10><Foo> L5', 'E1 E1');
        O.Expect('<Foo><Standard Format,10> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,10> L5', 'E1 E1');
        O.Expect('<Standard Format,2><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,2><Number,x> L5', 'E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1033_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,2> L0', FB(true, 0, '<Number,x><Standard Format,2>') + ' ' + FB(false, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FB(true, 5, '<Number,x><Standard Format,2>') + ' ' + FB(false, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FB(true, 0, '<Standard Format,2><Month>') + ' ' + FB(false, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FB(true, 5, '<Standard Format,2><Month>') + ' ' + FB(false, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FB(true, 0, '<Month><Standard Format,2>') + ' ' + FB(false, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FB(true, 5, '<Month><Standard Format,2>') + ' ' + FB(false, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FB(true, 0, '<Standard Format,2><Number') + ' ' + FB(false, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FB(true, 5, '<Standard Format,2><Number') + ' ' + FB(false, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FB(true, 0, '<Number<Standard Format,2>') + ' ' + FB(false, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FB(true, 5, '<Number<Standard Format,2>') + ' ' + FB(false, 5, '<Number<Standard Format,2>'));
        O.Observe('<Standard Format,5><Number,x> L0', FB(true, 0, '<Standard Format,5><Number,x>') + ' ' + FB(false, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FB(true, 5, '<Standard Format,5><Number,x>') + ' ' + FB(false, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FB(true, 0, '<Number,x><Standard Format,5>') + ' ' + FB(false, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FB(true, 5, '<Number,x><Standard Format,5>') + ' ' + FB(false, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FB(true, 0, '<Standard Format,5><Month>') + ' ' + FB(false, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FB(true, 5, '<Standard Format,5><Month>') + ' ' + FB(false, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FB(true, 0, '<Month><Standard Format,5>') + ' ' + FB(false, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FB(true, 5, '<Month><Standard Format,5>') + ' ' + FB(false, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FB(true, 0, '<Standard Format,5><Number') + ' ' + FB(false, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FB(true, 5, '<Standard Format,5><Number') + ' ' + FB(false, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FB(true, 0, '<Number<Standard Format,5>') + ' ' + FB(false, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FB(true, 5, '<Number<Standard Format,5>') + ' ' + FB(false, 5, '<Number<Standard Format,5>'));
        O.Observe('<Standard Format,6><Number,x> L0', FB(true, 0, '<Standard Format,6><Number,x>') + ' ' + FB(false, 0, '<Standard Format,6><Number,x>'));
        O.Observe('<Standard Format,6><Number,x> L5', FB(true, 5, '<Standard Format,6><Number,x>') + ' ' + FB(false, 5, '<Standard Format,6><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,2> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,2> L5', 'E1 E1');
        O.Expect('<Standard Format,2><Month> L0', 'E1 E1');
        O.Expect('<Standard Format,2><Month> L5', 'E1 E1');
        O.Expect('<Month><Standard Format,2> L0', 'E1 E1');
        O.Expect('<Month><Standard Format,2> L5', 'E1 E1');
        O.Expect('<Standard Format,2><Number L0', 'E1 E1');
        O.Expect('<Standard Format,2><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,2> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,2> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Month> L0', 'E1 E1');
        O.Expect('<Standard Format,5><Month> L5', 'E1 E1');
        O.Expect('<Month><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Month><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,6><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,6><Number,x> L5', 'E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1033_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,6> L0', FB(true, 0, '<Number,x><Standard Format,6>') + ' ' + FB(false, 0, '<Number,x><Standard Format,6>'));
        O.Observe('<Number,x><Standard Format,6> L5', FB(true, 5, '<Number,x><Standard Format,6>') + ' ' + FB(false, 5, '<Number,x><Standard Format,6>'));
        O.Observe('<Standard Format,6><Month> L0', FB(true, 0, '<Standard Format,6><Month>') + ' ' + FB(false, 0, '<Standard Format,6><Month>'));
        O.Observe('<Standard Format,6><Month> L5', FB(true, 5, '<Standard Format,6><Month>') + ' ' + FB(false, 5, '<Standard Format,6><Month>'));
        O.Observe('<Month><Standard Format,6> L0', FB(true, 0, '<Month><Standard Format,6>') + ' ' + FB(false, 0, '<Month><Standard Format,6>'));
        O.Observe('<Month><Standard Format,6> L5', FB(true, 5, '<Month><Standard Format,6>') + ' ' + FB(false, 5, '<Month><Standard Format,6>'));
        O.Observe('<Standard Format,6><Number L0', FB(true, 0, '<Standard Format,6><Number') + ' ' + FB(false, 0, '<Standard Format,6><Number'));
        O.Observe('<Standard Format,6><Number L5', FB(true, 5, '<Standard Format,6><Number') + ' ' + FB(false, 5, '<Standard Format,6><Number'));
        O.Observe('<Number<Standard Format,6> L0', FB(true, 0, '<Number<Standard Format,6>') + ' ' + FB(false, 0, '<Number<Standard Format,6>'));
        O.Observe('<Number<Standard Format,6> L5', FB(true, 5, '<Number<Standard Format,6>') + ' ' + FB(false, 5, '<Number<Standard Format,6>'));
        O.Observe('<standard format,2> L0', FB(true, 0, '<standard format,2>') + ' ' + FB(false, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FB(true, 5, '<standard format,2>') + ' ' + FB(false, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FB(true, 0, '<standard format,2><Foo>') + ' ' + FB(false, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FB(true, 5, '<standard format,2><Foo>') + ' ' + FB(false, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FB(true, 0, '<Foo><standard format,2>') + ' ' + FB(false, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FB(true, 5, '<Foo><standard format,2>') + ' ' + FB(false, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FB(true, 0, '<standard format,2><Month>') + ' ' + FB(false, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FB(true, 5, '<standard format,2><Month>') + ' ' + FB(false, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FB(true, 0, '<Month><standard format,2>') + ' ' + FB(false, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FB(true, 5, '<Month><standard format,2>') + ' ' + FB(false, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FB(true, 0, '<standard format,5>') + ' ' + FB(false, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FB(true, 5, '<standard format,5>') + ' ' + FB(false, 5, '<standard format,5>'));
        O.Observe('<standard format,5><Foo> L0', FB(true, 0, '<standard format,5><Foo>') + ' ' + FB(false, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FB(true, 5, '<standard format,5><Foo>') + ' ' + FB(false, 5, '<standard format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,6> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,6> L5', 'E1 E1');
        O.Expect('<Standard Format,6><Month> L0', 'E1 E1');
        O.Expect('<Standard Format,6><Month> L5', 'E1 E1');
        O.Expect('<Month><Standard Format,6> L0', 'E1 E1');
        O.Expect('<Month><Standard Format,6> L5', 'E1 E1');
        O.Expect('<Standard Format,6><Number L0', 'E1 E1');
        O.Expect('<Standard Format,6><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,6> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,6> L5', 'E1 E1');
        O.Expect('<standard format,2> L0', '[1] [0]');
        O.Expect('<standard format,2> L5', '[1    ] [0    ]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1');
        O.Expect('<standard format,2><Month> L0', 'E1 E1');
        O.Expect('<standard format,2><Month> L5', 'E1 E1');
        O.Expect('<Month><standard format,2> L0', 'E1 E1');
        O.Expect('<Month><standard format,2> L5', 'E1 E1');
        O.Expect('<standard format,5> L0', 'E2 E2');
        O.Expect('<standard format,5> L5', 'E2 E2');
        O.Expect('<standard format,5><Foo> L0', 'E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Char''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1033_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><standard format,5> L0', FB(true, 0, '<Foo><standard format,5>') + ' ' + FB(false, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FB(true, 5, '<Foo><standard format,5>') + ' ' + FB(false, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FB(true, 0, '<standard format,5><Month>') + ' ' + FB(false, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FB(true, 5, '<standard format,5><Month>') + ' ' + FB(false, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FB(true, 0, '<Month><standard format,5>') + ' ' + FB(false, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FB(true, 5, '<Month><standard format,5>') + ' ' + FB(false, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FB(true, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FB(false, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FB(true, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FB(false, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FB(true, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FB(false, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FB(true, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FB(false, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FB(true, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FB(false, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FB(true, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FB(false, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FB(true, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FB(false, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FB(true, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FB(false, 5, '<Standard Format,2><Standard Format,5>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><standard format,5> L0', 'E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1');
        O.Expect('<standard format,5><Month> L0', 'E1 E1');
        O.Expect('<standard format,5><Month> L5', 'E1 E1');
        O.Expect('<Month><standard format,5> L0', 'E1 E1');
        O.Expect('<Month><standard format,5> L5', 'E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', 'E2 E2');
        O.Expect('<Standard Format,5><Standard Format,2> L5', 'E2 E2');
        O.Expect('<Standard Format,2><Standard Format,5> L0', 'E3 E3');
        O.Expect('<Standard Format,2><Standard Format,5> L5', 'E3 E3');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Char''. | E3=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1031_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,2> L0', FB(true, 0, '<Standard Format,2>') + ' ' + FB(false, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FB(true, 5, '<Standard Format,2>') + ' ' + FB(false, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,5> L0', FB(true, 0, '<Standard Format,5>') + ' ' + FB(false, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FB(true, 5, '<Standard Format,5>') + ' ' + FB(false, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,2><Foo> L0', FB(true, 0, '<Standard Format,2><Foo>') + ' ' + FB(false, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FB(true, 5, '<Standard Format,2><Foo>') + ' ' + FB(false, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FB(true, 0, '<Foo><Standard Format,2>') + ' ' + FB(false, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FB(true, 5, '<Foo><Standard Format,2>') + ' ' + FB(false, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,5><Foo> L0', FB(true, 0, '<Standard Format,5><Foo>') + ' ' + FB(false, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FB(true, 5, '<Standard Format,5><Foo>') + ' ' + FB(false, 5, '<Standard Format,5><Foo>'));
        O.Observe('<Foo><Standard Format,5> L0', FB(true, 0, '<Foo><Standard Format,5>') + ' ' + FB(false, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FB(true, 5, '<Foo><Standard Format,5>') + ' ' + FB(false, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,2><Number,x> L0', FB(true, 0, '<Standard Format,2><Number,x>') + ' ' + FB(false, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FB(true, 5, '<Standard Format,2><Number,x>') + ' ' + FB(false, 5, '<Standard Format,2><Number,x>'));
        O.Observe('<Number,x><Standard Format,2> L0', FB(true, 0, '<Number,x><Standard Format,2>') + ' ' + FB(false, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FB(true, 5, '<Number,x><Standard Format,2>') + ' ' + FB(false, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FB(true, 0, '<Standard Format,2><Month>') + ' ' + FB(false, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FB(true, 5, '<Standard Format,2><Month>') + ' ' + FB(false, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FB(true, 0, '<Month><Standard Format,2>') + ' ' + FB(false, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FB(true, 5, '<Month><Standard Format,2>') + ' ' + FB(false, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FB(true, 0, '<Standard Format,2><Number') + ' ' + FB(false, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FB(true, 5, '<Standard Format,2><Number') + ' ' + FB(false, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FB(true, 0, '<Number<Standard Format,2>') + ' ' + FB(false, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FB(true, 5, '<Number<Standard Format,2>') + ' ' + FB(false, 5, '<Number<Standard Format,2>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,2> L0', '[1] [0]');
        O.Expect('<Standard Format,2> L5', '[1    ] [0    ]');
        O.Expect('<Standard Format,5> L0', 'E1 E1');
        O.Expect('<Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,2><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,2><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,2> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,2> L5', 'E2 E2');
        O.Expect('<Standard Format,5><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,5><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,5> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,5> L5', 'E2 E2');
        O.Expect('<Standard Format,2><Number,x> L0', 'E2 E2');
        O.Expect('<Standard Format,2><Number,x> L5', 'E2 E2');
        O.Expect('<Number,x><Standard Format,2> L0', 'E2 E2');
        O.Expect('<Number,x><Standard Format,2> L5', 'E2 E2');
        O.Expect('<Standard Format,2><Month> L0', 'E2 E2');
        O.Expect('<Standard Format,2><Month> L5', 'E2 E2');
        O.Expect('<Month><Standard Format,2> L0', 'E2 E2');
        O.Expect('<Month><Standard Format,2> L5', 'E2 E2');
        O.Expect('<Standard Format,2><Number L0', 'E2 E2');
        O.Expect('<Standard Format,2><Number L5', 'E2 E2');
        O.Expect('<Number<Standard Format,2> L0', 'E2 E2');
        O.Expect('<Number<Standard Format,2> L5', 'E2 E2');
        O.Expect('errors', 'E1=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden. | E2=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1031_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,5><Number,x> L0', FB(true, 0, '<Standard Format,5><Number,x>') + ' ' + FB(false, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FB(true, 5, '<Standard Format,5><Number,x>') + ' ' + FB(false, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FB(true, 0, '<Number,x><Standard Format,5>') + ' ' + FB(false, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FB(true, 5, '<Number,x><Standard Format,5>') + ' ' + FB(false, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FB(true, 0, '<Standard Format,5><Month>') + ' ' + FB(false, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FB(true, 5, '<Standard Format,5><Month>') + ' ' + FB(false, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FB(true, 0, '<Month><Standard Format,5>') + ' ' + FB(false, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FB(true, 5, '<Month><Standard Format,5>') + ' ' + FB(false, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FB(true, 0, '<Standard Format,5><Number') + ' ' + FB(false, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FB(true, 5, '<Standard Format,5><Number') + ' ' + FB(false, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FB(true, 0, '<Number<Standard Format,5>') + ' ' + FB(false, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FB(true, 5, '<Number<Standard Format,5>') + ' ' + FB(false, 5, '<Number<Standard Format,5>'));
        O.Observe('<standard format,2> L0', FB(true, 0, '<standard format,2>') + ' ' + FB(false, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FB(true, 5, '<standard format,2>') + ' ' + FB(false, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FB(true, 0, '<standard format,2><Foo>') + ' ' + FB(false, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FB(true, 5, '<standard format,2><Foo>') + ' ' + FB(false, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FB(true, 0, '<Foo><standard format,2>') + ' ' + FB(false, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FB(true, 5, '<Foo><standard format,2>') + ' ' + FB(false, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FB(true, 0, '<standard format,2><Month>') + ' ' + FB(false, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FB(true, 5, '<standard format,2><Month>') + ' ' + FB(false, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FB(true, 0, '<Month><standard format,2>') + ' ' + FB(false, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FB(true, 5, '<Month><standard format,2>') + ' ' + FB(false, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FB(true, 0, '<standard format,5>') + ' ' + FB(false, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FB(true, 5, '<standard format,5>') + ' ' + FB(false, 5, '<standard format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Month> L0', 'E1 E1');
        O.Expect('<Standard Format,5><Month> L5', 'E1 E1');
        O.Expect('<Month><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Month><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1');
        O.Expect('<standard format,2> L0', '[1] [0]');
        O.Expect('<standard format,2> L5', '[1    ] [0    ]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1');
        O.Expect('<standard format,2><Month> L0', 'E1 E1');
        O.Expect('<standard format,2><Month> L5', 'E1 E1');
        O.Expect('<Month><standard format,2> L0', 'E1 E1');
        O.Expect('<Month><standard format,2> L5', 'E1 E1');
        O.Expect('<standard format,5> L0', 'E2 E2');
        O.Expect('<standard format,5> L5', 'E2 E2');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Boolean_1031_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<standard format,5><Foo> L0', FB(true, 0, '<standard format,5><Foo>') + ' ' + FB(false, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FB(true, 5, '<standard format,5><Foo>') + ' ' + FB(false, 5, '<standard format,5><Foo>'));
        O.Observe('<Foo><standard format,5> L0', FB(true, 0, '<Foo><standard format,5>') + ' ' + FB(false, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FB(true, 5, '<Foo><standard format,5>') + ' ' + FB(false, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FB(true, 0, '<standard format,5><Month>') + ' ' + FB(false, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FB(true, 5, '<standard format,5><Month>') + ' ' + FB(false, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FB(true, 0, '<Month><standard format,5>') + ' ' + FB(false, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FB(true, 5, '<Month><standard format,5>') + ' ' + FB(false, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FB(true, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FB(false, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FB(true, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FB(false, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FB(true, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FB(false, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FB(true, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FB(false, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FB(true, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FB(false, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FB(true, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FB(false, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FB(true, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FB(false, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FB(true, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FB(false, 5, '<Standard Format,2><Standard Format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<standard format,5><Foo> L0', 'E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1');
        O.Expect('<Foo><standard format,5> L0', 'E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1');
        O.Expect('<standard format,5><Month> L0', 'E1 E1');
        O.Expect('<standard format,5><Month> L5', 'E1 E1');
        O.Expect('<Month><standard format,5> L0', 'E1 E1');
        O.Expect('<Month><standard format,5> L5', 'E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', 'E2 E2');
        O.Expect('<Standard Format,5><Standard Format,2> L5', 'E2 E2');
        O.Expect('<Standard Format,2><Standard Format,5> L0', 'E3 E3');
        O.Expect('<Standard Format,2><Standard Format,5> L5', 'E3 E3');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden. | E3=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure FormatNumber_Boolean()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('N=0', NB(true, 0, 0) + ' ' + NB(false, 0, 0));
        O.Observe('N=1', NB(true, 0, 1) + ' ' + NB(false, 0, 1));
        O.Observe('N=2', NB(true, 0, 2) + ' ' + NB(false, 0, 2));
        O.Observe('N=3', NB(true, 0, 3) + ' ' + NB(false, 0, 3));
        O.Observe('N=4', NB(true, 0, 4) + ' ' + NB(false, 0, 4));
        O.Observe('N=5', NB(true, 0, 5) + ' ' + NB(false, 0, 5));
        O.Observe('N=6', NB(true, 0, 6) + ' ' + NB(false, 0, 6));
        O.Observe('N=7', NB(true, 0, 7) + ' ' + NB(false, 0, 7));
        O.Observe('N=8', NB(true, 0, 8) + ' ' + NB(false, 0, 8));
        O.Observe('N=9', NB(true, 0, 9) + ' ' + NB(false, 0, 9));
        O.Observe('N=10', NB(true, 0, 10) + ' ' + NB(false, 0, 10));
        O.Observe('N=11', NB(true, 0, 11) + ' ' + NB(false, 0, 11));
        O.Observe('N=-1', NB(true, 0, -1) + ' ' + NB(false, 0, -1));
        O.Observe('errors', ErrList());
        O.Expect('N=0', '[Yes] [No]');
        O.Expect('N=1', '[Yes] [No]');
        O.Expect('N=2', '[1] [0]');
        O.Expect('N=3', 'E1 E1');
        O.Expect('N=4', 'E2 E2');
        O.Expect('N=5', 'E3 E3');
        O.Expect('N=6', 'E4 E4');
        O.Expect('N=7', 'E5 E5');
        O.Expect('N=8', 'E6 E6');
        O.Expect('N=9', '[true] [false]');
        O.Expect('N=10', 'E7 E7');
        O.Expect('N=11', 'E8 E8');
        O.Expect('N=-1', 'E9 E9');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 3 does not exist for the type ''Char''. | E2=InvalidStandardFormat: Standard format number 4 does not exist for the type ''Char''. | E3=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Char''. | E4=InvalidStandardFormat: Standard format number 6 does not exist for the type ''Char''. | E5=InvalidStandardFormat: Standard format number 7 does not exist for the type ''Char''. | E6=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Char''. | E7=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Char''. | E8=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Char''. | E9=InvalidStandardFormat: Standard format number -1 does not exist for the type ''Char''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1033_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,0> L0', FI(5, 0, '<Standard Format,0>') + ' ' + FI(0, 0, '<Standard Format,0>') + ' ' + FI(-3, 0, '<Standard Format,0>'));
        O.Observe('<Standard Format,1> L0', FI(5, 0, '<Standard Format,1>') + ' ' + FI(0, 0, '<Standard Format,1>') + ' ' + FI(-3, 0, '<Standard Format,1>'));
        O.Observe('<Standard Format,2> L0', FI(5, 0, '<Standard Format,2>') + ' ' + FI(0, 0, '<Standard Format,2>') + ' ' + FI(-3, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FI(5, 5, '<Standard Format,2>') + ' ' + FI(0, 5, '<Standard Format,2>') + ' ' + FI(-3, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,3> L0', FI(5, 0, '<Standard Format,3>') + ' ' + FI(0, 0, '<Standard Format,3>') + ' ' + FI(-3, 0, '<Standard Format,3>'));
        O.Observe('<Standard Format,4> L0', FI(5, 0, '<Standard Format,4>') + ' ' + FI(0, 0, '<Standard Format,4>') + ' ' + FI(-3, 0, '<Standard Format,4>'));
        O.Observe('<Standard Format,5> L0', FI(5, 0, '<Standard Format,5>') + ' ' + FI(0, 0, '<Standard Format,5>') + ' ' + FI(-3, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FI(5, 5, '<Standard Format,5>') + ' ' + FI(0, 5, '<Standard Format,5>') + ' ' + FI(-3, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,6> L0', FI(5, 0, '<Standard Format,6>') + ' ' + FI(0, 0, '<Standard Format,6>') + ' ' + FI(-3, 0, '<Standard Format,6>'));
        O.Observe('<Standard Format,7> L0', FI(5, 0, '<Standard Format,7>') + ' ' + FI(0, 0, '<Standard Format,7>') + ' ' + FI(-3, 0, '<Standard Format,7>'));
        O.Observe('<Standard Format,8> L0', FI(5, 0, '<Standard Format,8>') + ' ' + FI(0, 0, '<Standard Format,8>') + ' ' + FI(-3, 0, '<Standard Format,8>'));
        O.Observe('<Standard Format,9> L0', FI(5, 0, '<Standard Format,9>') + ' ' + FI(0, 0, '<Standard Format,9>') + ' ' + FI(-3, 0, '<Standard Format,9>'));
        O.Observe('<Standard Format,10> L0', FI(5, 0, '<Standard Format,10>') + ' ' + FI(0, 0, '<Standard Format,10>') + ' ' + FI(-3, 0, '<Standard Format,10>'));
        O.Observe('<Standard Format,11> L0', FI(5, 0, '<Standard Format,11>') + ' ' + FI(0, 0, '<Standard Format,11>') + ' ' + FI(-3, 0, '<Standard Format,11>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,0> L0', '[5] [0] [-3]');
        O.Expect('<Standard Format,1> L0', '[5] [0] [-3]');
        O.Expect('<Standard Format,2> L0', '[5] [0] [-3]');
        O.Expect('<Standard Format,2> L5', '[    5] [    0] [   -3]');
        O.Expect('<Standard Format,3> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,4> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5> L0', 'E3 E3 E3');
        O.Expect('<Standard Format,5> L5', 'E3 E3 E3');
        O.Expect('<Standard Format,6> L0', 'E4 E4 E4');
        O.Expect('<Standard Format,7> L0', 'E5 E5 E5');
        O.Expect('<Standard Format,8> L0', 'E6 E6 E6');
        O.Expect('<Standard Format,9> L0', '[5] [0] [-3]');
        O.Expect('<Standard Format,10> L0', 'E7 E7 E7');
        O.Expect('<Standard Format,11> L0', 'E8 E8 E8');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 3 does not exist for the type ''Integer''. | E2=InvalidStandardFormat: Standard format number 4 does not exist for the type ''Integer''. | E3=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Integer''. | E4=InvalidStandardFormat: Standard format number 6 does not exist for the type ''Integer''. | E5=InvalidStandardFormat: Standard format number 7 does not exist for the type ''Integer''. | E6=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Integer''. | E7=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Integer''. | E8=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Integer''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1033_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,99> L0', FI(5, 0, '<Standard Format,99>') + ' ' + FI(0, 0, '<Standard Format,99>') + ' ' + FI(-3, 0, '<Standard Format,99>'));
        O.Observe('<Standard Format,0><Foo> L0', FI(5, 0, '<Standard Format,0><Foo>') + ' ' + FI(0, 0, '<Standard Format,0><Foo>') + ' ' + FI(-3, 0, '<Standard Format,0><Foo>'));
        O.Observe('<Foo><Standard Format,0> L0', FI(5, 0, '<Foo><Standard Format,0>') + ' ' + FI(0, 0, '<Foo><Standard Format,0>') + ' ' + FI(-3, 0, '<Foo><Standard Format,0>'));
        O.Observe('<Standard Format,1><Foo> L0', FI(5, 0, '<Standard Format,1><Foo>') + ' ' + FI(0, 0, '<Standard Format,1><Foo>') + ' ' + FI(-3, 0, '<Standard Format,1><Foo>'));
        O.Observe('<Foo><Standard Format,1> L0', FI(5, 0, '<Foo><Standard Format,1>') + ' ' + FI(0, 0, '<Foo><Standard Format,1>') + ' ' + FI(-3, 0, '<Foo><Standard Format,1>'));
        O.Observe('<Standard Format,2><Foo> L0', FI(5, 0, '<Standard Format,2><Foo>') + ' ' + FI(0, 0, '<Standard Format,2><Foo>') + ' ' + FI(-3, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FI(5, 5, '<Standard Format,2><Foo>') + ' ' + FI(0, 5, '<Standard Format,2><Foo>') + ' ' + FI(-3, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FI(5, 0, '<Foo><Standard Format,2>') + ' ' + FI(0, 0, '<Foo><Standard Format,2>') + ' ' + FI(-3, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FI(5, 5, '<Foo><Standard Format,2>') + ' ' + FI(0, 5, '<Foo><Standard Format,2>') + ' ' + FI(-3, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,3><Foo> L0', FI(5, 0, '<Standard Format,3><Foo>') + ' ' + FI(0, 0, '<Standard Format,3><Foo>') + ' ' + FI(-3, 0, '<Standard Format,3><Foo>'));
        O.Observe('<Foo><Standard Format,3> L0', FI(5, 0, '<Foo><Standard Format,3>') + ' ' + FI(0, 0, '<Foo><Standard Format,3>') + ' ' + FI(-3, 0, '<Foo><Standard Format,3>'));
        O.Observe('<Standard Format,4><Foo> L0', FI(5, 0, '<Standard Format,4><Foo>') + ' ' + FI(0, 0, '<Standard Format,4><Foo>') + ' ' + FI(-3, 0, '<Standard Format,4><Foo>'));
        O.Observe('<Foo><Standard Format,4> L0', FI(5, 0, '<Foo><Standard Format,4>') + ' ' + FI(0, 0, '<Foo><Standard Format,4>') + ' ' + FI(-3, 0, '<Foo><Standard Format,4>'));
        O.Observe('<Standard Format,5><Foo> L0', FI(5, 0, '<Standard Format,5><Foo>') + ' ' + FI(0, 0, '<Standard Format,5><Foo>') + ' ' + FI(-3, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FI(5, 5, '<Standard Format,5><Foo>') + ' ' + FI(0, 5, '<Standard Format,5><Foo>') + ' ' + FI(-3, 5, '<Standard Format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,99> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,0><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,0> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,1><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,1> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Foo> L5', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,3><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,3> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,4><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,4> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L5', 'E2 E2 E2');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 99 does not exist for the type ''Integer''. | E2=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1033_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><Standard Format,5> L0', FI(5, 0, '<Foo><Standard Format,5>') + ' ' + FI(0, 0, '<Foo><Standard Format,5>') + ' ' + FI(-3, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FI(5, 5, '<Foo><Standard Format,5>') + ' ' + FI(0, 5, '<Foo><Standard Format,5>') + ' ' + FI(-3, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,6><Foo> L0', FI(5, 0, '<Standard Format,6><Foo>') + ' ' + FI(0, 0, '<Standard Format,6><Foo>') + ' ' + FI(-3, 0, '<Standard Format,6><Foo>'));
        O.Observe('<Foo><Standard Format,6> L0', FI(5, 0, '<Foo><Standard Format,6>') + ' ' + FI(0, 0, '<Foo><Standard Format,6>') + ' ' + FI(-3, 0, '<Foo><Standard Format,6>'));
        O.Observe('<Standard Format,7><Foo> L0', FI(5, 0, '<Standard Format,7><Foo>') + ' ' + FI(0, 0, '<Standard Format,7><Foo>') + ' ' + FI(-3, 0, '<Standard Format,7><Foo>'));
        O.Observe('<Foo><Standard Format,7> L0', FI(5, 0, '<Foo><Standard Format,7>') + ' ' + FI(0, 0, '<Foo><Standard Format,7>') + ' ' + FI(-3, 0, '<Foo><Standard Format,7>'));
        O.Observe('<Standard Format,8><Foo> L0', FI(5, 0, '<Standard Format,8><Foo>') + ' ' + FI(0, 0, '<Standard Format,8><Foo>') + ' ' + FI(-3, 0, '<Standard Format,8><Foo>'));
        O.Observe('<Foo><Standard Format,8> L0', FI(5, 0, '<Foo><Standard Format,8>') + ' ' + FI(0, 0, '<Foo><Standard Format,8>') + ' ' + FI(-3, 0, '<Foo><Standard Format,8>'));
        O.Observe('<Standard Format,9><Foo> L0', FI(5, 0, '<Standard Format,9><Foo>') + ' ' + FI(0, 0, '<Standard Format,9><Foo>') + ' ' + FI(-3, 0, '<Standard Format,9><Foo>'));
        O.Observe('<Foo><Standard Format,9> L0', FI(5, 0, '<Foo><Standard Format,9>') + ' ' + FI(0, 0, '<Foo><Standard Format,9>') + ' ' + FI(-3, 0, '<Foo><Standard Format,9>'));
        O.Observe('<Standard Format,10><Foo> L0', FI(5, 0, '<Standard Format,10><Foo>') + ' ' + FI(0, 0, '<Standard Format,10><Foo>') + ' ' + FI(-3, 0, '<Standard Format,10><Foo>'));
        O.Observe('<Foo><Standard Format,10> L0', FI(5, 0, '<Foo><Standard Format,10>') + ' ' + FI(0, 0, '<Foo><Standard Format,10>') + ' ' + FI(-3, 0, '<Foo><Standard Format,10>'));
        O.Observe('<Standard Format,2><Number,x> L0', FI(5, 0, '<Standard Format,2><Number,x>') + ' ' + FI(0, 0, '<Standard Format,2><Number,x>') + ' ' + FI(-3, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FI(5, 5, '<Standard Format,2><Number,x>') + ' ' + FI(0, 5, '<Standard Format,2><Number,x>') + ' ' + FI(-3, 5, '<Standard Format,2><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,7><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,7> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,8><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,8> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,9><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,9> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,10><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,10> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number,x> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number,x> L5', 'E1 E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1033_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,2> L0', FI(5, 0, '<Number,x><Standard Format,2>') + ' ' + FI(0, 0, '<Number,x><Standard Format,2>') + ' ' + FI(-3, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FI(5, 5, '<Number,x><Standard Format,2>') + ' ' + FI(0, 5, '<Number,x><Standard Format,2>') + ' ' + FI(-3, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FI(5, 0, '<Standard Format,2><Month>') + ' ' + FI(0, 0, '<Standard Format,2><Month>') + ' ' + FI(-3, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FI(5, 5, '<Standard Format,2><Month>') + ' ' + FI(0, 5, '<Standard Format,2><Month>') + ' ' + FI(-3, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FI(5, 0, '<Month><Standard Format,2>') + ' ' + FI(0, 0, '<Month><Standard Format,2>') + ' ' + FI(-3, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FI(5, 5, '<Month><Standard Format,2>') + ' ' + FI(0, 5, '<Month><Standard Format,2>') + ' ' + FI(-3, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FI(5, 0, '<Standard Format,2><Number') + ' ' + FI(0, 0, '<Standard Format,2><Number') + ' ' + FI(-3, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FI(5, 5, '<Standard Format,2><Number') + ' ' + FI(0, 5, '<Standard Format,2><Number') + ' ' + FI(-3, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FI(5, 0, '<Number<Standard Format,2>') + ' ' + FI(0, 0, '<Number<Standard Format,2>') + ' ' + FI(-3, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FI(5, 5, '<Number<Standard Format,2>') + ' ' + FI(0, 5, '<Number<Standard Format,2>') + ' ' + FI(-3, 5, '<Number<Standard Format,2>'));
        O.Observe('<Standard Format,5><Number,x> L0', FI(5, 0, '<Standard Format,5><Number,x>') + ' ' + FI(0, 0, '<Standard Format,5><Number,x>') + ' ' + FI(-3, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FI(5, 5, '<Standard Format,5><Number,x>') + ' ' + FI(0, 5, '<Standard Format,5><Number,x>') + ' ' + FI(-3, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FI(5, 0, '<Number,x><Standard Format,5>') + ' ' + FI(0, 0, '<Number,x><Standard Format,5>') + ' ' + FI(-3, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FI(5, 5, '<Number,x><Standard Format,5>') + ' ' + FI(0, 5, '<Number,x><Standard Format,5>') + ' ' + FI(-3, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FI(5, 0, '<Standard Format,5><Month>') + ' ' + FI(0, 0, '<Standard Format,5><Month>') + ' ' + FI(-3, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FI(5, 5, '<Standard Format,5><Month>') + ' ' + FI(0, 5, '<Standard Format,5><Month>') + ' ' + FI(-3, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FI(5, 0, '<Month><Standard Format,5>') + ' ' + FI(0, 0, '<Month><Standard Format,5>') + ' ' + FI(-3, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FI(5, 5, '<Month><Standard Format,5>') + ' ' + FI(0, 5, '<Month><Standard Format,5>') + ' ' + FI(-3, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FI(5, 0, '<Standard Format,5><Number') + ' ' + FI(0, 0, '<Standard Format,5><Number') + ' ' + FI(-3, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FI(5, 5, '<Standard Format,5><Number') + ' ' + FI(0, 5, '<Standard Format,5><Number') + ' ' + FI(-3, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FI(5, 0, '<Number<Standard Format,5>') + ' ' + FI(0, 0, '<Number<Standard Format,5>') + ' ' + FI(-3, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FI(5, 5, '<Number<Standard Format,5>') + ' ' + FI(0, 5, '<Number<Standard Format,5>') + ' ' + FI(-3, 5, '<Number<Standard Format,5>'));
        O.Observe('<Standard Format,6><Number,x> L0', FI(5, 0, '<Standard Format,6><Number,x>') + ' ' + FI(0, 0, '<Standard Format,6><Number,x>') + ' ' + FI(-3, 0, '<Standard Format,6><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,2> L0', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,2> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Month> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,2> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,2> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number L5', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,2> L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,2> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Number,x> L0', 'E1 E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1033_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,6> L0', FI(5, 0, '<Number,x><Standard Format,6>') + ' ' + FI(0, 0, '<Number,x><Standard Format,6>') + ' ' + FI(-3, 0, '<Number,x><Standard Format,6>'));
        O.Observe('<Standard Format,6><Month> L0', FI(5, 0, '<Standard Format,6><Month>') + ' ' + FI(0, 0, '<Standard Format,6><Month>') + ' ' + FI(-3, 0, '<Standard Format,6><Month>'));
        O.Observe('<Month><Standard Format,6> L0', FI(5, 0, '<Month><Standard Format,6>') + ' ' + FI(0, 0, '<Month><Standard Format,6>') + ' ' + FI(-3, 0, '<Month><Standard Format,6>'));
        O.Observe('<Standard Format,6><Number L0', FI(5, 0, '<Standard Format,6><Number') + ' ' + FI(0, 0, '<Standard Format,6><Number') + ' ' + FI(-3, 0, '<Standard Format,6><Number'));
        O.Observe('<Number<Standard Format,6> L0', FI(5, 0, '<Number<Standard Format,6>') + ' ' + FI(0, 0, '<Number<Standard Format,6>') + ' ' + FI(-3, 0, '<Number<Standard Format,6>'));
        O.Observe('<standard format,2> L0', FI(5, 0, '<standard format,2>') + ' ' + FI(0, 0, '<standard format,2>') + ' ' + FI(-3, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FI(5, 5, '<standard format,2>') + ' ' + FI(0, 5, '<standard format,2>') + ' ' + FI(-3, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FI(5, 0, '<standard format,2><Foo>') + ' ' + FI(0, 0, '<standard format,2><Foo>') + ' ' + FI(-3, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FI(5, 5, '<standard format,2><Foo>') + ' ' + FI(0, 5, '<standard format,2><Foo>') + ' ' + FI(-3, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FI(5, 0, '<Foo><standard format,2>') + ' ' + FI(0, 0, '<Foo><standard format,2>') + ' ' + FI(-3, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FI(5, 5, '<Foo><standard format,2>') + ' ' + FI(0, 5, '<Foo><standard format,2>') + ' ' + FI(-3, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FI(5, 0, '<standard format,2><Month>') + ' ' + FI(0, 0, '<standard format,2><Month>') + ' ' + FI(-3, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FI(5, 5, '<standard format,2><Month>') + ' ' + FI(0, 5, '<standard format,2><Month>') + ' ' + FI(-3, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FI(5, 0, '<Month><standard format,2>') + ' ' + FI(0, 0, '<Month><standard format,2>') + ' ' + FI(-3, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FI(5, 5, '<Month><standard format,2>') + ' ' + FI(0, 5, '<Month><standard format,2>') + ' ' + FI(-3, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FI(5, 0, '<standard format,5>') + ' ' + FI(0, 0, '<standard format,5>') + ' ' + FI(-3, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FI(5, 5, '<standard format,5>') + ' ' + FI(0, 5, '<standard format,5>') + ' ' + FI(-3, 5, '<standard format,5>'));
        O.Observe('<standard format,5><Foo> L0', FI(5, 0, '<standard format,5><Foo>') + ' ' + FI(0, 0, '<standard format,5><Foo>') + ' ' + FI(-3, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FI(5, 5, '<standard format,5><Foo>') + ' ' + FI(0, 5, '<standard format,5><Foo>') + ' ' + FI(-3, 5, '<standard format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Month> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Number L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<standard format,2> L0', '[5] [0] [-3]');
        O.Expect('<standard format,2> L5', '[    5] [    0] [   -3]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,5> L0', 'E2 E2 E2');
        O.Expect('<standard format,5> L5', 'E2 E2 E2');
        O.Expect('<standard format,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Integer''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1033_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><standard format,5> L0', FI(5, 0, '<Foo><standard format,5>') + ' ' + FI(0, 0, '<Foo><standard format,5>') + ' ' + FI(-3, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FI(5, 5, '<Foo><standard format,5>') + ' ' + FI(0, 5, '<Foo><standard format,5>') + ' ' + FI(-3, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FI(5, 0, '<standard format,5><Month>') + ' ' + FI(0, 0, '<standard format,5><Month>') + ' ' + FI(-3, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FI(5, 5, '<standard format,5><Month>') + ' ' + FI(0, 5, '<standard format,5><Month>') + ' ' + FI(-3, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FI(5, 0, '<Month><standard format,5>') + ' ' + FI(0, 0, '<Month><standard format,5>') + ' ' + FI(-3, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FI(5, 5, '<Month><standard format,5>') + ' ' + FI(0, 5, '<Month><standard format,5>') + ' ' + FI(-3, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FI(5, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(0, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(-3, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FI(5, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(0, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(-3, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FI(5, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(0, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(-3, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FI(5, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(0, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(-3, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FI(5, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FI(0, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FI(-3, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FI(5, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FI(0, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FI(-3, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FI(5, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FI(0, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FI(-3, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FI(5, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FI(0, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FI(-3, 5, '<Standard Format,2><Standard Format,5>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Standard Format,5> L0', 'E3 E3 E3');
        O.Expect('<Standard Format,2><Standard Format,5> L5', 'E3 E3 E3');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Integer''. | E3=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1031_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,2> L0', FI(5, 0, '<Standard Format,2>') + ' ' + FI(0, 0, '<Standard Format,2>') + ' ' + FI(-3, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FI(5, 5, '<Standard Format,2>') + ' ' + FI(0, 5, '<Standard Format,2>') + ' ' + FI(-3, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,5> L0', FI(5, 0, '<Standard Format,5>') + ' ' + FI(0, 0, '<Standard Format,5>') + ' ' + FI(-3, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FI(5, 5, '<Standard Format,5>') + ' ' + FI(0, 5, '<Standard Format,5>') + ' ' + FI(-3, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,2><Foo> L0', FI(5, 0, '<Standard Format,2><Foo>') + ' ' + FI(0, 0, '<Standard Format,2><Foo>') + ' ' + FI(-3, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FI(5, 5, '<Standard Format,2><Foo>') + ' ' + FI(0, 5, '<Standard Format,2><Foo>') + ' ' + FI(-3, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FI(5, 0, '<Foo><Standard Format,2>') + ' ' + FI(0, 0, '<Foo><Standard Format,2>') + ' ' + FI(-3, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FI(5, 5, '<Foo><Standard Format,2>') + ' ' + FI(0, 5, '<Foo><Standard Format,2>') + ' ' + FI(-3, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,5><Foo> L0', FI(5, 0, '<Standard Format,5><Foo>') + ' ' + FI(0, 0, '<Standard Format,5><Foo>') + ' ' + FI(-3, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FI(5, 5, '<Standard Format,5><Foo>') + ' ' + FI(0, 5, '<Standard Format,5><Foo>') + ' ' + FI(-3, 5, '<Standard Format,5><Foo>'));
        O.Observe('<Foo><Standard Format,5> L0', FI(5, 0, '<Foo><Standard Format,5>') + ' ' + FI(0, 0, '<Foo><Standard Format,5>') + ' ' + FI(-3, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FI(5, 5, '<Foo><Standard Format,5>') + ' ' + FI(0, 5, '<Foo><Standard Format,5>') + ' ' + FI(-3, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,2><Number,x> L0', FI(5, 0, '<Standard Format,2><Number,x>') + ' ' + FI(0, 0, '<Standard Format,2><Number,x>') + ' ' + FI(-3, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FI(5, 5, '<Standard Format,2><Number,x>') + ' ' + FI(0, 5, '<Standard Format,2><Number,x>') + ' ' + FI(-3, 5, '<Standard Format,2><Number,x>'));
        O.Observe('<Number,x><Standard Format,2> L0', FI(5, 0, '<Number,x><Standard Format,2>') + ' ' + FI(0, 0, '<Number,x><Standard Format,2>') + ' ' + FI(-3, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FI(5, 5, '<Number,x><Standard Format,2>') + ' ' + FI(0, 5, '<Number,x><Standard Format,2>') + ' ' + FI(-3, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FI(5, 0, '<Standard Format,2><Month>') + ' ' + FI(0, 0, '<Standard Format,2><Month>') + ' ' + FI(-3, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FI(5, 5, '<Standard Format,2><Month>') + ' ' + FI(0, 5, '<Standard Format,2><Month>') + ' ' + FI(-3, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FI(5, 0, '<Month><Standard Format,2>') + ' ' + FI(0, 0, '<Month><Standard Format,2>') + ' ' + FI(-3, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FI(5, 5, '<Month><Standard Format,2>') + ' ' + FI(0, 5, '<Month><Standard Format,2>') + ' ' + FI(-3, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FI(5, 0, '<Standard Format,2><Number') + ' ' + FI(0, 0, '<Standard Format,2><Number') + ' ' + FI(-3, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FI(5, 5, '<Standard Format,2><Number') + ' ' + FI(0, 5, '<Standard Format,2><Number') + ' ' + FI(-3, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FI(5, 0, '<Number<Standard Format,2>') + ' ' + FI(0, 0, '<Number<Standard Format,2>') + ' ' + FI(-3, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FI(5, 5, '<Number<Standard Format,2>') + ' ' + FI(0, 5, '<Number<Standard Format,2>') + ' ' + FI(-3, 5, '<Number<Standard Format,2>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,2> L0', '[5] [0] [-3]');
        O.Expect('<Standard Format,2> L5', '[    5] [    0] [   -3]');
        O.Expect('<Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Foo> L5', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L5', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,5> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,5> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number,x> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number,x> L5', 'E2 E2 E2');
        O.Expect('<Number,x><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Number,x><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Month> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Month> L5', 'E2 E2 E2');
        O.Expect('<Month><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Month><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number L5', 'E2 E2 E2');
        O.Expect('<Number<Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Number<Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('errors', 'E1=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Integer'' nicht vorhanden. | E2=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1031_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,5><Number,x> L0', FI(5, 0, '<Standard Format,5><Number,x>') + ' ' + FI(0, 0, '<Standard Format,5><Number,x>') + ' ' + FI(-3, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FI(5, 5, '<Standard Format,5><Number,x>') + ' ' + FI(0, 5, '<Standard Format,5><Number,x>') + ' ' + FI(-3, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FI(5, 0, '<Number,x><Standard Format,5>') + ' ' + FI(0, 0, '<Number,x><Standard Format,5>') + ' ' + FI(-3, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FI(5, 5, '<Number,x><Standard Format,5>') + ' ' + FI(0, 5, '<Number,x><Standard Format,5>') + ' ' + FI(-3, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FI(5, 0, '<Standard Format,5><Month>') + ' ' + FI(0, 0, '<Standard Format,5><Month>') + ' ' + FI(-3, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FI(5, 5, '<Standard Format,5><Month>') + ' ' + FI(0, 5, '<Standard Format,5><Month>') + ' ' + FI(-3, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FI(5, 0, '<Month><Standard Format,5>') + ' ' + FI(0, 0, '<Month><Standard Format,5>') + ' ' + FI(-3, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FI(5, 5, '<Month><Standard Format,5>') + ' ' + FI(0, 5, '<Month><Standard Format,5>') + ' ' + FI(-3, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FI(5, 0, '<Standard Format,5><Number') + ' ' + FI(0, 0, '<Standard Format,5><Number') + ' ' + FI(-3, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FI(5, 5, '<Standard Format,5><Number') + ' ' + FI(0, 5, '<Standard Format,5><Number') + ' ' + FI(-3, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FI(5, 0, '<Number<Standard Format,5>') + ' ' + FI(0, 0, '<Number<Standard Format,5>') + ' ' + FI(-3, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FI(5, 5, '<Number<Standard Format,5>') + ' ' + FI(0, 5, '<Number<Standard Format,5>') + ' ' + FI(-3, 5, '<Number<Standard Format,5>'));
        O.Observe('<standard format,2> L0', FI(5, 0, '<standard format,2>') + ' ' + FI(0, 0, '<standard format,2>') + ' ' + FI(-3, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FI(5, 5, '<standard format,2>') + ' ' + FI(0, 5, '<standard format,2>') + ' ' + FI(-3, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FI(5, 0, '<standard format,2><Foo>') + ' ' + FI(0, 0, '<standard format,2><Foo>') + ' ' + FI(-3, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FI(5, 5, '<standard format,2><Foo>') + ' ' + FI(0, 5, '<standard format,2><Foo>') + ' ' + FI(-3, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FI(5, 0, '<Foo><standard format,2>') + ' ' + FI(0, 0, '<Foo><standard format,2>') + ' ' + FI(-3, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FI(5, 5, '<Foo><standard format,2>') + ' ' + FI(0, 5, '<Foo><standard format,2>') + ' ' + FI(-3, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FI(5, 0, '<standard format,2><Month>') + ' ' + FI(0, 0, '<standard format,2><Month>') + ' ' + FI(-3, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FI(5, 5, '<standard format,2><Month>') + ' ' + FI(0, 5, '<standard format,2><Month>') + ' ' + FI(-3, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FI(5, 0, '<Month><standard format,2>') + ' ' + FI(0, 0, '<Month><standard format,2>') + ' ' + FI(-3, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FI(5, 5, '<Month><standard format,2>') + ' ' + FI(0, 5, '<Month><standard format,2>') + ' ' + FI(-3, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FI(5, 0, '<standard format,5>') + ' ' + FI(0, 0, '<standard format,5>') + ' ' + FI(-3, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FI(5, 5, '<standard format,5>') + ' ' + FI(0, 5, '<standard format,5>') + ' ' + FI(-3, 5, '<standard format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<standard format,2> L0', '[5] [0] [-3]');
        O.Expect('<standard format,2> L5', '[    5] [    0] [   -3]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,5> L0', 'E2 E2 E2');
        O.Expect('<standard format,5> L5', 'E2 E2 E2');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Integer'' nicht vorhanden. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Integer_1031_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<standard format,5><Foo> L0', FI(5, 0, '<standard format,5><Foo>') + ' ' + FI(0, 0, '<standard format,5><Foo>') + ' ' + FI(-3, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FI(5, 5, '<standard format,5><Foo>') + ' ' + FI(0, 5, '<standard format,5><Foo>') + ' ' + FI(-3, 5, '<standard format,5><Foo>'));
        O.Observe('<Foo><standard format,5> L0', FI(5, 0, '<Foo><standard format,5>') + ' ' + FI(0, 0, '<Foo><standard format,5>') + ' ' + FI(-3, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FI(5, 5, '<Foo><standard format,5>') + ' ' + FI(0, 5, '<Foo><standard format,5>') + ' ' + FI(-3, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FI(5, 0, '<standard format,5><Month>') + ' ' + FI(0, 0, '<standard format,5><Month>') + ' ' + FI(-3, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FI(5, 5, '<standard format,5><Month>') + ' ' + FI(0, 5, '<standard format,5><Month>') + ' ' + FI(-3, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FI(5, 0, '<Month><standard format,5>') + ' ' + FI(0, 0, '<Month><standard format,5>') + ' ' + FI(-3, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FI(5, 5, '<Month><standard format,5>') + ' ' + FI(0, 5, '<Month><standard format,5>') + ' ' + FI(-3, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FI(5, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(0, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(-3, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FI(5, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(0, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FI(-3, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FI(5, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(0, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(-3, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FI(5, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(0, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FI(-3, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FI(5, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FI(0, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FI(-3, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FI(5, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FI(0, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FI(-3, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FI(5, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FI(0, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FI(-3, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FI(5, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FI(0, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FI(-3, 5, '<Standard Format,2><Standard Format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<standard format,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Standard Format,5> L0', 'E3 E3 E3');
        O.Expect('<Standard Format,2><Standard Format,5> L5', 'E3 E3 E3');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Integer'' nicht vorhanden. | E3=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure FormatNumber_Integer()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('N=0', NI(5, 0, 0) + ' ' + NI(0, 0, 0) + ' ' + NI(-3, 0, 0));
        O.Observe('N=1', NI(5, 0, 1) + ' ' + NI(0, 0, 1) + ' ' + NI(-3, 0, 1));
        O.Observe('N=2', NI(5, 0, 2) + ' ' + NI(0, 0, 2) + ' ' + NI(-3, 0, 2));
        O.Observe('N=3', NI(5, 0, 3) + ' ' + NI(0, 0, 3) + ' ' + NI(-3, 0, 3));
        O.Observe('N=4', NI(5, 0, 4) + ' ' + NI(0, 0, 4) + ' ' + NI(-3, 0, 4));
        O.Observe('N=5', NI(5, 0, 5) + ' ' + NI(0, 0, 5) + ' ' + NI(-3, 0, 5));
        O.Observe('N=6', NI(5, 0, 6) + ' ' + NI(0, 0, 6) + ' ' + NI(-3, 0, 6));
        O.Observe('N=7', NI(5, 0, 7) + ' ' + NI(0, 0, 7) + ' ' + NI(-3, 0, 7));
        O.Observe('N=8', NI(5, 0, 8) + ' ' + NI(0, 0, 8) + ' ' + NI(-3, 0, 8));
        O.Observe('N=9', NI(5, 0, 9) + ' ' + NI(0, 0, 9) + ' ' + NI(-3, 0, 9));
        O.Observe('N=10', NI(5, 0, 10) + ' ' + NI(0, 0, 10) + ' ' + NI(-3, 0, 10));
        O.Observe('N=11', NI(5, 0, 11) + ' ' + NI(0, 0, 11) + ' ' + NI(-3, 0, 11));
        O.Observe('N=-1', NI(5, 0, -1) + ' ' + NI(0, 0, -1) + ' ' + NI(-3, 0, -1));
        O.Observe('errors', ErrList());
        O.Expect('N=0', '[5] [0] [-3]');
        O.Expect('N=1', '[5] [0] [-3]');
        O.Expect('N=2', '[5] [0] [-3]');
        O.Expect('N=3', 'E1 E1 E1');
        O.Expect('N=4', 'E2 E2 E2');
        O.Expect('N=5', 'E3 E3 E3');
        O.Expect('N=6', 'E4 E4 E4');
        O.Expect('N=7', 'E5 E5 E5');
        O.Expect('N=8', 'E6 E6 E6');
        O.Expect('N=9', '[5] [0] [-3]');
        O.Expect('N=10', 'E7 E7 E7');
        O.Expect('N=11', 'E8 E8 E8');
        O.Expect('N=-1', 'E9 E9 E9');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 3 does not exist for the type ''Integer''. | E2=InvalidStandardFormat: Standard format number 4 does not exist for the type ''Integer''. | E3=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Integer''. | E4=InvalidStandardFormat: Standard format number 6 does not exist for the type ''Integer''. | E5=InvalidStandardFormat: Standard format number 7 does not exist for the type ''Integer''. | E6=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Integer''. | E7=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Integer''. | E8=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Integer''. | E9=InvalidStandardFormat: Standard format number -1 does not exist for the type ''Integer''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1033_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,0> L0', FD(1.5, 0, '<Standard Format,0>') + ' ' + FD(0, 0, '<Standard Format,0>') + ' ' + FD(-2.25, 0, '<Standard Format,0>'));
        O.Observe('<Standard Format,1> L0', FD(1.5, 0, '<Standard Format,1>') + ' ' + FD(0, 0, '<Standard Format,1>') + ' ' + FD(-2.25, 0, '<Standard Format,1>'));
        O.Observe('<Standard Format,2> L0', FD(1.5, 0, '<Standard Format,2>') + ' ' + FD(0, 0, '<Standard Format,2>') + ' ' + FD(-2.25, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FD(1.5, 5, '<Standard Format,2>') + ' ' + FD(0, 5, '<Standard Format,2>') + ' ' + FD(-2.25, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,3> L0', FD(1.5, 0, '<Standard Format,3>') + ' ' + FD(0, 0, '<Standard Format,3>') + ' ' + FD(-2.25, 0, '<Standard Format,3>'));
        O.Observe('<Standard Format,4> L0', FD(1.5, 0, '<Standard Format,4>') + ' ' + FD(0, 0, '<Standard Format,4>') + ' ' + FD(-2.25, 0, '<Standard Format,4>'));
        O.Observe('<Standard Format,5> L0', FD(1.5, 0, '<Standard Format,5>') + ' ' + FD(0, 0, '<Standard Format,5>') + ' ' + FD(-2.25, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FD(1.5, 5, '<Standard Format,5>') + ' ' + FD(0, 5, '<Standard Format,5>') + ' ' + FD(-2.25, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,6> L0', FD(1.5, 0, '<Standard Format,6>') + ' ' + FD(0, 0, '<Standard Format,6>') + ' ' + FD(-2.25, 0, '<Standard Format,6>'));
        O.Observe('<Standard Format,7> L0', FD(1.5, 0, '<Standard Format,7>') + ' ' + FD(0, 0, '<Standard Format,7>') + ' ' + FD(-2.25, 0, '<Standard Format,7>'));
        O.Observe('<Standard Format,8> L0', FD(1.5, 0, '<Standard Format,8>') + ' ' + FD(0, 0, '<Standard Format,8>') + ' ' + FD(-2.25, 0, '<Standard Format,8>'));
        O.Observe('<Standard Format,9> L0', FD(1.5, 0, '<Standard Format,9>') + ' ' + FD(0, 0, '<Standard Format,9>') + ' ' + FD(-2.25, 0, '<Standard Format,9>'));
        O.Observe('<Standard Format,10> L0', FD(1.5, 0, '<Standard Format,10>') + ' ' + FD(0, 0, '<Standard Format,10>') + ' ' + FD(-2.25, 0, '<Standard Format,10>'));
        O.Observe('<Standard Format,11> L0', FD(1.5, 0, '<Standard Format,11>') + ' ' + FD(0, 0, '<Standard Format,11>') + ' ' + FD(-2.25, 0, '<Standard Format,11>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,0> L0', '[1.5] [0] [-2.25]');
        O.Expect('<Standard Format,1> L0', '[1.5] [0] [-2.25]');
        O.Expect('<Standard Format,2> L0', '[1.5] [0] [-2.25]');
        O.Expect('<Standard Format,2> L5', '[  1.5] [    0] [-2.25]');
        O.Expect('<Standard Format,3> L0', '[1.5 ] [0 ] [2.25-]');
        O.Expect('<Standard Format,4> L0', '[1.5 ] [0 ] [2.25-]');
        O.Expect('<Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,6> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,7> L0', 'E3 E3 E3');
        O.Expect('<Standard Format,8> L0', 'E4 E4 E4');
        O.Expect('<Standard Format,9> L0', '[1.5] [0] [-2.25]');
        O.Expect('<Standard Format,10> L0', 'E5 E5 E5');
        O.Expect('<Standard Format,11> L0', 'E6 E6 E6');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Decimal''. | E2=InvalidStandardFormat: Standard format number 6 does not exist for the type ''Decimal''. | E3=InvalidStandardFormat: Standard format number 7 does not exist for the type ''Decimal''. | E4=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Decimal''. | E5=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Decimal''. | E6=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Decimal''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1033_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,99> L0', FD(1.5, 0, '<Standard Format,99>') + ' ' + FD(0, 0, '<Standard Format,99>') + ' ' + FD(-2.25, 0, '<Standard Format,99>'));
        O.Observe('<Standard Format,0><Foo> L0', FD(1.5, 0, '<Standard Format,0><Foo>') + ' ' + FD(0, 0, '<Standard Format,0><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,0><Foo>'));
        O.Observe('<Foo><Standard Format,0> L0', FD(1.5, 0, '<Foo><Standard Format,0>') + ' ' + FD(0, 0, '<Foo><Standard Format,0>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,0>'));
        O.Observe('<Standard Format,1><Foo> L0', FD(1.5, 0, '<Standard Format,1><Foo>') + ' ' + FD(0, 0, '<Standard Format,1><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,1><Foo>'));
        O.Observe('<Foo><Standard Format,1> L0', FD(1.5, 0, '<Foo><Standard Format,1>') + ' ' + FD(0, 0, '<Foo><Standard Format,1>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,1>'));
        O.Observe('<Standard Format,2><Foo> L0', FD(1.5, 0, '<Standard Format,2><Foo>') + ' ' + FD(0, 0, '<Standard Format,2><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FD(1.5, 5, '<Standard Format,2><Foo>') + ' ' + FD(0, 5, '<Standard Format,2><Foo>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FD(1.5, 0, '<Foo><Standard Format,2>') + ' ' + FD(0, 0, '<Foo><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FD(1.5, 5, '<Foo><Standard Format,2>') + ' ' + FD(0, 5, '<Foo><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,3><Foo> L0', FD(1.5, 0, '<Standard Format,3><Foo>') + ' ' + FD(0, 0, '<Standard Format,3><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,3><Foo>'));
        O.Observe('<Foo><Standard Format,3> L0', FD(1.5, 0, '<Foo><Standard Format,3>') + ' ' + FD(0, 0, '<Foo><Standard Format,3>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,3>'));
        O.Observe('<Standard Format,4><Foo> L0', FD(1.5, 0, '<Standard Format,4><Foo>') + ' ' + FD(0, 0, '<Standard Format,4><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,4><Foo>'));
        O.Observe('<Foo><Standard Format,4> L0', FD(1.5, 0, '<Foo><Standard Format,4>') + ' ' + FD(0, 0, '<Foo><Standard Format,4>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,4>'));
        O.Observe('<Standard Format,5><Foo> L0', FD(1.5, 0, '<Standard Format,5><Foo>') + ' ' + FD(0, 0, '<Standard Format,5><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FD(1.5, 5, '<Standard Format,5><Foo>') + ' ' + FD(0, 5, '<Standard Format,5><Foo>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,99> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,0><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,0> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,1><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,1> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Foo> L5', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,3><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,3> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,4><Foo> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,4> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L5', 'E2 E2 E2');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 99 does not exist for the type ''Decimal''. | E2=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1033_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><Standard Format,5> L0', FD(1.5, 0, '<Foo><Standard Format,5>') + ' ' + FD(0, 0, '<Foo><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FD(1.5, 5, '<Foo><Standard Format,5>') + ' ' + FD(0, 5, '<Foo><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,6><Foo> L0', FD(1.5, 0, '<Standard Format,6><Foo>') + ' ' + FD(0, 0, '<Standard Format,6><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,6><Foo>'));
        O.Observe('<Foo><Standard Format,6> L0', FD(1.5, 0, '<Foo><Standard Format,6>') + ' ' + FD(0, 0, '<Foo><Standard Format,6>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,6>'));
        O.Observe('<Standard Format,7><Foo> L0', FD(1.5, 0, '<Standard Format,7><Foo>') + ' ' + FD(0, 0, '<Standard Format,7><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,7><Foo>'));
        O.Observe('<Foo><Standard Format,7> L0', FD(1.5, 0, '<Foo><Standard Format,7>') + ' ' + FD(0, 0, '<Foo><Standard Format,7>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,7>'));
        O.Observe('<Standard Format,8><Foo> L0', FD(1.5, 0, '<Standard Format,8><Foo>') + ' ' + FD(0, 0, '<Standard Format,8><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,8><Foo>'));
        O.Observe('<Foo><Standard Format,8> L0', FD(1.5, 0, '<Foo><Standard Format,8>') + ' ' + FD(0, 0, '<Foo><Standard Format,8>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,8>'));
        O.Observe('<Standard Format,9><Foo> L0', FD(1.5, 0, '<Standard Format,9><Foo>') + ' ' + FD(0, 0, '<Standard Format,9><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,9><Foo>'));
        O.Observe('<Foo><Standard Format,9> L0', FD(1.5, 0, '<Foo><Standard Format,9>') + ' ' + FD(0, 0, '<Foo><Standard Format,9>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,9>'));
        O.Observe('<Standard Format,10><Foo> L0', FD(1.5, 0, '<Standard Format,10><Foo>') + ' ' + FD(0, 0, '<Standard Format,10><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,10><Foo>'));
        O.Observe('<Foo><Standard Format,10> L0', FD(1.5, 0, '<Foo><Standard Format,10>') + ' ' + FD(0, 0, '<Foo><Standard Format,10>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,10>'));
        O.Observe('<Standard Format,2><Number,x> L0', FD(1.5, 0, '<Standard Format,2><Number,x>') + ' ' + FD(0, 0, '<Standard Format,2><Number,x>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FD(1.5, 5, '<Standard Format,2><Number,x>') + ' ' + FD(0, 5, '<Standard Format,2><Number,x>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,7><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,7> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,8><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,8> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,9><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,9> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,10><Foo> L0', 'E1 E1 E1');
        O.Expect('<Foo><Standard Format,10> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number,x> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number,x> L5', 'E1 E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1033_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,2> L0', FD(1.5, 0, '<Number,x><Standard Format,2>') + ' ' + FD(0, 0, '<Number,x><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FD(1.5, 5, '<Number,x><Standard Format,2>') + ' ' + FD(0, 5, '<Number,x><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FD(1.5, 0, '<Standard Format,2><Month>') + ' ' + FD(0, 0, '<Standard Format,2><Month>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FD(1.5, 5, '<Standard Format,2><Month>') + ' ' + FD(0, 5, '<Standard Format,2><Month>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FD(1.5, 0, '<Month><Standard Format,2>') + ' ' + FD(0, 0, '<Month><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FD(1.5, 5, '<Month><Standard Format,2>') + ' ' + FD(0, 5, '<Month><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FD(1.5, 0, '<Standard Format,2><Number') + ' ' + FD(0, 0, '<Standard Format,2><Number') + ' ' + FD(-2.25, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FD(1.5, 5, '<Standard Format,2><Number') + ' ' + FD(0, 5, '<Standard Format,2><Number') + ' ' + FD(-2.25, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FD(1.5, 0, '<Number<Standard Format,2>') + ' ' + FD(0, 0, '<Number<Standard Format,2>') + ' ' + FD(-2.25, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FD(1.5, 5, '<Number<Standard Format,2>') + ' ' + FD(0, 5, '<Number<Standard Format,2>') + ' ' + FD(-2.25, 5, '<Number<Standard Format,2>'));
        O.Observe('<Standard Format,5><Number,x> L0', FD(1.5, 0, '<Standard Format,5><Number,x>') + ' ' + FD(0, 0, '<Standard Format,5><Number,x>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FD(1.5, 5, '<Standard Format,5><Number,x>') + ' ' + FD(0, 5, '<Standard Format,5><Number,x>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FD(1.5, 0, '<Number,x><Standard Format,5>') + ' ' + FD(0, 0, '<Number,x><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FD(1.5, 5, '<Number,x><Standard Format,5>') + ' ' + FD(0, 5, '<Number,x><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FD(1.5, 0, '<Standard Format,5><Month>') + ' ' + FD(0, 0, '<Standard Format,5><Month>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FD(1.5, 5, '<Standard Format,5><Month>') + ' ' + FD(0, 5, '<Standard Format,5><Month>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FD(1.5, 0, '<Month><Standard Format,5>') + ' ' + FD(0, 0, '<Month><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FD(1.5, 5, '<Month><Standard Format,5>') + ' ' + FD(0, 5, '<Month><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FD(1.5, 0, '<Standard Format,5><Number') + ' ' + FD(0, 0, '<Standard Format,5><Number') + ' ' + FD(-2.25, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FD(1.5, 5, '<Standard Format,5><Number') + ' ' + FD(0, 5, '<Standard Format,5><Number') + ' ' + FD(-2.25, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FD(1.5, 0, '<Number<Standard Format,5>') + ' ' + FD(0, 0, '<Number<Standard Format,5>') + ' ' + FD(-2.25, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FD(1.5, 5, '<Number<Standard Format,5>') + ' ' + FD(0, 5, '<Number<Standard Format,5>') + ' ' + FD(-2.25, 5, '<Number<Standard Format,5>'));
        O.Observe('<Standard Format,6><Number,x> L0', FD(1.5, 0, '<Standard Format,6><Number,x>') + ' ' + FD(0, 0, '<Standard Format,6><Number,x>') + ' ' + FD(-2.25, 0, '<Standard Format,6><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,2> L0', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,2> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Month> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,2> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,2> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number L0', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Number L5', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,2> L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,2> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Number,x> L0', 'E1 E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1033_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,6> L0', FD(1.5, 0, '<Number,x><Standard Format,6>') + ' ' + FD(0, 0, '<Number,x><Standard Format,6>') + ' ' + FD(-2.25, 0, '<Number,x><Standard Format,6>'));
        O.Observe('<Standard Format,6><Month> L0', FD(1.5, 0, '<Standard Format,6><Month>') + ' ' + FD(0, 0, '<Standard Format,6><Month>') + ' ' + FD(-2.25, 0, '<Standard Format,6><Month>'));
        O.Observe('<Month><Standard Format,6> L0', FD(1.5, 0, '<Month><Standard Format,6>') + ' ' + FD(0, 0, '<Month><Standard Format,6>') + ' ' + FD(-2.25, 0, '<Month><Standard Format,6>'));
        O.Observe('<Standard Format,6><Number L0', FD(1.5, 0, '<Standard Format,6><Number') + ' ' + FD(0, 0, '<Standard Format,6><Number') + ' ' + FD(-2.25, 0, '<Standard Format,6><Number'));
        O.Observe('<Number<Standard Format,6> L0', FD(1.5, 0, '<Number<Standard Format,6>') + ' ' + FD(0, 0, '<Number<Standard Format,6>') + ' ' + FD(-2.25, 0, '<Number<Standard Format,6>'));
        O.Observe('<standard format,2> L0', FD(1.5, 0, '<standard format,2>') + ' ' + FD(0, 0, '<standard format,2>') + ' ' + FD(-2.25, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FD(1.5, 5, '<standard format,2>') + ' ' + FD(0, 5, '<standard format,2>') + ' ' + FD(-2.25, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FD(1.5, 0, '<standard format,2><Foo>') + ' ' + FD(0, 0, '<standard format,2><Foo>') + ' ' + FD(-2.25, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FD(1.5, 5, '<standard format,2><Foo>') + ' ' + FD(0, 5, '<standard format,2><Foo>') + ' ' + FD(-2.25, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FD(1.5, 0, '<Foo><standard format,2>') + ' ' + FD(0, 0, '<Foo><standard format,2>') + ' ' + FD(-2.25, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FD(1.5, 5, '<Foo><standard format,2>') + ' ' + FD(0, 5, '<Foo><standard format,2>') + ' ' + FD(-2.25, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FD(1.5, 0, '<standard format,2><Month>') + ' ' + FD(0, 0, '<standard format,2><Month>') + ' ' + FD(-2.25, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FD(1.5, 5, '<standard format,2><Month>') + ' ' + FD(0, 5, '<standard format,2><Month>') + ' ' + FD(-2.25, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FD(1.5, 0, '<Month><standard format,2>') + ' ' + FD(0, 0, '<Month><standard format,2>') + ' ' + FD(-2.25, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FD(1.5, 5, '<Month><standard format,2>') + ' ' + FD(0, 5, '<Month><standard format,2>') + ' ' + FD(-2.25, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FD(1.5, 0, '<standard format,5>') + ' ' + FD(0, 0, '<standard format,5>') + ' ' + FD(-2.25, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FD(1.5, 5, '<standard format,5>') + ' ' + FD(0, 5, '<standard format,5>') + ' ' + FD(-2.25, 5, '<standard format,5>'));
        O.Observe('<standard format,5><Foo> L0', FD(1.5, 0, '<standard format,5><Foo>') + ' ' + FD(0, 0, '<standard format,5><Foo>') + ' ' + FD(-2.25, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FD(1.5, 5, '<standard format,5><Foo>') + ' ' + FD(0, 5, '<standard format,5><Foo>') + ' ' + FD(-2.25, 5, '<standard format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Month> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,6><Number L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,6> L0', 'E1 E1 E1');
        O.Expect('<standard format,2> L0', '[1.5] [0] [-2.25]');
        O.Expect('<standard format,2> L5', '[  1.5] [    0] [-2.25]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,5> L0', 'E2 E2 E2');
        O.Expect('<standard format,5> L5', 'E2 E2 E2');
        O.Expect('<standard format,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Decimal''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1033_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><standard format,5> L0', FD(1.5, 0, '<Foo><standard format,5>') + ' ' + FD(0, 0, '<Foo><standard format,5>') + ' ' + FD(-2.25, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FD(1.5, 5, '<Foo><standard format,5>') + ' ' + FD(0, 5, '<Foo><standard format,5>') + ' ' + FD(-2.25, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FD(1.5, 0, '<standard format,5><Month>') + ' ' + FD(0, 0, '<standard format,5><Month>') + ' ' + FD(-2.25, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FD(1.5, 5, '<standard format,5><Month>') + ' ' + FD(0, 5, '<standard format,5><Month>') + ' ' + FD(-2.25, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FD(1.5, 0, '<Month><standard format,5>') + ' ' + FD(0, 0, '<Month><standard format,5>') + ' ' + FD(-2.25, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FD(1.5, 5, '<Month><standard format,5>') + ' ' + FD(0, 5, '<Month><standard format,5>') + ' ' + FD(-2.25, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FD(1.5, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(0, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(-2.25, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FD(1.5, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(0, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(-2.25, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FD(1.5, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(0, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(-2.25, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FD(1.5, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(0, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(-2.25, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FD(1.5, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FD(0, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FD(1.5, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FD(0, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FD(1.5, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FD(0, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FD(1.5, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FD(0, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Standard Format,5>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Standard Format,5> L0', 'E3 E3 E3');
        O.Expect('<Standard Format,2><Standard Format,5> L5', 'E3 E3 E3');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Decimal''. | E3=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1031_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,2> L0', FD(1.5, 0, '<Standard Format,2>') + ' ' + FD(0, 0, '<Standard Format,2>') + ' ' + FD(-2.25, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FD(1.5, 5, '<Standard Format,2>') + ' ' + FD(0, 5, '<Standard Format,2>') + ' ' + FD(-2.25, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,5> L0', FD(1.5, 0, '<Standard Format,5>') + ' ' + FD(0, 0, '<Standard Format,5>') + ' ' + FD(-2.25, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FD(1.5, 5, '<Standard Format,5>') + ' ' + FD(0, 5, '<Standard Format,5>') + ' ' + FD(-2.25, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,2><Foo> L0', FD(1.5, 0, '<Standard Format,2><Foo>') + ' ' + FD(0, 0, '<Standard Format,2><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FD(1.5, 5, '<Standard Format,2><Foo>') + ' ' + FD(0, 5, '<Standard Format,2><Foo>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FD(1.5, 0, '<Foo><Standard Format,2>') + ' ' + FD(0, 0, '<Foo><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FD(1.5, 5, '<Foo><Standard Format,2>') + ' ' + FD(0, 5, '<Foo><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,5><Foo> L0', FD(1.5, 0, '<Standard Format,5><Foo>') + ' ' + FD(0, 0, '<Standard Format,5><Foo>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FD(1.5, 5, '<Standard Format,5><Foo>') + ' ' + FD(0, 5, '<Standard Format,5><Foo>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Foo>'));
        O.Observe('<Foo><Standard Format,5> L0', FD(1.5, 0, '<Foo><Standard Format,5>') + ' ' + FD(0, 0, '<Foo><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FD(1.5, 5, '<Foo><Standard Format,5>') + ' ' + FD(0, 5, '<Foo><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,2><Number,x> L0', FD(1.5, 0, '<Standard Format,2><Number,x>') + ' ' + FD(0, 0, '<Standard Format,2><Number,x>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FD(1.5, 5, '<Standard Format,2><Number,x>') + ' ' + FD(0, 5, '<Standard Format,2><Number,x>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Number,x>'));
        O.Observe('<Number,x><Standard Format,2> L0', FD(1.5, 0, '<Number,x><Standard Format,2>') + ' ' + FD(0, 0, '<Number,x><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FD(1.5, 5, '<Number,x><Standard Format,2>') + ' ' + FD(0, 5, '<Number,x><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FD(1.5, 0, '<Standard Format,2><Month>') + ' ' + FD(0, 0, '<Standard Format,2><Month>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FD(1.5, 5, '<Standard Format,2><Month>') + ' ' + FD(0, 5, '<Standard Format,2><Month>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FD(1.5, 0, '<Month><Standard Format,2>') + ' ' + FD(0, 0, '<Month><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FD(1.5, 5, '<Month><Standard Format,2>') + ' ' + FD(0, 5, '<Month><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FD(1.5, 0, '<Standard Format,2><Number') + ' ' + FD(0, 0, '<Standard Format,2><Number') + ' ' + FD(-2.25, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FD(1.5, 5, '<Standard Format,2><Number') + ' ' + FD(0, 5, '<Standard Format,2><Number') + ' ' + FD(-2.25, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FD(1.5, 0, '<Number<Standard Format,2>') + ' ' + FD(0, 0, '<Number<Standard Format,2>') + ' ' + FD(-2.25, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FD(1.5, 5, '<Number<Standard Format,2>') + ' ' + FD(0, 5, '<Number<Standard Format,2>') + ' ' + FD(-2.25, 5, '<Number<Standard Format,2>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,2> L0', '[1.5] [0] [-2.25]');
        O.Expect('<Standard Format,2> L5', '[  1.5] [    0] [-2.25]');
        O.Expect('<Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,2><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Foo> L5', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Foo> L5', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,5> L0', 'E2 E2 E2');
        O.Expect('<Foo><Standard Format,5> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number,x> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number,x> L5', 'E2 E2 E2');
        O.Expect('<Number,x><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Number,x><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Month> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Month> L5', 'E2 E2 E2');
        O.Expect('<Month><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Month><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number L0', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Number L5', 'E2 E2 E2');
        O.Expect('<Number<Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Number<Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('errors', 'E1=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Decimal'' nicht vorhanden. | E2=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1031_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,5><Number,x> L0', FD(1.5, 0, '<Standard Format,5><Number,x>') + ' ' + FD(0, 0, '<Standard Format,5><Number,x>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FD(1.5, 5, '<Standard Format,5><Number,x>') + ' ' + FD(0, 5, '<Standard Format,5><Number,x>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FD(1.5, 0, '<Number,x><Standard Format,5>') + ' ' + FD(0, 0, '<Number,x><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FD(1.5, 5, '<Number,x><Standard Format,5>') + ' ' + FD(0, 5, '<Number,x><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FD(1.5, 0, '<Standard Format,5><Month>') + ' ' + FD(0, 0, '<Standard Format,5><Month>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FD(1.5, 5, '<Standard Format,5><Month>') + ' ' + FD(0, 5, '<Standard Format,5><Month>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FD(1.5, 0, '<Month><Standard Format,5>') + ' ' + FD(0, 0, '<Month><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FD(1.5, 5, '<Month><Standard Format,5>') + ' ' + FD(0, 5, '<Month><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FD(1.5, 0, '<Standard Format,5><Number') + ' ' + FD(0, 0, '<Standard Format,5><Number') + ' ' + FD(-2.25, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FD(1.5, 5, '<Standard Format,5><Number') + ' ' + FD(0, 5, '<Standard Format,5><Number') + ' ' + FD(-2.25, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FD(1.5, 0, '<Number<Standard Format,5>') + ' ' + FD(0, 0, '<Number<Standard Format,5>') + ' ' + FD(-2.25, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FD(1.5, 5, '<Number<Standard Format,5>') + ' ' + FD(0, 5, '<Number<Standard Format,5>') + ' ' + FD(-2.25, 5, '<Number<Standard Format,5>'));
        O.Observe('<standard format,2> L0', FD(1.5, 0, '<standard format,2>') + ' ' + FD(0, 0, '<standard format,2>') + ' ' + FD(-2.25, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FD(1.5, 5, '<standard format,2>') + ' ' + FD(0, 5, '<standard format,2>') + ' ' + FD(-2.25, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FD(1.5, 0, '<standard format,2><Foo>') + ' ' + FD(0, 0, '<standard format,2><Foo>') + ' ' + FD(-2.25, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FD(1.5, 5, '<standard format,2><Foo>') + ' ' + FD(0, 5, '<standard format,2><Foo>') + ' ' + FD(-2.25, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FD(1.5, 0, '<Foo><standard format,2>') + ' ' + FD(0, 0, '<Foo><standard format,2>') + ' ' + FD(-2.25, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FD(1.5, 5, '<Foo><standard format,2>') + ' ' + FD(0, 5, '<Foo><standard format,2>') + ' ' + FD(-2.25, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FD(1.5, 0, '<standard format,2><Month>') + ' ' + FD(0, 0, '<standard format,2><Month>') + ' ' + FD(-2.25, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FD(1.5, 5, '<standard format,2><Month>') + ' ' + FD(0, 5, '<standard format,2><Month>') + ' ' + FD(-2.25, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FD(1.5, 0, '<Month><standard format,2>') + ' ' + FD(0, 0, '<Month><standard format,2>') + ' ' + FD(-2.25, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FD(1.5, 5, '<Month><standard format,2>') + ' ' + FD(0, 5, '<Month><standard format,2>') + ' ' + FD(-2.25, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FD(1.5, 0, '<standard format,5>') + ' ' + FD(0, 0, '<standard format,5>') + ' ' + FD(-2.25, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FD(1.5, 5, '<standard format,5>') + ' ' + FD(0, 5, '<standard format,5>') + ' ' + FD(-2.25, 5, '<standard format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1 E1');
        O.Expect('<standard format,2> L0', '[1.5] [0] [-2.25]');
        O.Expect('<standard format,2> L5', '[  1.5] [    0] [-2.25]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,2><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,2> L5', 'E1 E1 E1');
        O.Expect('<standard format,5> L0', 'E2 E2 E2');
        O.Expect('<standard format,5> L5', 'E2 E2 E2');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Decimal'' nicht vorhanden. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Decimal_1031_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<standard format,5><Foo> L0', FD(1.5, 0, '<standard format,5><Foo>') + ' ' + FD(0, 0, '<standard format,5><Foo>') + ' ' + FD(-2.25, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FD(1.5, 5, '<standard format,5><Foo>') + ' ' + FD(0, 5, '<standard format,5><Foo>') + ' ' + FD(-2.25, 5, '<standard format,5><Foo>'));
        O.Observe('<Foo><standard format,5> L0', FD(1.5, 0, '<Foo><standard format,5>') + ' ' + FD(0, 0, '<Foo><standard format,5>') + ' ' + FD(-2.25, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FD(1.5, 5, '<Foo><standard format,5>') + ' ' + FD(0, 5, '<Foo><standard format,5>') + ' ' + FD(-2.25, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FD(1.5, 0, '<standard format,5><Month>') + ' ' + FD(0, 0, '<standard format,5><Month>') + ' ' + FD(-2.25, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FD(1.5, 5, '<standard format,5><Month>') + ' ' + FD(0, 5, '<standard format,5><Month>') + ' ' + FD(-2.25, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FD(1.5, 0, '<Month><standard format,5>') + ' ' + FD(0, 0, '<Month><standard format,5>') + ' ' + FD(-2.25, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FD(1.5, 5, '<Month><standard format,5>') + ' ' + FD(0, 5, '<Month><standard format,5>') + ' ' + FD(-2.25, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FD(1.5, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(0, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(-2.25, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FD(1.5, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(0, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FD(-2.25, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FD(1.5, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(0, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(-2.25, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FD(1.5, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(0, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FD(-2.25, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FD(1.5, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FD(0, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FD(-2.25, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FD(1.5, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FD(0, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FD(-2.25, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FD(1.5, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FD(0, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FD(-2.25, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FD(1.5, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FD(0, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FD(-2.25, 5, '<Standard Format,2><Standard Format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<standard format,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L0', 'E1 E1 E1');
        O.Expect('<standard format,5><Month> L5', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L0', 'E1 E1 E1');
        O.Expect('<Month><standard format,5> L5', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', 'E2 E2 E2');
        O.Expect('<Standard Format,5><Standard Format,2> L5', 'E2 E2 E2');
        O.Expect('<Standard Format,2><Standard Format,5> L0', 'E3 E3 E3');
        O.Expect('<Standard Format,2><Standard Format,5> L5', 'E3 E3 E3');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=InvalidStandardFormat: Die Standardformatnummer 5 ist für den Typ ''Decimal'' nicht vorhanden. | E3=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure FormatNumber_Decimal()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('N=0', ND(1.5, 0, 0) + ' ' + ND(0, 0, 0) + ' ' + ND(-2.25, 0, 0));
        O.Observe('N=1', ND(1.5, 0, 1) + ' ' + ND(0, 0, 1) + ' ' + ND(-2.25, 0, 1));
        O.Observe('N=2', ND(1.5, 0, 2) + ' ' + ND(0, 0, 2) + ' ' + ND(-2.25, 0, 2));
        O.Observe('N=3', ND(1.5, 0, 3) + ' ' + ND(0, 0, 3) + ' ' + ND(-2.25, 0, 3));
        O.Observe('N=4', ND(1.5, 0, 4) + ' ' + ND(0, 0, 4) + ' ' + ND(-2.25, 0, 4));
        O.Observe('N=5', ND(1.5, 0, 5) + ' ' + ND(0, 0, 5) + ' ' + ND(-2.25, 0, 5));
        O.Observe('N=6', ND(1.5, 0, 6) + ' ' + ND(0, 0, 6) + ' ' + ND(-2.25, 0, 6));
        O.Observe('N=7', ND(1.5, 0, 7) + ' ' + ND(0, 0, 7) + ' ' + ND(-2.25, 0, 7));
        O.Observe('N=8', ND(1.5, 0, 8) + ' ' + ND(0, 0, 8) + ' ' + ND(-2.25, 0, 8));
        O.Observe('N=9', ND(1.5, 0, 9) + ' ' + ND(0, 0, 9) + ' ' + ND(-2.25, 0, 9));
        O.Observe('N=10', ND(1.5, 0, 10) + ' ' + ND(0, 0, 10) + ' ' + ND(-2.25, 0, 10));
        O.Observe('N=11', ND(1.5, 0, 11) + ' ' + ND(0, 0, 11) + ' ' + ND(-2.25, 0, 11));
        O.Observe('N=-1', ND(1.5, 0, -1) + ' ' + ND(0, 0, -1) + ' ' + ND(-2.25, 0, -1));
        O.Observe('errors', ErrList());
        O.Expect('N=0', '[1.5] [0] [-2.25]');
        O.Expect('N=1', '[1.5] [0] [-2.25]');
        O.Expect('N=2', '[1.5] [0] [-2.25]');
        O.Expect('N=3', '[1.5 ] [0 ] [2.25-]');
        O.Expect('N=4', '[1.5 ] [0 ] [2.25-]');
        O.Expect('N=5', 'E1 E1 E1');
        O.Expect('N=6', 'E2 E2 E2');
        O.Expect('N=7', 'E3 E3 E3');
        O.Expect('N=8', 'E4 E4 E4');
        O.Expect('N=9', '[1.5] [0] [-2.25]');
        O.Expect('N=10', 'E5 E5 E5');
        O.Expect('N=11', 'E6 E6 E6');
        O.Expect('N=-1', 'E7 E7 E7');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 5 does not exist for the type ''Decimal''. | E2=InvalidStandardFormat: Standard format number 6 does not exist for the type ''Decimal''. | E3=InvalidStandardFormat: Standard format number 7 does not exist for the type ''Decimal''. | E4=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Decimal''. | E5=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Decimal''. | E6=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Decimal''. | E7=InvalidStandardFormat: Standard format number -1 does not exist for the type ''Decimal''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1033_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,0> L0', FDt(20260115D, 0, '<Standard Format,0>') + ' ' + FDt(0D, 0, '<Standard Format,0>'));
        O.Observe('<Standard Format,1> L0', FDt(20260115D, 0, '<Standard Format,1>') + ' ' + FDt(0D, 0, '<Standard Format,1>'));
        O.Observe('<Standard Format,2> L0', FDt(20260115D, 0, '<Standard Format,2>') + ' ' + FDt(0D, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FDt(20260115D, 5, '<Standard Format,2>') + ' ' + FDt(0D, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,3> L0', FDt(20260115D, 0, '<Standard Format,3>') + ' ' + FDt(0D, 0, '<Standard Format,3>'));
        O.Observe('<Standard Format,4> L0', FDt(20260115D, 0, '<Standard Format,4>') + ' ' + FDt(0D, 0, '<Standard Format,4>'));
        O.Observe('<Standard Format,5> L0', FDt(20260115D, 0, '<Standard Format,5>') + ' ' + FDt(0D, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FDt(20260115D, 5, '<Standard Format,5>') + ' ' + FDt(0D, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,6> L0', FDt(20260115D, 0, '<Standard Format,6>') + ' ' + FDt(0D, 0, '<Standard Format,6>'));
        O.Observe('<Standard Format,7> L0', FDt(20260115D, 0, '<Standard Format,7>') + ' ' + FDt(0D, 0, '<Standard Format,7>'));
        O.Observe('<Standard Format,8> L0', FDt(20260115D, 0, '<Standard Format,8>') + ' ' + FDt(0D, 0, '<Standard Format,8>'));
        O.Observe('<Standard Format,9> L0', FDt(20260115D, 0, '<Standard Format,9>') + ' ' + FDt(0D, 0, '<Standard Format,9>'));
        O.Observe('<Standard Format,10> L0', FDt(20260115D, 0, '<Standard Format,10>') + ' ' + FDt(0D, 0, '<Standard Format,10>'));
        O.Observe('<Standard Format,11> L0', FDt(20260115D, 0, '<Standard Format,11>') + ' ' + FDt(0D, 0, '<Standard Format,11>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,0> L0', '[01/15/26] []');
        O.Expect('<Standard Format,1> L0', '[01/15/26] []');
        O.Expect('<Standard Format,2> L0', '[011526D] []');
        O.Expect('<Standard Format,2> L5', '[01152] [     ]');
        O.Expect('<Standard Format,3> L0', '[26/01/15] []');
        O.Expect('<Standard Format,4> L0', '[January 15, 2026] []');
        O.Expect('<Standard Format,5> L0', '[011526] []');
        O.Expect('<Standard Format,5> L5', '[01152] [     ]');
        O.Expect('<Standard Format,6> L0', '[260115] []');
        O.Expect('<Standard Format,7> L0', '[Jan 15, 2026] []');
        O.Expect('<Standard Format,8> L0', 'E1 []');
        O.Expect('<Standard Format,9> L0', '[2026-01-15] []');
        O.Expect('<Standard Format,10> L0', 'E2 []');
        O.Expect('<Standard Format,11> L0', 'E3 []');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Date''. | E2=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Date''. | E3=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Date''. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1033_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Standard Format,99> L0', FDt(20260115D, 0, '<Standard Format,99>') + ' ' + FDt(0D, 0, '<Standard Format,99>'));
        O.Observe('<Standard Format,0><Foo> L0', FDt(20260115D, 0, '<Standard Format,0><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,0><Foo>'));
        O.Observe('<Foo><Standard Format,0> L0', FDt(20260115D, 0, '<Foo><Standard Format,0>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,0>'));
        O.Observe('<Standard Format,1><Foo> L0', FDt(20260115D, 0, '<Standard Format,1><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,1><Foo>'));
        O.Observe('<Foo><Standard Format,1> L0', FDt(20260115D, 0, '<Foo><Standard Format,1>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,1>'));
        O.Observe('<Standard Format,2><Foo> L0', FDt(20260115D, 0, '<Standard Format,2><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FDt(20260115D, 5, '<Standard Format,2><Foo>') + ' ' + FDt(0D, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FDt(20260115D, 0, '<Foo><Standard Format,2>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FDt(20260115D, 5, '<Foo><Standard Format,2>') + ' ' + FDt(0D, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,3><Foo> L0', FDt(20260115D, 0, '<Standard Format,3><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,3><Foo>'));
        O.Observe('<Foo><Standard Format,3> L0', FDt(20260115D, 0, '<Foo><Standard Format,3>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,3>'));
        O.Observe('<Standard Format,4><Foo> L0', FDt(20260115D, 0, '<Standard Format,4><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,4><Foo>'));
        O.Observe('<Foo><Standard Format,4> L0', FDt(20260115D, 0, '<Foo><Standard Format,4>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,4>'));
        O.Observe('<Standard Format,5><Foo> L0', FDt(20260115D, 0, '<Standard Format,5><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FDt(20260115D, 5, '<Standard Format,5><Foo>') + ' ' + FDt(0D, 5, '<Standard Format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,99> L0', 'E1 []');
        O.Expect('<Standard Format,0><Foo> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,0> L0', 'E2 E2');
        O.Expect('<Standard Format,1><Foo> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,1> L0', 'E2 E2');
        O.Expect('<Standard Format,2><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,2><Foo> L5', 'E2 E2');
        O.Expect('<Foo><Standard Format,2> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,2> L5', 'E2 E2');
        O.Expect('<Standard Format,3><Foo> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,3> L0', 'E2 E2');
        O.Expect('<Standard Format,4><Foo> L0', 'E2 E2');
        O.Expect('<Foo><Standard Format,4> L0', 'E2 E2');
        O.Expect('<Standard Format,5><Foo> L0', 'E2 E2');
        O.Expect('<Standard Format,5><Foo> L5', 'E2 E2');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 99 does not exist for the type ''Date''. | E2=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1033_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><Standard Format,5> L0', FDt(20260115D, 0, '<Foo><Standard Format,5>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FDt(20260115D, 5, '<Foo><Standard Format,5>') + ' ' + FDt(0D, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,6><Foo> L0', FDt(20260115D, 0, '<Standard Format,6><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,6><Foo>'));
        O.Observe('<Foo><Standard Format,6> L0', FDt(20260115D, 0, '<Foo><Standard Format,6>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,6>'));
        O.Observe('<Standard Format,7><Foo> L0', FDt(20260115D, 0, '<Standard Format,7><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,7><Foo>'));
        O.Observe('<Foo><Standard Format,7> L0', FDt(20260115D, 0, '<Foo><Standard Format,7>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,7>'));
        O.Observe('<Standard Format,8><Foo> L0', FDt(20260115D, 0, '<Standard Format,8><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,8><Foo>'));
        O.Observe('<Foo><Standard Format,8> L0', FDt(20260115D, 0, '<Foo><Standard Format,8>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,8>'));
        O.Observe('<Standard Format,9><Foo> L0', FDt(20260115D, 0, '<Standard Format,9><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,9><Foo>'));
        O.Observe('<Foo><Standard Format,9> L0', FDt(20260115D, 0, '<Foo><Standard Format,9>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,9>'));
        O.Observe('<Standard Format,10><Foo> L0', FDt(20260115D, 0, '<Standard Format,10><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,10><Foo>'));
        O.Observe('<Foo><Standard Format,10> L0', FDt(20260115D, 0, '<Foo><Standard Format,10>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,10>'));
        O.Observe('<Standard Format,2><Number,x> L0', FDt(20260115D, 0, '<Standard Format,2><Number,x>') + ' ' + FDt(0D, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FDt(20260115D, 5, '<Standard Format,2><Number,x>') + ' ' + FDt(0D, 5, '<Standard Format,2><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,6><Foo> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,6> L0', 'E1 E1');
        O.Expect('<Standard Format,7><Foo> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,7> L0', 'E1 E1');
        O.Expect('<Standard Format,8><Foo> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,8> L0', 'E1 E1');
        O.Expect('<Standard Format,9><Foo> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,9> L0', 'E1 E1');
        O.Expect('<Standard Format,10><Foo> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,10> L0', 'E1 E1');
        O.Expect('<Standard Format,2><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,2><Number,x> L5', 'E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1033_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,2> L0', FDt(20260115D, 0, '<Number,x><Standard Format,2>') + ' ' + FDt(0D, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FDt(20260115D, 5, '<Number,x><Standard Format,2>') + ' ' + FDt(0D, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FDt(20260115D, 0, '<Standard Format,2><Month>') + ' ' + FDt(0D, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FDt(20260115D, 5, '<Standard Format,2><Month>') + ' ' + FDt(0D, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FDt(20260115D, 0, '<Month><Standard Format,2>') + ' ' + FDt(0D, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FDt(20260115D, 5, '<Month><Standard Format,2>') + ' ' + FDt(0D, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FDt(20260115D, 0, '<Standard Format,2><Number') + ' ' + FDt(0D, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FDt(20260115D, 5, '<Standard Format,2><Number') + ' ' + FDt(0D, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FDt(20260115D, 0, '<Number<Standard Format,2>') + ' ' + FDt(0D, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FDt(20260115D, 5, '<Number<Standard Format,2>') + ' ' + FDt(0D, 5, '<Number<Standard Format,2>'));
        O.Observe('<Standard Format,5><Number,x> L0', FDt(20260115D, 0, '<Standard Format,5><Number,x>') + ' ' + FDt(0D, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FDt(20260115D, 5, '<Standard Format,5><Number,x>') + ' ' + FDt(0D, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FDt(20260115D, 0, '<Number,x><Standard Format,5>') + ' ' + FDt(0D, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FDt(20260115D, 5, '<Number,x><Standard Format,5>') + ' ' + FDt(0D, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FDt(20260115D, 0, '<Standard Format,5><Month>') + ' ' + FDt(0D, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FDt(20260115D, 5, '<Standard Format,5><Month>') + ' ' + FDt(0D, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FDt(20260115D, 0, '<Month><Standard Format,5>') + ' ' + FDt(0D, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FDt(20260115D, 5, '<Month><Standard Format,5>') + ' ' + FDt(0D, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FDt(20260115D, 0, '<Standard Format,5><Number') + ' ' + FDt(0D, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FDt(20260115D, 5, '<Standard Format,5><Number') + ' ' + FDt(0D, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FDt(20260115D, 0, '<Number<Standard Format,5>') + ' ' + FDt(0D, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FDt(20260115D, 5, '<Number<Standard Format,5>') + ' ' + FDt(0D, 5, '<Number<Standard Format,5>'));
        O.Observe('<Standard Format,6><Number,x> L0', FDt(20260115D, 0, '<Standard Format,6><Number,x>') + ' ' + FDt(0D, 0, '<Standard Format,6><Number,x>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,2> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,2> L5', 'E1 E1');
        O.Expect('<Standard Format,2><Month> L0', '[011526D1] []');
        O.Expect('<Standard Format,2><Month> L5', '[01152] [     ]');
        O.Expect('<Month><Standard Format,2> L0', '[1\u0002] []');
        O.Expect('<Month><Standard Format,2> L5', '[   1\u0002] [     ]');
        O.Expect('<Standard Format,2><Number L0', 'E1 E1');
        O.Expect('<Standard Format,2><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,2> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,2> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Month> L0', '[0115261] []');
        O.Expect('<Standard Format,5><Month> L5', '[01152] [     ]');
        O.Expect('<Month><Standard Format,5> L0', 'E2 []');
        O.Expect('<Month><Standard Format,5> L5', 'E2 [     ]');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,6><Number,x> L0', 'E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1033_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Number,x><Standard Format,6> L0', FDt(20260115D, 0, '<Number,x><Standard Format,6>') + ' ' + FDt(0D, 0, '<Number,x><Standard Format,6>'));
        O.Observe('<Standard Format,6><Month> L0', FDt(20260115D, 0, '<Standard Format,6><Month>') + ' ' + FDt(0D, 0, '<Standard Format,6><Month>'));
        O.Observe('<Month><Standard Format,6> L0', FDt(20260115D, 0, '<Month><Standard Format,6>') + ' ' + FDt(0D, 0, '<Month><Standard Format,6>'));
        O.Observe('<Standard Format,6><Number L0', FDt(20260115D, 0, '<Standard Format,6><Number') + ' ' + FDt(0D, 0, '<Standard Format,6><Number'));
        O.Observe('<Number<Standard Format,6> L0', FDt(20260115D, 0, '<Number<Standard Format,6>') + ' ' + FDt(0D, 0, '<Number<Standard Format,6>'));
        O.Observe('<standard format,2> L0', FDt(20260115D, 0, '<standard format,2>') + ' ' + FDt(0D, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FDt(20260115D, 5, '<standard format,2>') + ' ' + FDt(0D, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FDt(20260115D, 0, '<standard format,2><Foo>') + ' ' + FDt(0D, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FDt(20260115D, 5, '<standard format,2><Foo>') + ' ' + FDt(0D, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FDt(20260115D, 0, '<Foo><standard format,2>') + ' ' + FDt(0D, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FDt(20260115D, 5, '<Foo><standard format,2>') + ' ' + FDt(0D, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FDt(20260115D, 0, '<standard format,2><Month>') + ' ' + FDt(0D, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FDt(20260115D, 5, '<standard format,2><Month>') + ' ' + FDt(0D, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FDt(20260115D, 0, '<Month><standard format,2>') + ' ' + FDt(0D, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FDt(20260115D, 5, '<Month><standard format,2>') + ' ' + FDt(0D, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FDt(20260115D, 0, '<standard format,5>') + ' ' + FDt(0D, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FDt(20260115D, 5, '<standard format,5>') + ' ' + FDt(0D, 5, '<standard format,5>'));
        O.Observe('<standard format,5><Foo> L0', FDt(20260115D, 0, '<standard format,5><Foo>') + ' ' + FDt(0D, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FDt(20260115D, 5, '<standard format,5><Foo>') + ' ' + FDt(0D, 5, '<standard format,5><Foo>'));
        O.Observe('errors', ErrList());
        O.Expect('<Number,x><Standard Format,6> L0', 'E1 E1');
        O.Expect('<Standard Format,6><Month> L0', '[2601151] []');
        O.Expect('<Month><Standard Format,6> L0', 'E2 []');
        O.Expect('<Standard Format,6><Number L0', 'E1 E1');
        O.Expect('<Number<Standard Format,6> L0', 'E1 E1');
        O.Expect('<standard format,2> L0', '[011526D] []');
        O.Expect('<standard format,2> L5', '[01152] [     ]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1');
        O.Expect('<standard format,2><Month> L0', '[011526D1] []');
        O.Expect('<standard format,2><Month> L5', '[01152] [     ]');
        O.Expect('<Month><standard format,2> L0', '[1\u0002] []');
        O.Expect('<Month><standard format,2> L5', '[   1\u0002] [     ]');
        O.Expect('<standard format,5> L0', '[011526] []');
        O.Expect('<standard format,5> L5', '[01152] [     ]');
        O.Expect('<standard format,5><Foo> L0', 'E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1033_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('<Foo><standard format,5> L0', FDt(20260115D, 0, '<Foo><standard format,5>') + ' ' + FDt(0D, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FDt(20260115D, 5, '<Foo><standard format,5>') + ' ' + FDt(0D, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FDt(20260115D, 0, '<standard format,5><Month>') + ' ' + FDt(0D, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FDt(20260115D, 5, '<standard format,5><Month>') + ' ' + FDt(0D, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FDt(20260115D, 0, '<Month><standard format,5>') + ' ' + FDt(0D, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FDt(20260115D, 5, '<Month><standard format,5>') + ' ' + FDt(0D, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FDt(20260115D, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FDt(0D, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FDt(20260115D, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FDt(0D, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FDt(20260115D, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FDt(0D, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FDt(20260115D, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FDt(0D, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FDt(20260115D, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FDt(0D, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FDt(20260115D, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FDt(0D, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FDt(20260115D, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FDt(0D, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FDt(20260115D, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FDt(0D, 5, '<Standard Format,2><Standard Format,5>'));
        O.Observe('errors', ErrList());
        O.Expect('<Foo><standard format,5> L0', 'E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1');
        O.Expect('<standard format,5><Month> L0', '[0115261] []');
        O.Expect('<standard format,5><Month> L5', '[01152] [     ]');
        O.Expect('<Month><standard format,5> L0', 'E2 []');
        O.Expect('<Month><standard format,5> L5', 'E2 [     ]');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', '[011526011526D] []');
        O.Expect('<Standard Format,5><Standard Format,2> L5', '[01152] [     ]');
        O.Expect('<Standard Format,2><Standard Format,5> L0', '[011526D011526] []');
        O.Expect('<Standard Format,2><Standard Format,5> L5', '[01152] [     ]');
        O.Expect('errors', 'E1=InvalidFormatString: An invalid field or attribute has been specified for the ''Format'' property.\\<fmt> | E2=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1031_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,2> L0', FDt(20260115D, 0, '<Standard Format,2>') + ' ' + FDt(0D, 0, '<Standard Format,2>'));
        O.Observe('<Standard Format,2> L5', FDt(20260115D, 5, '<Standard Format,2>') + ' ' + FDt(0D, 5, '<Standard Format,2>'));
        O.Observe('<Standard Format,5> L0', FDt(20260115D, 0, '<Standard Format,5>') + ' ' + FDt(0D, 0, '<Standard Format,5>'));
        O.Observe('<Standard Format,5> L5', FDt(20260115D, 5, '<Standard Format,5>') + ' ' + FDt(0D, 5, '<Standard Format,5>'));
        O.Observe('<Standard Format,2><Foo> L0', FDt(20260115D, 0, '<Standard Format,2><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,2><Foo>'));
        O.Observe('<Standard Format,2><Foo> L5', FDt(20260115D, 5, '<Standard Format,2><Foo>') + ' ' + FDt(0D, 5, '<Standard Format,2><Foo>'));
        O.Observe('<Foo><Standard Format,2> L0', FDt(20260115D, 0, '<Foo><Standard Format,2>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,2>'));
        O.Observe('<Foo><Standard Format,2> L5', FDt(20260115D, 5, '<Foo><Standard Format,2>') + ' ' + FDt(0D, 5, '<Foo><Standard Format,2>'));
        O.Observe('<Standard Format,5><Foo> L0', FDt(20260115D, 0, '<Standard Format,5><Foo>') + ' ' + FDt(0D, 0, '<Standard Format,5><Foo>'));
        O.Observe('<Standard Format,5><Foo> L5', FDt(20260115D, 5, '<Standard Format,5><Foo>') + ' ' + FDt(0D, 5, '<Standard Format,5><Foo>'));
        O.Observe('<Foo><Standard Format,5> L0', FDt(20260115D, 0, '<Foo><Standard Format,5>') + ' ' + FDt(0D, 0, '<Foo><Standard Format,5>'));
        O.Observe('<Foo><Standard Format,5> L5', FDt(20260115D, 5, '<Foo><Standard Format,5>') + ' ' + FDt(0D, 5, '<Foo><Standard Format,5>'));
        O.Observe('<Standard Format,2><Number,x> L0', FDt(20260115D, 0, '<Standard Format,2><Number,x>') + ' ' + FDt(0D, 0, '<Standard Format,2><Number,x>'));
        O.Observe('<Standard Format,2><Number,x> L5', FDt(20260115D, 5, '<Standard Format,2><Number,x>') + ' ' + FDt(0D, 5, '<Standard Format,2><Number,x>'));
        O.Observe('<Number,x><Standard Format,2> L0', FDt(20260115D, 0, '<Number,x><Standard Format,2>') + ' ' + FDt(0D, 0, '<Number,x><Standard Format,2>'));
        O.Observe('<Number,x><Standard Format,2> L5', FDt(20260115D, 5, '<Number,x><Standard Format,2>') + ' ' + FDt(0D, 5, '<Number,x><Standard Format,2>'));
        O.Observe('<Standard Format,2><Month> L0', FDt(20260115D, 0, '<Standard Format,2><Month>') + ' ' + FDt(0D, 0, '<Standard Format,2><Month>'));
        O.Observe('<Standard Format,2><Month> L5', FDt(20260115D, 5, '<Standard Format,2><Month>') + ' ' + FDt(0D, 5, '<Standard Format,2><Month>'));
        O.Observe('<Month><Standard Format,2> L0', FDt(20260115D, 0, '<Month><Standard Format,2>') + ' ' + FDt(0D, 0, '<Month><Standard Format,2>'));
        O.Observe('<Month><Standard Format,2> L5', FDt(20260115D, 5, '<Month><Standard Format,2>') + ' ' + FDt(0D, 5, '<Month><Standard Format,2>'));
        O.Observe('<Standard Format,2><Number L0', FDt(20260115D, 0, '<Standard Format,2><Number') + ' ' + FDt(0D, 0, '<Standard Format,2><Number'));
        O.Observe('<Standard Format,2><Number L5', FDt(20260115D, 5, '<Standard Format,2><Number') + ' ' + FDt(0D, 5, '<Standard Format,2><Number'));
        O.Observe('<Number<Standard Format,2> L0', FDt(20260115D, 0, '<Number<Standard Format,2>') + ' ' + FDt(0D, 0, '<Number<Standard Format,2>'));
        O.Observe('<Number<Standard Format,2> L5', FDt(20260115D, 5, '<Number<Standard Format,2>') + ' ' + FDt(0D, 5, '<Number<Standard Format,2>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,2> L0', '[011526D] []');
        O.Expect('<Standard Format,2> L5', '[01152] [     ]');
        O.Expect('<Standard Format,5> L0', '[011526] []');
        O.Expect('<Standard Format,5> L5', '[01152] [     ]');
        O.Expect('<Standard Format,2><Foo> L0', 'E1 E1');
        O.Expect('<Standard Format,2><Foo> L5', 'E1 E1');
        O.Expect('<Foo><Standard Format,2> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,2> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Foo> L0', 'E1 E1');
        O.Expect('<Standard Format,5><Foo> L5', 'E1 E1');
        O.Expect('<Foo><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Foo><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,2><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,2><Number,x> L5', 'E1 E1');
        O.Expect('<Number,x><Standard Format,2> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,2> L5', 'E1 E1');
        O.Expect('<Standard Format,2><Month> L0', '[011526D1] []');
        O.Expect('<Standard Format,2><Month> L5', '[01152] [     ]');
        O.Expect('<Month><Standard Format,2> L0', '[1\u0002] []');
        O.Expect('<Month><Standard Format,2> L5', '[   1\u0002] [     ]');
        O.Expect('<Standard Format,2><Number L0', 'E1 E1');
        O.Expect('<Standard Format,2><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,2> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,2> L5', 'E1 E1');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1031_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<Standard Format,5><Number,x> L0', FDt(20260115D, 0, '<Standard Format,5><Number,x>') + ' ' + FDt(0D, 0, '<Standard Format,5><Number,x>'));
        O.Observe('<Standard Format,5><Number,x> L5', FDt(20260115D, 5, '<Standard Format,5><Number,x>') + ' ' + FDt(0D, 5, '<Standard Format,5><Number,x>'));
        O.Observe('<Number,x><Standard Format,5> L0', FDt(20260115D, 0, '<Number,x><Standard Format,5>') + ' ' + FDt(0D, 0, '<Number,x><Standard Format,5>'));
        O.Observe('<Number,x><Standard Format,5> L5', FDt(20260115D, 5, '<Number,x><Standard Format,5>') + ' ' + FDt(0D, 5, '<Number,x><Standard Format,5>'));
        O.Observe('<Standard Format,5><Month> L0', FDt(20260115D, 0, '<Standard Format,5><Month>') + ' ' + FDt(0D, 0, '<Standard Format,5><Month>'));
        O.Observe('<Standard Format,5><Month> L5', FDt(20260115D, 5, '<Standard Format,5><Month>') + ' ' + FDt(0D, 5, '<Standard Format,5><Month>'));
        O.Observe('<Month><Standard Format,5> L0', FDt(20260115D, 0, '<Month><Standard Format,5>') + ' ' + FDt(0D, 0, '<Month><Standard Format,5>'));
        O.Observe('<Month><Standard Format,5> L5', FDt(20260115D, 5, '<Month><Standard Format,5>') + ' ' + FDt(0D, 5, '<Month><Standard Format,5>'));
        O.Observe('<Standard Format,5><Number L0', FDt(20260115D, 0, '<Standard Format,5><Number') + ' ' + FDt(0D, 0, '<Standard Format,5><Number'));
        O.Observe('<Standard Format,5><Number L5', FDt(20260115D, 5, '<Standard Format,5><Number') + ' ' + FDt(0D, 5, '<Standard Format,5><Number'));
        O.Observe('<Number<Standard Format,5> L0', FDt(20260115D, 0, '<Number<Standard Format,5>') + ' ' + FDt(0D, 0, '<Number<Standard Format,5>'));
        O.Observe('<Number<Standard Format,5> L5', FDt(20260115D, 5, '<Number<Standard Format,5>') + ' ' + FDt(0D, 5, '<Number<Standard Format,5>'));
        O.Observe('<standard format,2> L0', FDt(20260115D, 0, '<standard format,2>') + ' ' + FDt(0D, 0, '<standard format,2>'));
        O.Observe('<standard format,2> L5', FDt(20260115D, 5, '<standard format,2>') + ' ' + FDt(0D, 5, '<standard format,2>'));
        O.Observe('<standard format,2><Foo> L0', FDt(20260115D, 0, '<standard format,2><Foo>') + ' ' + FDt(0D, 0, '<standard format,2><Foo>'));
        O.Observe('<standard format,2><Foo> L5', FDt(20260115D, 5, '<standard format,2><Foo>') + ' ' + FDt(0D, 5, '<standard format,2><Foo>'));
        O.Observe('<Foo><standard format,2> L0', FDt(20260115D, 0, '<Foo><standard format,2>') + ' ' + FDt(0D, 0, '<Foo><standard format,2>'));
        O.Observe('<Foo><standard format,2> L5', FDt(20260115D, 5, '<Foo><standard format,2>') + ' ' + FDt(0D, 5, '<Foo><standard format,2>'));
        O.Observe('<standard format,2><Month> L0', FDt(20260115D, 0, '<standard format,2><Month>') + ' ' + FDt(0D, 0, '<standard format,2><Month>'));
        O.Observe('<standard format,2><Month> L5', FDt(20260115D, 5, '<standard format,2><Month>') + ' ' + FDt(0D, 5, '<standard format,2><Month>'));
        O.Observe('<Month><standard format,2> L0', FDt(20260115D, 0, '<Month><standard format,2>') + ' ' + FDt(0D, 0, '<Month><standard format,2>'));
        O.Observe('<Month><standard format,2> L5', FDt(20260115D, 5, '<Month><standard format,2>') + ' ' + FDt(0D, 5, '<Month><standard format,2>'));
        O.Observe('<standard format,5> L0', FDt(20260115D, 0, '<standard format,5>') + ' ' + FDt(0D, 0, '<standard format,5>'));
        O.Observe('<standard format,5> L5', FDt(20260115D, 5, '<standard format,5>') + ' ' + FDt(0D, 5, '<standard format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<Standard Format,5><Number,x> L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number,x> L5', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number,x><Standard Format,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Month> L0', '[0115261] []');
        O.Expect('<Standard Format,5><Month> L5', '[01152] [     ]');
        O.Expect('<Month><Standard Format,5> L0', 'E2 []');
        O.Expect('<Month><Standard Format,5> L5', 'E2 [     ]');
        O.Expect('<Standard Format,5><Number L0', 'E1 E1');
        O.Expect('<Standard Format,5><Number L5', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L0', 'E1 E1');
        O.Expect('<Number<Standard Format,5> L5', 'E1 E1');
        O.Expect('<standard format,2> L0', '[011526D] []');
        O.Expect('<standard format,2> L5', '[01152] [     ]');
        O.Expect('<standard format,2><Foo> L0', 'E1 E1');
        O.Expect('<standard format,2><Foo> L5', 'E1 E1');
        O.Expect('<Foo><standard format,2> L0', 'E1 E1');
        O.Expect('<Foo><standard format,2> L5', 'E1 E1');
        O.Expect('<standard format,2><Month> L0', '[011526D1] []');
        O.Expect('<standard format,2><Month> L5', '[01152] [     ]');
        O.Expect('<Month><standard format,2> L0', '[1\u0002] []');
        O.Expect('<Month><standard format,2> L5', '[   1\u0002] [     ]');
        O.Expect('<standard format,5> L0', '[011526] []');
        O.Expect('<standard format,5> L5', '[01152] [     ]');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure Format_Date_1031_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        GlobalLanguage(1031);
        O.Observe('<standard format,5><Foo> L0', FDt(20260115D, 0, '<standard format,5><Foo>') + ' ' + FDt(0D, 0, '<standard format,5><Foo>'));
        O.Observe('<standard format,5><Foo> L5', FDt(20260115D, 5, '<standard format,5><Foo>') + ' ' + FDt(0D, 5, '<standard format,5><Foo>'));
        O.Observe('<Foo><standard format,5> L0', FDt(20260115D, 0, '<Foo><standard format,5>') + ' ' + FDt(0D, 0, '<Foo><standard format,5>'));
        O.Observe('<Foo><standard format,5> L5', FDt(20260115D, 5, '<Foo><standard format,5>') + ' ' + FDt(0D, 5, '<Foo><standard format,5>'));
        O.Observe('<standard format,5><Month> L0', FDt(20260115D, 0, '<standard format,5><Month>') + ' ' + FDt(0D, 0, '<standard format,5><Month>'));
        O.Observe('<standard format,5><Month> L5', FDt(20260115D, 5, '<standard format,5><Month>') + ' ' + FDt(0D, 5, '<standard format,5><Month>'));
        O.Observe('<Month><standard format,5> L0', FDt(20260115D, 0, '<Month><standard format,5>') + ' ' + FDt(0D, 0, '<Month><standard format,5>'));
        O.Observe('<Month><standard format,5> L5', FDt(20260115D, 5, '<Month><standard format,5>') + ' ' + FDt(0D, 5, '<Month><standard format,5>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L0', FDt(20260115D, 0, '<STANDARD FORMAT,5><Foo>') + ' ' + FDt(0D, 0, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<STANDARD FORMAT,5><Foo> L5', FDt(20260115D, 5, '<STANDARD FORMAT,5><Foo>') + ' ' + FDt(0D, 5, '<STANDARD FORMAT,5><Foo>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L0', FDt(20260115D, 0, '<Foo><STANDARD FORMAT,5>') + ' ' + FDt(0D, 0, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Foo><STANDARD FORMAT,5> L5', FDt(20260115D, 5, '<Foo><STANDARD FORMAT,5>') + ' ' + FDt(0D, 5, '<Foo><STANDARD FORMAT,5>'));
        O.Observe('<Standard Format,5><Standard Format,2> L0', FDt(20260115D, 0, '<Standard Format,5><Standard Format,2>') + ' ' + FDt(0D, 0, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,5><Standard Format,2> L5', FDt(20260115D, 5, '<Standard Format,5><Standard Format,2>') + ' ' + FDt(0D, 5, '<Standard Format,5><Standard Format,2>'));
        O.Observe('<Standard Format,2><Standard Format,5> L0', FDt(20260115D, 0, '<Standard Format,2><Standard Format,5>') + ' ' + FDt(0D, 0, '<Standard Format,2><Standard Format,5>'));
        O.Observe('<Standard Format,2><Standard Format,5> L5', FDt(20260115D, 5, '<Standard Format,2><Standard Format,5>') + ' ' + FDt(0D, 5, '<Standard Format,2><Standard Format,5>'));
        GlobalLanguage(1033);
        O.Observe('errors', ErrList());
        O.Expect('<standard format,5><Foo> L0', 'E1 E1');
        O.Expect('<standard format,5><Foo> L5', 'E1 E1');
        O.Expect('<Foo><standard format,5> L0', 'E1 E1');
        O.Expect('<Foo><standard format,5> L5', 'E1 E1');
        O.Expect('<standard format,5><Month> L0', '[0115261] []');
        O.Expect('<standard format,5><Month> L5', '[01152] [     ]');
        O.Expect('<Month><standard format,5> L0', 'E2 []');
        O.Expect('<Month><standard format,5> L5', 'E2 [     ]');
        O.Expect('<STANDARD FORMAT,5><Foo> L0', 'E1 E1');
        O.Expect('<STANDARD FORMAT,5><Foo> L5', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L0', 'E1 E1');
        O.Expect('<Foo><STANDARD FORMAT,5> L5', 'E1 E1');
        O.Expect('<Standard Format,5><Standard Format,2> L0', '[011526011526D] []');
        O.Expect('<Standard Format,5><Standard Format,2> L5', '[01152] [     ]');
        O.Expect('<Standard Format,2><Standard Format,5> L0', '[011526D011526] []');
        O.Expect('<Standard Format,2><Standard Format,5> L5', '[01152] [     ]');
        O.Expect('errors', 'E1=InvalidFormatString: Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<fmt> | E2=AL:IndexOutOfRange: Index was outside the bounds of the array. | ');
        O.Verify();
    end;



    [Test]
    procedure FormatNumber_Date()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('N=0', NDt(20260115D, 0, 0) + ' ' + NDt(0D, 0, 0));
        O.Observe('N=1', NDt(20260115D, 0, 1) + ' ' + NDt(0D, 0, 1));
        O.Observe('N=2', NDt(20260115D, 0, 2) + ' ' + NDt(0D, 0, 2));
        O.Observe('N=3', NDt(20260115D, 0, 3) + ' ' + NDt(0D, 0, 3));
        O.Observe('N=4', NDt(20260115D, 0, 4) + ' ' + NDt(0D, 0, 4));
        O.Observe('N=5', NDt(20260115D, 0, 5) + ' ' + NDt(0D, 0, 5));
        O.Observe('N=6', NDt(20260115D, 0, 6) + ' ' + NDt(0D, 0, 6));
        O.Observe('N=7', NDt(20260115D, 0, 7) + ' ' + NDt(0D, 0, 7));
        O.Observe('N=8', NDt(20260115D, 0, 8) + ' ' + NDt(0D, 0, 8));
        O.Observe('N=9', NDt(20260115D, 0, 9) + ' ' + NDt(0D, 0, 9));
        O.Observe('N=10', NDt(20260115D, 0, 10) + ' ' + NDt(0D, 0, 10));
        O.Observe('N=11', NDt(20260115D, 0, 11) + ' ' + NDt(0D, 0, 11));
        O.Observe('N=-1', NDt(20260115D, 0, -1) + ' ' + NDt(0D, 0, -1));
        O.Observe('errors', ErrList());
        O.Expect('N=0', '[01/15/26] []');
        O.Expect('N=1', '[01/15/26] []');
        O.Expect('N=2', '[011526D] []');
        O.Expect('N=3', '[26/01/15] []');
        O.Expect('N=4', '[January 15, 2026] []');
        O.Expect('N=5', '[011526] []');
        O.Expect('N=6', '[260115] []');
        O.Expect('N=7', '[Jan 15, 2026] []');
        O.Expect('N=8', 'E1 []');
        O.Expect('N=9', '[2026-01-15] []');
        O.Expect('N=10', 'E2 []');
        O.Expect('N=11', 'E3 []');
        O.Expect('N=-1', 'E4 []');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 8 does not exist for the type ''Date''. | E2=InvalidStandardFormat: Standard format number 10 does not exist for the type ''Date''. | E3=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Date''. | E4=InvalidStandardFormat: Standard format number -1 does not exist for the type ''Date''. | ');
        O.Verify();
    end;



    [TryFunction]
    local procedure TryLit0(var R: Text)
    begin
        R := Format(true, 0, 11);
    end;

    [TryFunction]
    local procedure TryLit1(var R: Text)
    begin
        R := Format(false, 0, -1);
    end;

    [TryFunction]
    local procedure TryLit2(var R: Text)
    begin
        R := Format(5, 0, 11);
    end;

    [TryFunction]
    local procedure TryLit3(var R: Text)
    begin
        R := Format(5, 0, -1);
    end;

    [TryFunction]
    local procedure TryLit4(var R: Text)
    begin
        R := Format(1.5, 0, 11);
    end;

    [TryFunction]
    local procedure TryLit5(var R: Text)
    begin
        R := Format(1.5, 0, 99);
    end;

    [TryFunction]
    local procedure TryLit6(var R: Text)
    begin
        R := Format(20260115D, 0, 11);
    end;

    [TryFunction]
    local procedure TryLit7(var R: Text)
    begin
        R := Format(20260115D, 0, -1);
    end;

    local procedure LitCell(I: Integer): Text
    var
        R: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        CurFmt := 'FMTNONE';
        case I of
            0:
                Ok := TryLit0(R);
            1:
                Ok := TryLit1(R);
            2:
                Ok := TryLit2(R);
            3:
                Ok := TryLit3(R);
            4:
                Ok := TryLit4(R);
            5:
                Ok := TryLit5(R);
            6:
                Ok := TryLit6(R);
            7:
                Ok := TryLit7(R);
        end;
        if Ok then
            exit('[' + R + ']');
        exit(Tag());
    end;

    [Test]
    procedure FormatNumber_Literal()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Errs);
        O.Observe('Boolean true, 11', LitCell(0));
        O.Observe('Boolean false, -1', LitCell(1));
        O.Observe('Integer 5, 11', LitCell(2));
        O.Observe('Integer 5, -1', LitCell(3));
        O.Observe('Decimal 1.5, 11', LitCell(4));
        O.Observe('Decimal 1.5, 99', LitCell(5));
        O.Observe('Date 20260115D, 11', LitCell(6));
        O.Observe('Date 20260115D, -1', LitCell(7));
        O.Observe('errors', ErrList());
        O.Expect('Boolean true, 11', 'E1');
        O.Expect('Boolean false, -1', 'E2');
        O.Expect('Integer 5, 11', 'E3');
        O.Expect('Integer 5, -1', 'E4');
        O.Expect('Decimal 1.5, 11', 'E5');
        O.Expect('Decimal 1.5, 99', 'E6');
        O.Expect('Date 20260115D, 11', 'E7');
        O.Expect('Date 20260115D, -1', 'E8');
        O.Expect('errors', 'E1=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Char''. | E2=InvalidStandardFormat: Standard format number -1 does not exist for the type ''Char''. | E3=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Integer''. | E4=InvalidStandardFormat: Standard format number -1 does not exist for the type ''Integer''. | E5=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Decimal''. | E6=InvalidStandardFormat: Standard format number 99 does not exist for the type ''Decimal''. | E7=InvalidStandardFormat: Standard format number 11 does not exist for the type ''Date''. | E8=InvalidStandardFormat: Standard format number -1 does not exist for the type ''Date''. | ');
        O.Verify();
    end;



}
