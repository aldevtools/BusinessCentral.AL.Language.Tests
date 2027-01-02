// The steps of FrozenStepOrderTests.al. Frozen<shape>: a drill-down stores the second row, the next move is refused, then a
// control trigger changes the record again and calls a page method. NoInsert<shape>: one drill-down changes the second row.
// Then the steps run in the given order. The result is the whole trace.
codeunit 94154 "LT FZU Run"
{
    var
        L: Codeunit "LT FZU Log";

    procedure FrozenA(Md: Text; ActCode: Text; Steps: Text; Via: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU CardGet";
    begin
        L.Start(Md, ActCode, '', false);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        foreach O in (Via + ',' + Steps).Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD2.Drilldown();
                    'A': P.AE.AssistEdit();
                    'K': P.LK.Lookup();
                    'Z': P.Filter.Ascending(false);
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O in ['N', 'Z'] then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;

    procedure FrozenG(Order: Text; Md: Text; ActCode: Text; Steps: Text; Via: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU ListGet";
    begin
        L.Start(Md, ActCode, Order, false);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        foreach O in (Via + ',' + Steps).Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD2.Drilldown();
                    'A': P.AE.AssistEdit();
                    'K': P.LK.Lookup();
                    'Z': P.Filter.Ascending(false);
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O in ['N', 'Z'] then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;

    procedure FrozenB(Md: Text; ActCode: Text; Steps: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU CardDb";
    begin
        L.Start(Md, ActCode, '', true);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD2.Drilldown();
                    'Z': P.Filter.Ascending(false);
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O in ['N', 'Z'] then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;

    procedure FrozenD(Md: Text; ActCode: Text; Steps: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU ListDb";
    begin
        L.Start(Md, ActCode, '', true);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD2.Drilldown();
                    'Z': P.Filter.Ascending(false);
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O in ['N', 'Z'] then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;

    procedure NoInsertX(Order: Text; Md: Text; Steps: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU ListNoInsert";
    begin
        L.Start(Md, '', Order, false);
        P.OpenView();
        P.Next();
        L.Cut();
        foreach O in ('D,' + Steps).Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD.Drilldown();
                    'N': L.B(P.Next());
                    'K1': L.B(P.GoToKey(1));
                    'GO': P.Go.Invoke();
                    'SF': P.Filter.SetFilter("No.", '1..3');
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;

    procedure NoInsertY(Order: Text; Md: Text; Steps: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU ListNoInsertDb";
    begin
        L.Start(Md, '', Order, true);
        P.OpenView();
        P.Next();
        L.Cut();
        foreach O in ('D,' + Steps).Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD.Drilldown();
                    'N': L.B(P.Next());
                    'K1': L.B(P.GoToKey(1));
                    'GO': P.Go.Invoke();
                    'SF': P.Filter.SetFilter("No.", '1..3');
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;

    procedure NoInsertU(Order: Text; Md: Text; Steps: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU CardNoInsert";
    begin
        L.Start(Md, '', Order, false);
        P.OpenView();
        P.Next();
        L.Cut();
        foreach O in ('D,' + Steps).Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD.Drilldown();
                    'N': L.B(P.Next());
                    'K1': L.B(P.GoToKey(1));
                    'GO': P.Go.Invoke();
                    'SF': P.Filter.SetFilter("No.", '1..3');
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;

    procedure NoInsertW(Order: Text; Md: Text; Steps: Text): Text
    var
        O: Text;
        P: TestPage "LT FZU CardNoInsertDb";
    begin
        L.Start(Md, '', Order, true);
        P.OpenView();
        P.Next();
        L.Cut();
        foreach O in ('D,' + Steps).Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'D': P.DD.Drilldown();
                    'N': L.B(P.Next());
                    'K1': L.B(P.GoToKey(1));
                    'GO': P.Go.Invoke();
                    'SF': P.Filter.SetFilter("No.", '1..3');
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        exit(L.Result());
    end;
}
