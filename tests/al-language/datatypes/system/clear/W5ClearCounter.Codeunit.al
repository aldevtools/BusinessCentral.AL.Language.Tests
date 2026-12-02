// Batch 5, md:225 (Clear of a codeunit variable, of a report variable) and the Clear (fixes-7) row (Clear of an array passed by var).
// The counter codeunits are above the test codeunit; the SingleInstance one is used by this test codeunit only.

codeunit 67050 "W5 Clear Counter"
{
    var
        Counter: Integer;

    procedure Bump()
    begin
        Counter += 1;
    end;

    procedure Value(): Integer
    begin
        exit(Counter);
    end;
}

codeunit 67051 "W5 Clear Counter Single"
{
    SingleInstance = true;

    var
        Counter: Integer;

    procedure Bump()
    begin
        Counter += 1;
    end;

    procedure Value(): Integer
    begin
        exit(Counter);
    end;
}

report 67052 "W5 Clear Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    procedure SetMarker(NewMarker: Integer)
    begin
        Marker := NewMarker;
    end;

    procedure GetMarker(): Integer
    begin
        exit(Marker);
    end;

    var
        Marker: Integer;
}

codeunit 67053 "W5 Clear Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // md:225: a plain codeunit variable.
    [Test]
    procedure Clear_CodeunitVariable()
    var
        Observer: Codeunit "Probe Observer";
        Counter: Codeunit "W5 Clear Counter";
        Alias: Codeunit "W5 Clear Counter";
    begin
        Counter.Bump();
        Counter.Bump();
        Counter.Bump();
        Observer.Observe('before_clear', Format(Counter.Value()));
        Observer.Observe('alias_other_variable', Format(Alias.Value()));
        Clear(Counter);
        Observer.Observe('after_clear', Format(Counter.Value()));
        Counter.Bump();
        Observer.Observe('after_clear_and_bump', Format(Counter.Value()));
        Observer.Expect('before_clear', '3');
        Observer.Expect('alias_other_variable', '0');
        Observer.Expect('after_clear', '0');
        Observer.Expect('after_clear_and_bump', '1');
        Observer.Verify();
    end;

    // md:225: a SingleInstance codeunit variable: is the shared instance reset, and does a second variable see it?
    [Test]
    procedure Clear_SingleInstanceCodeunitVariable()
    var
        Observer: Codeunit "Probe Observer";
        First: Codeunit "W5 Clear Counter Single";
        Second: Codeunit "W5 Clear Counter Single";
    begin
        First.Bump();
        First.Bump();
        Observer.Observe('second_sees_first', Format(Second.Value()));
        Clear(First);
        Observer.Observe('first_after_clear', Format(First.Value()));
        Observer.Observe('second_after_clear_of_first', Format(Second.Value()));
        Clear(Second);
        Observer.Observe('second_after_own_clear', Format(Second.Value()));
        Observer.Expect('second_sees_first', '2');
        Observer.Expect('first_after_clear', '2');
        Observer.Expect('second_after_clear_of_first', '2');
        Observer.Expect('second_after_own_clear', '2');
        Observer.Verify();
    end;

    // md:225: a report variable that was never run.
    [Test]
    procedure Clear_ReportVariable_NotRun()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "W5 Clear Report";
    begin
        Rep.SetMarker(7);
        Observer.Observe('marker_before_clear', Format(Rep.GetMarker()));
        Clear(Rep);
        Observer.Observe('marker_after_clear', Format(Rep.GetMarker()));
        Observer.Expect('marker_before_clear', '7');
        Observer.Expect('marker_after_clear', '0');
        Observer.Verify();
    end;

    // Clear (fixes-7): an array passed by var is reset element by element in the caller.
    [Test]
    procedure Clear_ArrayPassedByVar()
    var
        Observer: Codeunit "Probe Observer";
        Numbers: array[3] of Integer;
    begin
        Numbers[1] := 11;
        Numbers[2] := 22;
        Numbers[3] := 33;
        ClearByVar(Numbers);
        Observer.Observe('n1', Format(Numbers[1]));
        Observer.Observe('n2', Format(Numbers[2]));
        Observer.Observe('n3', Format(Numbers[3]));
        Observer.Expect('n1', '0');
        Observer.Expect('n2', '0');
        Observer.Expect('n3', '0');
        Observer.Verify();
    end;

    // Clear (fixes-7): an array passed by value is not touched in the caller.
    [Test]
    procedure Clear_ArrayPassedByValue()
    var
        Observer: Codeunit "Probe Observer";
        Numbers: array[3] of Integer;
    begin
        Numbers[1] := 11;
        Numbers[2] := 22;
        Numbers[3] := 33;
        ClearByValue(Numbers);
        Observer.Observe('n1', Format(Numbers[1]));
        Observer.Observe('n2', Format(Numbers[2]));
        Observer.Observe('n3', Format(Numbers[3]));
        Observer.Expect('n1', '11');
        Observer.Expect('n2', '22');
        Observer.Expect('n3', '33');
        Observer.Verify();
    end;

    // Clear (fixes-7): one element, a text array, and a two-dimensional array.
    [Test]
    procedure Clear_ArrayElement_TextArray_Matrix()
    var
        Observer: Codeunit "Probe Observer";
        Names: array[3] of Text;
        Matrix: array[2, 2] of Integer;
        Flags: array[2] of Boolean;
        Dates: array[2] of Date;
    begin
        Names[1] := 'a';
        Names[2] := 'b';
        Names[3] := 'c';
        Clear(Names[2]);
        Observer.Observe('names_after_clear_of_element_2', Names[1] + '|' + Names[2] + '|' + Names[3]);
        Clear(Names);
        Observer.Observe('names_after_clear_all', Names[1] + '|' + Names[2] + '|' + Names[3]);
        Matrix[1, 1] := 1;
        Matrix[1, 2] := 2;
        Matrix[2, 1] := 3;
        Matrix[2, 2] := 4;
        Clear(Matrix);
        Observer.Observe('matrix_after_clear', Format(Matrix[1, 1]) + Format(Matrix[1, 2]) + Format(Matrix[2, 1]) + Format(Matrix[2, 2]));
        Flags[1] := true;
        Flags[2] := true;
        Clear(Flags);
        Observer.Observe('flags_after_clear', Format(Flags[1]) + Format(Flags[2]));
        Dates[1] := 20250101D;
        Clear(Dates);
        Observer.Observe('dates_after_clear', Format(Dates[1] = 0D));
        Observer.Expect('names_after_clear_of_element_2', 'a||c');
        Observer.Expect('names_after_clear_all', '||');
        Observer.Expect('matrix_after_clear', '0000');
        Observer.Expect('flags_after_clear', 'NoNo');
        Observer.Expect('dates_after_clear', 'Yes');
        Observer.Verify();
    end;

    local procedure ClearByVar(var Items: array[3] of Integer)
    begin
        Clear(Items);
    end;

    local procedure ClearByValue(Items: array[3] of Integer)
    begin
        Clear(Items);
    end;

    [Test]
    procedure Array_MultiDimensional_ClearAndCopy()
    var
        Observer: Codeunit "Probe Observer";
        M: array[2, 3] of Integer;
        N: array[2, 3] of Integer;
        T: array[2] of Text;
        B: array[2] of Boolean;
        D: array[2] of Date;
        r: Integer;
        c: Integer;
        Joined: Text;
    begin
        for r := 1 to 2 do
            for c := 1 to 3 do
                M[r, c] := r * 10 + c;
        asserterror CopyArray(N, M, 1);
        Observer.ObserveError('af172');
        N[1, 1] := 99;
        Observer.Observe('copy by assignment', Format(M[1, 1]) + '|' + Format(N[1, 1]) + '|' + Format(N[2, 3]));
        Clear(M);
        for r := 1 to 2 do
            for c := 1 to 3 do
                Joined += Format(M[r, c]) + ',';
        Observer.Observe('after Clear', Joined);
        Observer.Observe('N unchanged', Format(N[2, 2]));
        T[1] := 'x';
        B[1] := true;
        D[1] := DMY2Date(1, 1, 2000);
        Clear(T);
        Clear(B);
        Clear(D);
        Observer.Observe('T cleared', '[' + T[1] + ']');
        Observer.Observe('B cleared', Format(B[1]));
        Observer.Observe('D cleared', Format(D[1], 0, 9));
        Observer.Observe('len after clear', Format(ArrayLen(M)));
        Observer.Expect('af172|text', 'CopyArray: The source array must be one dimensional.');
        Observer.Expect('af172|code', 'ArrayDimension');
        Observer.Expect('copy by assignment', '11|99|0');
        Observer.Expect('after Clear', '0,0,0,0,0,0,');
        Observer.Expect('N unchanged', '0');
        Observer.Expect('T cleared', '[]');
        Observer.Expect('B cleared', 'No');
        Observer.Expect('D cleared', '');
        Observer.Expect('len after clear', '6');
        Observer.Verify();
    end;

    [Test]
    procedure Dict_Clear()
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        D.Add('a', 1);
        Clear(D);
        Observer.Observe('count after Clear()', Format(D.Count()));
        D.Add('a', 2);
        Observer.Observe('re-add after clear', Format(D.Get('a')));
        Observer.Expect('count after Clear()', '0');
        Observer.Expect('re-add after clear', '2');
        Observer.Verify();
    end;

    local procedure Join(L: List of [Integer]): Text
    var
        i: Integer;
        R: Text;
    begin
        for i := 1 to L.Count() do begin
            if i > 1 then
                R += ',';
            R += Format(L.Get(i));
        end;
        exit('[' + R + ']');
    end;

    local procedure Make(var L: List of [Integer])
    begin
        L.Add(10);
        L.Add(20);
        L.Add(30);
        L.Add(20);
        L.Add(40);
    end;

    [Test]
    procedure Int_ClearAndAssignNew()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
    begin
        Make(L);
        Clear(L);
        Observer.Observe('count after Clear()', Format(L.Count()));
        L.Add(1);
        Observer.Observe('add after clear', Join(L));
        Observer.Expect('count after Clear()', '0');
        Observer.Expect('add after clear', '[1]');
        Observer.Verify();
    end;





    [Test]
    procedure Flag_AfterClearAndSequence()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error('Customer %1', 'First');
        Observer.Observe('before_clear_true', GetLastErrorText(true));
        ClearLastError();
        Observer.Observe('after_clear_true', GetLastErrorText(true));
        Observer.Observe('after_clear_false', GetLastErrorText(false));
        asserterror Error('Customer %1', 'Second');
        Observer.Observe('second_true', GetLastErrorText(true));
        Observer.Observe('first_read_false', GetLastErrorText(false));
        Observer.Observe('second_true_again', GetLastErrorText(true));
        Observer.Observe('second_default', GetLastErrorText());
        Observer.Expect('before_clear_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('after_clear_true', '');
        Observer.Expect('after_clear_false', '');
        Observer.Expect('second_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('first_read_false', 'Customer Second');
        Observer.Expect('second_true_again', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('second_default', 'Customer Second');
        Observer.Verify();
    end;

    // ---- BSK (al-runner issue 6924): BindSubscription on two instances of one codeunit, after UnbindSubscription, after Clear, on a copy of the
    // variable, on two variables of a SingleInstance manual codeunit, and on a codeunit with EventSubscriberInstance = StaticAutomatic written out.
    // Objects in BindSubscriptionKinds.Objects.al. Every result is ok or the error text and code. ----

    [TryFunction]
    local procedure BskTryBind(var C: Codeunit "LT BSK Manual")
    begin
        BindSubscription(C);
    end;

    local procedure BskResult(Ok: Boolean): Text
    var
        R: Text;
    begin
        if Ok then
            R := 'ok'
        else
            R := GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(R);
    end;

    [Test]
    procedure BSK_Bind_AfterClear_And_OnCopy()
    var
        O: Codeunit "Probe Observer";
        Pub: Codeunit "LT BSK Pub";
        A: Codeunit "LT BSK Manual";
        B: Codeunit "LT BSK Manual";
    begin
        A.SetTag('1');
        O.Observe('bind', BskResult(BskTryBind(A)));
        Clear(A);
        A.SetTag('C');
        O.Observe('hits after clear', Pub.Ping());
        O.Observe('bind after clear', BskResult(BskTryBind(A)));
        O.Observe('hits after rebind', Pub.Ping());
        O.Observe('unbind after clear', Format(UnbindSubscription(A)));
        O.Observe('hits after unbind', Pub.Ping());
        A.SetTag('3');
        O.Observe('bind original', BskResult(BskTryBind(A)));
        B := A;
        O.Observe('bind copy', BskResult(BskTryBind(B)));
        O.Observe('hits copy', Pub.Ping());
        O.Observe('unbind copy', Format(UnbindSubscription(B)));
        O.Observe('hits after unbind copy', Pub.Ping());
        O.Observe('unbind original', Format(UnbindSubscription(A)));
        O.Observe('hits end', Pub.Ping());
        O.Expect('bind', 'ok');
        O.Expect('hits after clear', 'A');
        O.Expect('bind after clear', 'ok');
        O.Expect('hits after rebind', 'AMC');
        O.Expect('unbind after clear', 'Yes');
        O.Expect('hits after unbind', 'A');
        O.Expect('bind original', 'ok');
        O.Expect('bind copy', 'The binding of codeunit 95393 was unsuccessful. The codeunit has already been bound.|EventBinding');
        O.Expect('hits copy', 'AM3');
        O.Expect('unbind copy', 'Yes');
        O.Expect('hits after unbind copy', 'A');
        O.Expect('unbind original', 'Yes');
        O.Expect('hits end', 'A');
        O.Verify();
    end;

    local procedure Prep()
    var
        Rec: Record "LT DbT Sys";
        Cp: Record "LT DbT Sys Copy";
    begin
        Rec.DeleteAll(false);
        Cp.DeleteAll(false);
    end;

    local procedure Add(Id: Integer; Name: Text)
    var
        Rec: Record "LT DbT Sys";
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec.Name := CopyStr(Name, 1, 30);
        Rec.Insert(true);
    end;

    [Test]
    procedure Clear_SystemFields()
    var
        A: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        Clear(A);
        Observer.Observe('systemid null', Format(IsNullGuid(A.SystemId)));
        Observer.Observe('created at zero', Format(A.SystemCreatedAt = 0DT));
        Observer.Observe('created by null', Format(IsNullGuid(A.SystemCreatedBy)));
        Observer.Expect('systemid null', 'Yes');
        Observer.Expect('created at zero', 'Yes');
        Observer.Expect('created by null', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P146_Clear_Init_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R1: Record "LT P146 Base";
    begin
        R1.DeleteAll();
        R1.ExtSet('keep', 5);
        R1.Init();
        Observer.Observe('after init marker', R1.ExtMarker());
        Observer.Observe('after init counter', Format(R1.ExtCounter()));
        R1.Reset();
        Observer.Observe('after reset marker', R1.ExtMarker());
        R1.SetRange(Code, 'A');
        R1.SetRange(Code);
        Observer.Observe('after setrange marker', R1.ExtMarker());
        Clear(R1);
        Observer.Observe('after clear marker', R1.ExtMarker());
        Observer.Observe('after clear counter', Format(R1.ExtCounter()));
        Observer.Expect('after init marker', 'keep');
        Observer.Expect('after init counter', '5');
        Observer.Expect('after reset marker', '');
        Observer.Expect('after setrange marker', '');
        Observer.Expect('after clear marker', '');
        Observer.Expect('after clear counter', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Clear_AllGlobalKinds()
    var
        Row: Record "PW TG Row";
    begin
        Row.SetAll();
        Observer.Observe('before', Row.Describe());
        Clear(Row);
        Observer.Observe('after_clear', Row.Describe());
        Observer.Expect('before', 'globals[C=7 T=tag F=Yes D=1.5 L=2 Dict=1 Inner=inner Opt=C]');
        Observer.Expect('after_clear', 'globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ClearBigText()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
    begin
        Big.AddText('abc');
        Clear(Big);
        Observer.Observe('len-after-clear', Format(Big.Length()));
        Big.AddText('z');
        Observer.Observe('len-after-add', Format(Big.Length()));
        Observer.Expect('len-after-clear', '0');
        Observer.Expect('len-after-add', '1');
        Observer.Verify();
    end;

    local procedure Fresh(var Rec: Record "LT StT Rec")
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Insert();
    end;

    // a valid 1x1 png
    local procedure PngIn(var TempBlob: Codeunit "Temp Blob"; var Ins: InStream)
    var
        Base64: Codeunit "Base64 Convert";
        Out: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(Out);
        Base64.FromBase64('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==', Out);
        TempBlob.CreateInStream(Ins);
    end;

    [Test]
    procedure MediaClearFieldAndTwoFields()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Rec.Pic.ImportStream(Ins, 'one');
        Rec.Modify();
        Observer.Observe('pic', Format(Rec.Pic.HasValue()));
        Observer.Observe('pic2', Format(Rec.Pic2.HasValue()));
        Observer.Observe('ids-differ', Format(Rec.Pic.MediaId() <> Rec.Pic2.MediaId()));
        Clear(Rec.Pic);
        Observer.Observe('pic-after-clear', Format(Rec.Pic.HasValue()));
        Rec.Modify();
        Observer.Observe('pic-after-modify', Format(Rec.Pic.HasValue()));
        Observer.Expect('pic', 'Yes');
        Observer.Expect('pic2', 'No');
        Observer.Expect('ids-differ', 'Yes');
        Observer.Expect('pic-after-clear', 'No');
        Observer.Expect('pic-after-modify', 'No');
        Observer.Verify();
    end;
}
