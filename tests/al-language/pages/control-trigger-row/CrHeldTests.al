// What a page does with a row that a control trigger (drill-down, action) changed, when BC does not store it at once:
// close and reopen, page and extension triggers, Blob rows and table extension triggers.
// A test name starts with the set of cells it belongs to. Ops lists the steps: O and E open, DD drills down, X invokes
// the action, K<n> is GoToKey(n), FIL/FILX/FILS set a filter, SV types a value, the rest move or close.
// The mode in S(..) says what the trigger does: M modifies, S only assigns, MF modifies without triggers, others as
// written in the work codeunit. Each test compares the whole trace with what BC recorded. Where BC raised an error
// out of the steps, the test expects that error text.
codeunit 79028 "LT CRH Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CRH Log";
        Open_: Boolean;

    local procedure S(Mode: Text)
    begin
        L.Start(Mode);
        Open_ := false;
    end;

    local procedure V(Cell: Text; Expected: Text)
    begin
        if L.Trace() <> Expected then
            Error('%1: expected <%2> but the trace was <%3>', Cell, Expected, L.Trace());
    end;

    local procedure E(Cell: Text; Expected: Text)
    begin
        if GetLastErrorText() <> Expected then
            Error('%1: expected the error <%2> but got <%3>', Cell, Expected, GetLastErrorText());
    end;

    local procedure Db()
    var
        R: Record "LT CRH Row";
        B: Record "LT CRH Blob Row";
        I: Integer;
    begin
        R.DeleteAll();
        B.DeleteAll();
        for I := 1 to 3 do begin
            R.Init(); R."No." := I; R.Status := 'new' + Format(I); R.Insert();
            B.Init(); B."No." := I; B.Status := 'new' + Format(I); B.Insert();
        end;
    end;

    // wrapped CLOSE / SV: '~' means the step returned
    local procedure After_()
    begin
        if GetLastErrorText() = '~' then
            ClearLastError()
        else begin
            L.Add('RAISE ' + GetLastErrorText());
            ClearLastError();
        end;
    end;

    local procedure L01(Ops: Text)
    var P: TestPage "LT CRH L01"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'E': begin P.OpenEdit(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NOP': P.NOP.Invoke();
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2))); 'K3': L.Add(Format(P.GoToKey(3))); 'K9': L.Add(Format(P.GoToKey(9)));
                'FIL': P.Filter.SetFilter("No.", '1..2'); 'FILX': P.Filter.SetFilter("No.", '2..3'); 'FILS': P.Filter.SetFilter(Status, 'new*');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; After_(); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err();
            if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure L02(Ops: Text)
    var P: TestPage "LT CRH L02"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L03(Ops: Text)
    var P: TestPage "LT CRH L03"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L04(Ops: Text)
    var P: TestPage "LT CRH L04"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L05(Ops: Text)
    var P: TestPage "LT CRH L05"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L06(Ops: Text)
    var P: TestPage "LT CRH L06"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L10(Ops: Text)
    var P: TestPage "LT CRH L10"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L07(Ops: Text)
    var P: TestPage "LT CRH L07"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'K2': L.Add(Format(P.GoToKey(2))); 'NEXT': L.Add(Format(P.Next())); 'FIRST': L.Add(Format(P.First()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L08(Ops: Text)
    var P: TestPage "LT CRH L08"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'K2': L.Add(Format(P.GoToKey(2))); 'NEXT': L.Add(Format(P.Next())); 'FIRST': L.Add(Format(P.First()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L09(Ops: Text)
    var P: TestPage "LT CRH L09"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NOP': P.NOP.Invoke(); 'READ': ;
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2)));
                'FIL': P.Filter.SetFilter("No.", '1..2'); 'FILX': P.Filter.SetFilter("No.", '2..3'); 'FILS': P.Filter.SetFilter(Status, 'new*');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; After_(); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L11(Ops: Text)
    var P: TestPage "LT CRH L11"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next())); 'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin P.Close(); Open_ := false; end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure L12(Ops: Text)
    var P: TestPage "LT CRH L12"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C01(Ops: Text)
    var P: TestPage "LT CRH C01"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown();
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2))); 'K3': L.Add(Format(P.GoToKey(3))); 'K9': L.Add(Format(P.GoToKey(9)));
                'FILS': P.Filter.SetFilter(Status, 'new*');
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C02(Ops: Text)
    var P: TestPage "LT CRH C02"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C03(Ops: Text)
    var P: TestPage "LT CRH C03"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C04(Ops: Text)
    var P: TestPage "LT CRH C04"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C05(Ops: Text)
    var P: TestPage "LT CRH C05"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C06(Ops: Text)
    var P: TestPage "LT CRH C06"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C07(Ops: Text)
    var P: TestPage "LT CRH C07"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'K2': L.Add(Format(P.GoToKey(2))); 'NEXT': L.Add(Format(P.Next())); 'FIRST': L.Add(Format(P.First()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C08(Ops: Text)
    var P: TestPage "LT CRH C08"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'K2': L.Add(Format(P.GoToKey(2))); 'NEXT': L.Add(Format(P.Next())); 'FIRST': L.Add(Format(P.First()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure C09(Ops: Text)
    var P: TestPage "LT CRH C09"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K3': L.Add(Format(P.GoToKey(3)));
                'CLOSE': begin P.Close(); Open_ := false; end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B0(Ops: Text)
    var P: TestPage "LT CRH B0"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'E': begin P.OpenEdit(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NEXT': L.Add(Format(P.Next())); 'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2)));
                'FIL': P.Filter.SetFilter("No.", '1..2');
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B1(Ops: Text)
    var P: TestPage "LT CRH B1"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B2(Ops: Text)
    var P: TestPage "LT CRH B2"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'E': begin P.OpenEdit(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NEXT': L.Add(Format(P.Next())); 'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B3(Ops: Text)
    var P: TestPage "LT CRH B3"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B4(Ops: Text)
    var P: TestPage "LT CRH B4"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NEXT': L.Add(Format(P.Next())); 'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin P.Close(); Open_ := false; end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B5(Ops: Text)
    var P: TestPage "LT CRH B5"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B6(Ops: Text)
    var P: TestPage "LT CRH B6"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'X': P.X.Invoke(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure B7(Ops: Text)
    var P: TestPage "LT CRH B7"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next())); 'K1': L.Add(Format(P.GoToKey(1))); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin P.Close(); Open_ := false; end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure X1L(Ops: Text)
    var P: TestPage "LT CRH X1L"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure X2L(Ops: Text)
    var P: TestPage "LT CRH X2L"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure X3L(Ops: Text)
    var P: TestPage "LT CRH X3L"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure X1C(Ops: Text)
    var P: TestPage "LT CRH X1C"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure X2C(Ops: Text)
    var P: TestPage "LT CRH X2C"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure X3C(Ops: Text)
    var P: TestPage "LT CRH X3C"; O: Text;
    begin
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); Open_ := true; end;
                'DD': P.DD.Drilldown(); 'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; if GetLastErrorText() = '~' then Open_ := false; After_(); end;
            end;
            L.Err(); if Open_ then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    // H1: reopen
    [Test] procedure H1_B0_Held_Close() begin asserterror begin S('M'); B0('O,DD,CLOSE,O,CLOSE'); end; E('H1_B0_Held_Close', 'The TestPage is already open.'); end;
    [Test] procedure H1_B0_Held_Next() begin asserterror begin S('M'); B0('O,DD,CLOSE,O,NEXT,CLOSE'); end; E('H1_B0_Held_Next', 'The TestPage is already open.'); end;
    [Test] procedure H1_B0_Held_K1() begin asserterror begin S('M'); B0('O,DD,CLOSE,O,K1,CLOSE'); end; E('H1_B0_Held_K1', 'The TestPage is already open.'); end;
    [Test] procedure H1_B0_Held_K2() begin asserterror begin S('M'); B0('O,DD,CLOSE,O,K2,CLOSE'); end; E('H1_B0_Held_K2', 'The TestPage is already open.'); end;
    [Test] procedure H1_B0_Left_Close() begin S('M'); B0('O,DD,NEXT,CLOSE,O,CLOSE'); V('H1_B0_Left_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B0_Left_Next() begin S('M'); B0('O,DD,NEXT,CLOSE,O,NEXT,CLOSE'); V('H1_B0_Left_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B0_Left_K1() begin S('M'); B0('O,DD,NEXT,CLOSE,O,K1,CLOSE'); V('H1_B0_Left_K1', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|K1|Yes|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B0_Left_K2() begin S('M'); B0('O,DD,NEXT,CLOSE,O,K2,CLOSE'); V('H1_B0_Left_K2', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|K2|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B2_Refused_Close() begin S('M'); B2('O,DD,NEXT,CLOSE,O,CLOSE'); V('H1_B2_Refused_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B2_Refused_Next() begin S('M'); B2('O,DD,NEXT,CLOSE,O,NEXT,CLOSE'); V('H1_B2_Refused_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B2_Refused_K1() begin S('M'); B2('O,DD,NEXT,CLOSE,O,K1,CLOSE'); V('H1_B2_Refused_K1', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|K1|Yes|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B2_Refused_K2() begin S('M'); B2('O,DD,NEXT,CLOSE,O,K2,CLOSE'); V('H1_B2_Refused_K2', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:new1|K2|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_L01_Held_Close() begin S('M'); L01('O,DD,CLOSE,O,CLOSE'); V('H1_L01_Held_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_L01_Held_Next() begin S('M'); L01('O,DD,CLOSE,O,NEXT,CLOSE'); V('H1_L01_Held_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_L01_Held_K1() begin S('M'); L01('O,DD,CLOSE,O,K1,CLOSE'); V('H1_L01_Held_K1', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:new1|K1|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_L01_Left_Close() begin S('M'); L01('O,DD,NEXT,CLOSE,O,CLOSE'); V('H1_L01_Left_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |O|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_L01_Left_Next() begin S('M'); L01('O,DD,NEXT,CLOSE,O,NEXT,CLOSE'); V('H1_L01_Left_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |O|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_C01_Held_Close() begin S('M'); C01('O,DD,CLOSE,O,CLOSE'); V('H1_C01_Held_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_C01_Held_Next() begin S('M'); C01('O,DD,CLOSE,O,NEXT,CLOSE'); V('H1_C01_Held_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_C01_Held_K1() begin S('M'); C01('O,DD,CLOSE,O,K1,CLOSE'); V('H1_C01_Held_K1', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:new1|K1|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_C01_Left_Close() begin S('M'); C01('O,DD,NEXT,CLOSE,O,CLOSE'); V('H1_C01_Left_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |O|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_C01_Left_Next() begin S('M'); C01('O,DD,NEXT,CLOSE,O,NEXT,CLOSE'); V('H1_C01_Left_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |O|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure H1_B4_Held_Close() begin asserterror begin S('M'); Db(); B4('O,DD,CLOSE,O,CLOSE'); end; E('H1_B4_Held_Close', 'Page cannot be saved.'); end;
    [Test] procedure H1_B4_Held_Next() begin asserterror begin S('M'); Db(); B4('O,DD,CLOSE,O,NEXT,CLOSE'); end; E('H1_B4_Held_Next', 'Page cannot be saved.'); end;
    [Test] procedure H1_B4_Held_K1() begin asserterror begin S('M'); Db(); B4('O,DD,CLOSE,O,K1,CLOSE'); end; E('H1_B4_Held_K1', 'Page cannot be saved.'); end;
    [Test] procedure H1_B4_Left_Close() begin S('M'); Db(); B4('O,DD,NEXT,CLOSE,O,CLOSE'); V('H1_B4_Left_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B4_Left_Next() begin S('M'); Db(); B4('O,DD,NEXT,CLOSE,O,NEXT,CLOSE'); V('H1_B4_Left_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B4_Left_K1() begin S('M'); Db(); B4('O,DD,NEXT,CLOSE,O,K1,CLOSE'); V('H1_B4_Left_K1', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:changed|K1|Yes|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B7_Refused_Close() begin S('M'); Db(); B7('O,DD,NEXT,CLOSE,O,CLOSE'); V('H1_B7_Refused_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B7_Refused_Next() begin S('M'); Db(); B7('O,DD,NEXT,CLOSE,O,NEXT,CLOSE'); V('H1_B7_Refused_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_B7_Refused_K1() begin S('M'); Db(); B7('O,DD,NEXT,CLOSE,O,K1,CLOSE'); V('H1_B7_Refused_K1', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|O|1:changed|K1|Yes|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H1_L11_Held_Close() begin S('M'); Db(); L11('O,DD,CLOSE,O,CLOSE'); V('H1_L11_Held_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H1_L11_Held_Next() begin S('M'); Db(); L11('O,DD,CLOSE,O,NEXT,CLOSE'); V('H1_L11_Held_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |O|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H1_L11_Left_Close() begin S('M'); Db(); L11('O,DD,NEXT,CLOSE,O,CLOSE'); V('H1_L11_Left_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |O|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H1_L11_Left_Next() begin S('M'); Db(); L11('O,DD,NEXT,CLOSE,O,NEXT,CLOSE'); V('H1_L11_Left_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |O|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;

    // H2: page extension triggers
    [Test] procedure H2_L02_AGCR_Close() begin S('M'); L02('O,DD,CLOSE'); V('H2_L02_AGCR_Close', 'O|PC1=new1|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L02_AGCR_Next() begin S('M'); L02('O,DD,NEXT,CLOSE'); V('H2_L02_AGCR_Next', 'O|PC1=new1|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|PC2=new2|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L03_QueryClose_Close() begin S('M'); L03('O,DD,CLOSE'); V('H2_L03_QueryClose_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|PQ1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L03_QueryClose_Next() begin S('M'); L03('O,DD,NEXT,CLOSE'); V('H2_L03_QueryClose_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|PQ2=new2|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L05_ModifyRec_Close() begin S('M'); L05('O,DD,CLOSE'); V('H2_L05_ModifyRec_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|PM1=changed|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L05_ModifyRec_Next() begin S('M'); L05('O,DD,NEXT,CLOSE'); V('H2_L05_ModifyRec_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|PM1=changed|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L06_ModifyRecFalse_Close() begin S('M'); L06('O,DD,CLOSE'); V('H2_L06_ModifyRecFalse_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|PM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L06_ModifyRecFalse_Next() begin S('M'); L06('O,DD,NEXT,CLOSE'); V('H2_L06_ModifyRecFalse_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|PM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_L10_DeniedModifyRec_Close() begin S('M'); L10('O,DD,CLOSE'); V('H2_L10_DeniedModifyRec_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H2_L10_DeniedModifyRec_Next() begin S('M'); L10('O,DD,NEXT,CLOSE'); V('H2_L10_DeniedModifyRec_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H2_C02_AGCR_Close() begin S('M'); C02('O,DD,CLOSE'); V('H2_C02_AGCR_Close', 'O|PC1=new1|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_C02_AGCR_Next() begin S('M'); C02('O,DD,NEXT,CLOSE'); V('H2_C02_AGCR_Next', 'O|PC1=new1|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|PC2=new2|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_C03_QueryClose_Close() begin S('M'); C03('O,DD,CLOSE'); V('H2_C03_QueryClose_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|PQ1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_C03_QueryClose_Next() begin S('M'); C03('O,DD,NEXT,CLOSE'); V('H2_C03_QueryClose_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|PQ2=new2|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_C05_ModifyRec_Close() begin S('M'); C05('O,DD,CLOSE'); V('H2_C05_ModifyRec_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|PM1=changed|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_C05_ModifyRec_Next() begin S('M'); C05('O,DD,NEXT,CLOSE'); V('H2_C05_ModifyRec_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|PM1=changed|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_C06_ModifyRecFalse_Close() begin S('M'); C06('O,DD,CLOSE'); V('H2_C06_ModifyRecFalse_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|PM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H2_C06_ModifyRecFalse_Next() begin S('M'); C06('O,DD,NEXT,CLOSE'); V('H2_C06_ModifyRecFalse_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|PM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;

    // H3: table extension triggers
    [Test] procedure H3_X1L_OnModify_Close() begin S('M'); X1L('O,DD,CLOSE'); V('H3_X1L_OnModify_Close', 'O|1:new1|DD|t|XM1=changed|1:changed|CLOSE|XM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X1L_OnModify_Next() begin S('M'); X1L('O,DD,NEXT,CLOSE'); V('H3_X1L_OnModify_Next', 'O|1:new1|DD|t|XM1=changed|1:changed|NEXT|XM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X2L_OnBeforeModify_Close() begin S('M'); X2L('O,DD,CLOSE'); V('H3_X2L_OnBeforeModify_Close', 'O|1:new1|DD|t|XB1=changed|1:changed|CLOSE|XB1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X2L_OnBeforeModify_Next() begin S('M'); X2L('O,DD,NEXT,CLOSE'); V('H3_X2L_OnBeforeModify_Next', 'O|1:new1|DD|t|XB1=changed|1:changed|NEXT|XB1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X3L_OnAfterModify_Close() begin S('M'); X3L('O,DD,CLOSE'); V('H3_X3L_OnAfterModify_Close', 'O|1:new1|DD|t|XA1=changed|1:changed|CLOSE|XA1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X3L_OnAfterModify_Next() begin S('M'); X3L('O,DD,NEXT,CLOSE'); V('H3_X3L_OnAfterModify_Next', 'O|1:new1|DD|t|XA1=changed|1:changed|NEXT|XA1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X1C_OnModify_Close() begin S('M'); X1C('O,DD,CLOSE'); V('H3_X1C_OnModify_Close', 'O|1:new1|DD|t|XM1=changed|1:changed|CLOSE|XM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X1C_OnModify_Next() begin S('M'); X1C('O,DD,NEXT,CLOSE'); V('H3_X1C_OnModify_Next', 'O|1:new1|DD|t|XM1=changed|1:changed|NEXT|XM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X2C_OnBeforeModify_Close() begin S('M'); X2C('O,DD,CLOSE'); V('H3_X2C_OnBeforeModify_Close', 'O|1:new1|DD|t|XB1=changed|1:changed|CLOSE|XB1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X2C_OnBeforeModify_Next() begin S('M'); X2C('O,DD,NEXT,CLOSE'); V('H3_X2C_OnBeforeModify_Next', 'O|1:new1|DD|t|XB1=changed|1:changed|NEXT|XB1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X3C_OnAfterModify_Close() begin S('M'); X3C('O,DD,CLOSE'); V('H3_X3C_OnAfterModify_Close', 'O|1:new1|DD|t|XA1=changed|1:changed|CLOSE|XA1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X3C_OnAfterModify_Next() begin S('M'); X3C('O,DD,NEXT,CLOSE'); V('H3_X3C_OnAfterModify_Next', 'O|1:new1|DD|t|XA1=changed|1:changed|NEXT|XA1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X1L_Assign_Close() begin S('S'); X1L('O,DD,CLOSE'); V('H3_X1L_Assign_Close', 'O|1:new1|DD|t|1:changed|CLOSE|XM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X1L_Assign_Next() begin S('S'); X1L('O,DD,NEXT,CLOSE'); V('H3_X1L_Assign_Next', 'O|1:new1|DD|t|1:changed|NEXT|XM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X1L_ModifyFalse_Close() begin S('MF'); X1L('O,DD,CLOSE'); V('H3_X1L_ModifyFalse_Close', 'O|1:new1|DD|t|1:changed|CLOSE|XM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H3_X1L_ModifyFalse_Next() begin S('MF'); X1L('O,DD,NEXT,CLOSE'); V('H3_X1L_ModifyFalse_Next', 'O|1:new1|DD|t|1:changed|NEXT|XM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;

    // H4: Card moves
    [Test] procedure H4_C01_M_Mid_Next() begin S('M'); C01('O,K2,DD,NEXT,CLOSE'); V('H4_C01_M_Mid_Next', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_M_Mid_Prev() begin S('M'); C01('O,K2,DD,PREV,CLOSE'); V('H4_C01_M_Mid_Prev', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|PREV|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_M_Mid_First() begin S('M'); C01('O,K2,DD,FIRST,CLOSE'); V('H4_C01_M_Mid_First', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_M_Mid_Last() begin S('M'); C01('O,K2,DD,LAST,CLOSE'); V('H4_C01_M_Mid_Last', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|LAST|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_M_Mid_KeyOther() begin S('M'); C01('O,K2,DD,K3,CLOSE'); V('H4_C01_M_Mid_KeyOther', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|K3|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_M_Mid_KeySame() begin S('M'); C01('O,K2,DD,K2,CLOSE'); V('H4_C01_M_Mid_KeySame', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|K2|TM2=changed|Yes|2:changed|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_M_Edge_Next() begin S('M'); C01('O,K3,DD,NEXT,CLOSE'); V('H4_C01_M_Edge_Next', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure H4_C01_M_Edge_Prev() begin S('M'); C01('O,K1,DD,PREV,CLOSE'); V('H4_C01_M_Edge_Prev', 'O|1:new1|K1|Yes|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H4_C01_M_Edge_First() begin S('M'); C01('O,K1,DD,FIRST,CLOSE'); V('H4_C01_M_Edge_First', 'O|1:new1|K1|Yes|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H4_C01_M_Edge_Last() begin S('M'); C01('O,K3,DD,LAST,CLOSE'); V('H4_C01_M_Edge_Last', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|Yes|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure H4_C01_M_Edge_KeyMissing() begin S('M'); C01('O,K1,DD,K9,CLOSE'); V('H4_C01_M_Edge_KeyMissing', 'O|1:new1|K1|Yes|1:new1|DD|t|TM1=changed|1:changed|K9|TM1=changed|No|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H4_C01_S_Mid_Next() begin S('S'); C01('O,K2,DD,NEXT,CLOSE'); V('H4_C01_S_Mid_Next', 'O|1:new1|K2|Yes|2:new2|DD|t|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_S_Mid_Prev() begin S('S'); C01('O,K2,DD,PREV,CLOSE'); V('H4_C01_S_Mid_Prev', 'O|1:new1|K2|Yes|2:new2|DD|t|2:changed|PREV|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_S_Mid_First() begin S('S'); C01('O,K2,DD,FIRST,CLOSE'); V('H4_C01_S_Mid_First', 'O|1:new1|K2|Yes|2:new2|DD|t|2:changed|FIRST|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_S_Mid_Last() begin S('S'); C01('O,K2,DD,LAST,CLOSE'); V('H4_C01_S_Mid_Last', 'O|1:new1|K2|Yes|2:new2|DD|t|2:changed|LAST|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_S_Mid_KeyOther() begin S('S'); C01('O,K2,DD,K3,CLOSE'); V('H4_C01_S_Mid_KeyOther', 'O|1:new1|K2|Yes|2:new2|DD|t|2:changed|K3|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_S_Mid_KeySame() begin S('S'); C01('O,K2,DD,K2,CLOSE'); V('H4_C01_S_Mid_KeySame', 'O|1:new1|K2|Yes|2:new2|DD|t|2:changed|K2|TM2=changed|Yes|2:changed|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H4_C01_S_Edge_Next() begin S('S'); C01('O,K3,DD,NEXT,CLOSE'); V('H4_C01_S_Edge_Next', 'O|1:new1|K3|Yes|3:new3|DD|t|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure H4_C01_S_Edge_Prev() begin S('S'); C01('O,K1,DD,PREV,CLOSE'); V('H4_C01_S_Edge_Prev', 'O|1:new1|K1|Yes|1:new1|DD|t|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H4_C01_S_Edge_First() begin S('S'); C01('O,K1,DD,FIRST,CLOSE'); V('H4_C01_S_Edge_First', 'O|1:new1|K1|Yes|1:new1|DD|t|1:changed|FIRST|TM1=changed|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H4_C01_S_Edge_Last() begin S('S'); C01('O,K3,DD,LAST,CLOSE'); V('H4_C01_S_Edge_Last', 'O|1:new1|K3|Yes|3:new3|DD|t|3:changed|LAST|TM3=changed|Yes|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure H4_C01_S_Edge_KeyMissing() begin S('S'); C01('O,K1,DD,K9,CLOSE'); V('H4_C01_S_Edge_KeyMissing', 'O|1:new1|K1|Yes|1:new1|DD|t|1:changed|K9|TM1=changed|No|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H4_C09_M_Edge_Prev() begin S('M'); Db(); C09('O,DD,PREV,CLOSE'); V('H4_C09_M_Edge_Prev', 'O|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H4_C09_M_Edge_Next() begin S('M'); Db(); C09('O,K3,DD,NEXT,CLOSE'); V('H4_C09_M_Edge_Next', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure H4_C09_M_Mid_Next() begin S('M'); Db(); C09('O,DD,NEXT,CLOSE'); V('H4_C09_M_Mid_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;

    // H5: view, filter, sort
    [Test] procedure H5_L07_View_Next() begin S('M'); L07('O,K2,DD,NEXT,CLOSE'); V('H5_L07_View_Next', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L07_View_First() begin S('M'); L07('O,K2,DD,FIRST,CLOSE'); V('H5_L07_View_First', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L07_View_Close() begin S('M'); L07('O,K2,DD,CLOSE'); V('H5_L07_View_Close', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|CLOSE|TM2=changed|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L07_ViewRow1_Next() begin S('M'); L07('O,DD,NEXT,CLOSE'); V('H5_L07_ViewRow1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H5_L07_ViewRow1_Close() begin S('M'); L07('O,DD,CLOSE'); V('H5_L07_ViewRow1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure H5_C07_View_Next() begin S('M'); C07('O,K2,DD,NEXT,CLOSE'); V('H5_C07_View_Next', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C07_View_First() begin S('M'); C07('O,K2,DD,FIRST,CLOSE'); V('H5_C07_View_First', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C07_View_Close() begin S('M'); C07('O,K2,DD,CLOSE'); V('H5_C07_View_Close', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|CLOSE|TM2=changed|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L01_Filter_Next() begin S('M'); L01('O,FILS,K2,DD,NEXT,CLOSE'); V('H5_L01_Filter_Next', 'O|1:new1|FILS|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L01_Filter_First() begin S('M'); L01('O,FILS,K2,DD,FIRST,CLOSE'); V('H5_L01_Filter_First', 'O|1:new1|FILS|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L01_Filter_Close() begin S('M'); L01('O,FILS,K2,DD,CLOSE'); V('H5_L01_Filter_Close', 'O|1:new1|FILS|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|CLOSE|TM2=changed|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C01_Filter_Next() begin S('M'); C01('O,FILS,K2,DD,NEXT,CLOSE'); V('H5_C01_Filter_Next', 'O|1:new1|FILS|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C01_Filter_First() begin S('M'); C01('O,FILS,K2,DD,FIRST,CLOSE'); V('H5_C01_Filter_First', 'O|1:new1|FILS|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C01_Filter_Close() begin S('M'); C01('O,FILS,K2,DD,CLOSE'); V('H5_C01_Filter_Close', 'O|1:new1|FILS|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|CLOSE|TM2=changed|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L09_DeniedFilter_Next() begin S('M'); L09('O,FILS,K2,DD,NEXT,CLOSE'); V('H5_L09_DeniedFilter_Next', 'O|1:new1|FILS|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure H5_L08_Sort_Next() begin S('M'); L08('O,K2,DD,NEXT,CLOSE'); V('H5_L08_Sort_Next', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L08_Sort_First() begin S('M'); L08('O,K2,DD,FIRST,CLOSE'); V('H5_L08_Sort_First', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_L08_Sort_Close() begin S('M'); L08('O,K2,DD,CLOSE'); V('H5_L08_Sort_Close', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|CLOSE|TM2=changed|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C08_Sort_Next() begin S('M'); C08('O,K2,DD,NEXT,CLOSE'); V('H5_C08_Sort_Next', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|1:new1|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C08_Sort_First() begin S('M'); C08('O,K2,DD,FIRST,CLOSE'); V('H5_C08_Sort_First', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|TM2=changed|Yes|2:changed|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure H5_C08_Sort_Close() begin S('M'); C08('O,K2,DD,CLOSE'); V('H5_C08_Sort_Close', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|CLOSE|TM2=changed|rows 1=new1 2=changed 3=new3 |'); end;

    // H6: after a refused move, editable list, ModifyAllowed=false
    [Test] procedure H6_L09_Refused_Close() begin S('M'); L09('O,DD,NEXT,CLOSE'); V('H6_L09_Refused_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_SetValue() begin S('M'); L09('O,DD,NEXT,SV,CLOSE'); V('H6_L09_Refused_SetValue', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_Action() begin S('M'); L09('O,DD,NEXT,X,CLOSE'); V('H6_L09_Refused_Action', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|X|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_NopAction() begin S('M'); L09('O,DD,NEXT,NOP,CLOSE'); V('H6_L09_Refused_NopAction', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NOP|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_DrillAgain() begin S('M'); L09('O,DD,NEXT,DD,CLOSE'); V('H6_L09_Refused_DrillAgain', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|DD|t|TM1=changed|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_KeyOther() begin S('M'); L09('O,DD,NEXT,K2,CLOSE'); V('H6_L09_Refused_KeyOther', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K2|No|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_KeySame() begin S('M'); L09('O,DD,NEXT,K1,CLOSE'); V('H6_L09_Refused_KeySame', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_FilterKeeps() begin S('M'); L09('O,DD,NEXT,FIL,CLOSE'); V('H6_L09_Refused_FilterKeeps', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FIL|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_FilterDrops() begin S('M'); L09('O,DD,NEXT,FILX,CLOSE'); V('H6_L09_Refused_FilterDrops', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FILX|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_NextAgain() begin S('M'); L09('O,DD,NEXT,NEXT,CLOSE'); V('H6_L09_Refused_NextAgain', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEXT|No|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_Last() begin S('M'); L09('O,DD,NEXT,LAST,CLOSE'); V('H6_L09_Refused_Last', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|LAST|Yes|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_First() begin S('M'); L09('O,DD,NEXT,FIRST,CLOSE'); V('H6_L09_Refused_First', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FIRST|Yes|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Refused_Read() begin S('M'); L09('O,DD,NEXT,READ,CLOSE'); V('H6_L09_Refused_Read', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|READ|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Held_SetValue() begin S('M'); L09('O,DD,SV,CLOSE'); V('H6_L09_Held_SetValue', 'O|1:new1|DD|t|TM1=changed|1:changed|SV|1:typed|CLOSE|RAISE Page cannot be saved.|1:typed|'); end;
    [Test] procedure H6_L09_Held_Action() begin S('M'); L09('O,DD,X,CLOSE'); V('H6_L09_Held_Action', 'O|1:new1|DD|t|TM1=changed|1:changed|X|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Held_NopAction() begin S('M'); L09('O,DD,NOP,CLOSE'); V('H6_L09_Held_NopAction', 'O|1:new1|DD|t|TM1=changed|1:changed|NOP|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Held_KeyOther() begin S('M'); L09('O,DD,K2,CLOSE'); V('H6_L09_Held_KeyOther', 'O|1:new1|DD|t|TM1=changed|1:changed|K2|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H6_L09_Held_FilterKeeps() begin S('M'); L09('O,DD,FIL,CLOSE'); V('H6_L09_Held_FilterKeeps', 'O|1:new1|DD|t|TM1=changed|1:changed|FIL|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H6_B0_Left_KeyBack() begin S('M'); B0('O,DD,NEXT,K1,CLOSE'); V('H6_B0_Left_KeyBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure H6_B0_Left_Filter() begin S('M'); B0('O,DD,NEXT,FIL,CLOSE'); V('H6_B0_Left_Filter', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FIL|1:changed|CLOSE|'); end;
    [Test] procedure H6_B0_Left_Action() begin S('M'); B0('O,DD,NEXT,X,CLOSE'); V('H6_B0_Left_Action', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|X|1:changed|CLOSE|'); end;

    // H7: unwritten Blob
    [Test] procedure H7_B0_XM_Close() begin S('M'); B0('O,X,CLOSE'); V('H7_B0_XM_Close', 'O|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0_XM_Next() begin S('M'); B0('O,X,NEXT,CLOSE'); V('H7_B0_XM_Next', 'O|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0_DM_Close() begin S('M'); B0('O,DD,CLOSE'); V('H7_B0_DM_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B0_DM_Next() begin S('M'); B0('O,DD,NEXT,CLOSE'); V('H7_B0_DM_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B0_DN_Close() begin S('N'); B0('O,DD,CLOSE'); V('H7_B0_DN_Close', 'O|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0_DN_Next() begin S('N'); B0('O,DD,NEXT,CLOSE'); V('H7_B0_DN_Next', 'O|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B1_XM_Close() begin S('M'); B1('O,X,CLOSE'); V('H7_B1_XM_Close', 'O|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B1_XM_Next() begin S('M'); B1('O,X,NEXT,CLOSE'); V('H7_B1_XM_Next', 'O|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B1_DM_Close() begin S('M'); B1('O,DD,CLOSE'); V('H7_B1_DM_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B1_DM_Next() begin S('M'); B1('O,DD,NEXT,CLOSE'); V('H7_B1_DM_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B1_DN_Close() begin S('N'); B1('O,DD,CLOSE'); V('H7_B1_DN_Close', 'O|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B1_DN_Next() begin S('N'); B1('O,DD,NEXT,CLOSE'); V('H7_B1_DN_Next', 'O|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2_XM_Close() begin S('M'); B2('O,X,CLOSE'); V('H7_B2_XM_Close', 'O|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2_XM_Next() begin S('M'); B2('O,X,NEXT,CLOSE'); V('H7_B2_XM_Next', 'O|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2_DM_Close() begin S('M'); B2('O,DD,CLOSE'); V('H7_B2_DM_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B2_DM_Next() begin S('M'); B2('O,DD,NEXT,CLOSE'); V('H7_B2_DM_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B2_DN_Close() begin S('N'); B2('O,DD,CLOSE'); V('H7_B2_DN_Close', 'O|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2_DN_Next() begin S('N'); B2('O,DD,NEXT,CLOSE'); V('H7_B2_DN_Next', 'O|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B3_XM_Close() begin S('M'); B3('O,X,CLOSE'); V('H7_B3_XM_Close', 'O|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B3_XM_Next() begin S('M'); B3('O,X,NEXT,CLOSE'); V('H7_B3_XM_Next', 'O|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B3_DM_Close() begin S('M'); B3('O,DD,CLOSE'); V('H7_B3_DM_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B3_DM_Next() begin S('M'); B3('O,DD,NEXT,CLOSE'); V('H7_B3_DM_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B3_DN_Close() begin S('N'); B3('O,DD,CLOSE'); V('H7_B3_DN_Close', 'O|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B3_DN_Next() begin S('N'); B3('O,DD,NEXT,CLOSE'); V('H7_B3_DN_Next', 'O|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B4_XM_Close() begin S('M'); Db(); B4('O,X,CLOSE'); V('H7_B4_XM_Close', 'O|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B4_XM_Next() begin S('M'); Db(); B4('O,X,NEXT,CLOSE'); V('H7_B4_XM_Next', 'O|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B4_DM_Close() begin asserterror begin S('M'); Db(); B4('O,DD,CLOSE'); end; E('H7_B4_DM_Close', 'Page cannot be saved.'); end;
    [Test] procedure H7_B4_DM_Next() begin S('M'); Db(); B4('O,DD,NEXT,CLOSE'); V('H7_B4_DM_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B4_DN_Close() begin S('N'); Db(); B4('O,DD,CLOSE'); V('H7_B4_DN_Close', 'O|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B4_DN_Next() begin S('N'); Db(); B4('O,DD,NEXT,CLOSE'); V('H7_B4_DN_Next', 'O|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B5_XM_Close() begin S('M'); B5('O,X,CLOSE'); V('H7_B5_XM_Close', 'O|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B5_XM_Next() begin S('M'); B5('O,X,NEXT,CLOSE'); V('H7_B5_XM_Next', 'O|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B5_DM_Close() begin S('M'); B5('O,DD,CLOSE'); V('H7_B5_DM_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B5_DM_Next() begin S('M'); B5('O,DD,NEXT,CLOSE'); V('H7_B5_DM_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B5_DN_Close() begin S('N'); B5('O,DD,CLOSE'); V('H7_B5_DN_Close', 'O|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B5_DN_Next() begin S('N'); B5('O,DD,NEXT,CLOSE'); V('H7_B5_DN_Next', 'O|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B6_XM_Close() begin S('M'); B6('O,X,CLOSE'); V('H7_B6_XM_Close', 'O|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B6_XM_Next() begin S('M'); B6('O,X,NEXT,CLOSE'); V('H7_B6_XM_Next', 'O|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B6_DM_Close() begin S('M'); B6('O,DD,CLOSE'); V('H7_B6_DM_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B6_DM_Next() begin S('M'); B6('O,DD,NEXT,CLOSE'); V('H7_B6_DM_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B6_DN_Close() begin S('N'); B6('O,DD,CLOSE'); V('H7_B6_DN_Close', 'O|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B6_DN_Next() begin S('N'); B6('O,DD,NEXT,CLOSE'); V('H7_B6_DN_Next', 'O|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0E_XM_Close() begin S('M'); B0('E,X,CLOSE'); V('H7_B0E_XM_Close', 'E|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0E_XM_Next() begin S('M'); B0('E,X,NEXT,CLOSE'); V('H7_B0E_XM_Next', 'E|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0E_DM_Close() begin S('M'); B0('E,DD,CLOSE'); V('H7_B0E_DM_Close', 'E|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B0E_DM_Next() begin S('M'); B0('E,DD,NEXT,CLOSE'); V('H7_B0E_DM_Next', 'E|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B0E_DN_Close() begin S('N'); B0('E,DD,CLOSE'); V('H7_B0E_DN_Close', 'E|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0E_DN_Next() begin S('N'); B0('E,DD,NEXT,CLOSE'); V('H7_B0E_DN_Next', 'E|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2E_XM_Close() begin S('M'); B2('E,X,CLOSE'); V('H7_B2E_XM_Close', 'E|1:new1|X|t|TM1=changed|1:changed|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2E_XM_Next() begin S('M'); B2('E,X,NEXT,CLOSE'); V('H7_B2E_XM_Next', 'E|1:new1|X|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2E_DM_Close() begin S('M'); B2('E,DD,CLOSE'); V('H7_B2E_DM_Close', 'E|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B2E_DM_Next() begin S('M'); B2('E,DD,NEXT,CLOSE'); V('H7_B2E_DM_Next', 'E|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure H7_B2E_DN_Close() begin S('N'); B2('E,DD,CLOSE'); V('H7_B2E_DN_Close', 'E|1:new1|DD|t|1:new1|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B2E_DN_Next() begin S('N'); B2('E,DD,NEXT,CLOSE'); V('H7_B2E_DN_Next', 'E|1:new1|DD|t|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1/0 2=new2/0 3=new3/0 |'); end;
    [Test] procedure H7_B0_CalcFields_Close() begin S('BC'); B0('O,DD,CLOSE'); V('H7_B0_CalcFields_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure H7_B0_CalcFields_Next() begin S('BC'); B0('O,DD,NEXT,CLOSE'); V('H7_B0_CalcFields_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;

    // I: issue 12779
    [Test] procedure I_L01_SR_First() begin S('SR'); L01('O,DD,FIRST,CLOSE'); V('I_L01_SR_First', 'O|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_SR_Next() begin S('SR'); L01('O,DD,NEXT,CLOSE'); V('I_L01_SR_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_SR_Close() begin S('SR'); L01('O,DD,CLOSE'); V('I_L01_SR_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_MR_First() begin S('MR'); L01('O,DD,FIRST,CLOSE'); V('I_L01_MR_First', 'O|1:new1|DD|t|TM1=changed|TM1=changed|1:changed|FIRST|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_MR_Next() begin S('MR'); L01('O,DD,NEXT,CLOSE'); V('I_L01_MR_Next', 'O|1:new1|DD|t|TM1=changed|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_MR_Close() begin S('MR'); L01('O,DD,CLOSE'); V('I_L01_MR_Close', 'O|1:new1|DD|t|TM1=changed|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_OtherAssign_Next() begin S('OA'); L01('O,DD,NEXT,CLOSE'); V('I_L01_OtherAssign_Next', 'O|1:new1|DD|t|TM1=other|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_OtherAssign_Close() begin S('OA'); L01('O,DD,CLOSE'); V('I_L01_OtherAssign_Close', 'O|1:new1|DD|t|TM1=other|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_OtherGet_First() begin S('OG'); L01('O,DD,FIRST,CLOSE'); V('I_L01_OtherGet_First', 'O|1:new1|DD|t|TM1=other|1:other|FIRST|Yes|1:other|CLOSE|TM1=other|rows 1=other 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_OtherGet_Next() begin S('OG'); L01('O,DD,NEXT,CLOSE'); V('I_L01_OtherGet_Next', 'O|1:new1|DD|t|TM1=other|1:other|NEXT|TM1=other|Yes|2:new2|CLOSE|rows 1=other 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_OtherGet_Close() begin S('OG'); L01('O,DD,CLOSE'); V('I_L01_OtherGet_Close', 'O|1:new1|DD|t|TM1=other|1:other|CLOSE|TM1=other|rows 1=other 2=new2 3=new3 |'); end;
    [Test] procedure I_L11_RecordRef_Next() begin S('RR'); Db(); L11('O,DD,NEXT,CLOSE'); V('I_L11_RecordRef_Next', 'O|1:new1|DD|t|TM1=other|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=other 2=new2 3=new3 |'); end;
    [Test] procedure I_L11_RecordRef_Close() begin S('RR'); Db(); L11('O,DD,CLOSE'); V('I_L11_RecordRef_Close', 'O|1:new1|DD|t|TM1=other|1:new1|CLOSE|rows 1=other 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_AssignDelete_First() begin S('AD'); L01('O,DD,FIRST,CLOSE'); V('I_L01_AssignDelete_First', 'O|1:new1|DD|t|1:changed|FIRST|Yes|1:changed|CLOSE|rows 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_AssignDelete_Close() begin S('AD'); L01('O,DD,CLOSE'); V('I_L01_AssignDelete_Close', 'O|1:new1|DD|t|1:changed|CLOSE|rows 2=new2 3=new3 |'); end;
    [Test] procedure I_L01_ModifyLastRow_Next() begin S('M'); L01('O,K3,DD,NEXT,CLOSE'); V('I_L01_ModifyLastRow_Next', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure I_L12_NoOnModify_NextPrev() begin S('M'); L12('O,DD,NEXT,PREV,CLOSE'); V('I_L12_NoOnModify_NextPrev', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|PREV|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;

    // U: plain Close (no asserterror) on held rows
    [Test] procedure U_B0_First_Close() var P: TestPage "LT CRH B0"; begin asserterror begin S('M'); P.OpenView(); P.First(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B0_First_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B0_Read_Close() var P: TestPage "LT CRH B0"; begin asserterror begin S('M'); P.OpenView(); L.Add(P.Status.Value()); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B0_Read_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B0_First_Next() var P: TestPage "LT CRH B0"; begin S('M'); P.OpenView(); P.First(); P.DD.Drilldown(); L.Err(); L.Add(Format(P.Next())); L.Err(); L.Add(P.No.Value()); P.Close(); L.Err(); L.Add('closed'); V('U_B0_First_Next', 't|TM1=changed|No|E SaveAbort: Page cannot be saved.|1|closed|'); end;
    [Test] procedure U_B0_K2_Close() var P: TestPage "LT CRH B0"; begin asserterror begin S('M'); P.OpenView(); P.GoToKey(2); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B0_K2_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B8_NoFind_Close() var P: TestPage "LT CRH B8"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); L.Err(); L.Add(P.No.Value()); P.Close(); L.Err(); L.Add('closed'); end; E('U_B8_NoFind_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B8_NoFindFirst_Close() var P: TestPage "LT CRH B8"; begin asserterror begin S('M'); P.OpenView(); P.First(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B8_NoFindFirst_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B1_First_Close() var P: TestPage "LT CRH B1"; begin asserterror begin S('M'); P.OpenView(); P.First(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B1_First_Close', 'Page cannot be saved.'); end;

    [Test] procedure U_B0_Held_Close() var P: TestPage "LT CRH B0"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B0_Held_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B0_Held_Reopen() var P: TestPage "LT CRH B0"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); P.Close(); L.Err(); P.OpenView(); L.Add(P.No.Value() + ':' + P.Status.Value()); P.Close(); L.Err(); L.Add('closed'); end; E('U_B0_Held_Reopen', 'Page cannot be saved.'); end;
    [Test] procedure U_B0_Held_ReopenNext() var P: TestPage "LT CRH B0"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); P.Close(); L.Err(); P.OpenView(); L.Add(Format(P.Next())); L.Add(P.No.Value() + ':' + P.Status.Value()); P.Close(); L.Err(); L.Add('closed'); end; E('U_B0_Held_ReopenNext', 'Page cannot be saved.'); end;
    [Test] procedure U_B1_Held_Close() var P: TestPage "LT CRH B1"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B1_Held_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B2_Held_Close() var P: TestPage "LT CRH B2"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_B2_Held_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_B0_Nothing_Close() var P: TestPage "LT CRH B0"; begin S('N'); P.OpenView(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); V('U_B0_Nothing_Close', 't|rows 1=new1/0 2=new2/0 3=new3/0 |closed|'); end;
    [Test] procedure U_L09_Held_Close() var P: TestPage "LT CRH L09"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); L.Err(); P.Close(); L.Err(); L.Add('closed'); end; E('U_L09_Held_Close', 'Page cannot be saved.'); end;
    [Test] procedure U_L09_Held_SetValue() var P: TestPage "LT CRH L09"; begin asserterror begin S('M'); P.OpenView(); P.DD.Drilldown(); P.Status.SetValue('typed'); L.Err(); L.Add(P.Status.Value()); P.Close(); L.Err(); L.Add('closed'); end; E('U_L09_Held_SetValue', 'Page cannot be saved.'); end;
}
