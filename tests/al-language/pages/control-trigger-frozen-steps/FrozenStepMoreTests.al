// More cells of FrozenStepTests.al: a control trigger changes the row of a page with ModifyAllowed = false, the next
// move is refused, a second drill-down changes the record again and calls a page method, and the test runs steps. The test
// compares the whole trace with what BC did.
//
// Test <shape>_<change>_<method>_<step>:
//   shape   A card with OnAfterGetRecord, J card whose OnInsertRecord returns false, M list whose OnInsertRecord returns
//           true, E card whose OnInsertRecord is in a page extension, G list with OnAfterGetRecord, a page action and a
//           control trigger that changes nothing, W as G without the action and with Editable = false, H list whose
//           OnAfterGetRecord is in a page extension, Q list with SourceTableView = sorting(Grp) (rows 4, 3, 2, 1), V as G
//           with a list part, D list over database rows.
//           A small letter after it: e opened with OpenEdit, f filter '1..4' set before the first step, b 30 rows.
//   change  cA assigned only, cD Delete(true).
//   method  S CurrPage.SaveRecord(), U CurrPage.Update(), F CurrPage.Update(false).
//   step    N Next, P Previous, F First, L Last, C Close, K1..K25 GoToKey, F4 FindFirstField of row 4, S4 / SE
//           Filter.SetFilter '1..4' / '', GO a page action, DN the control trigger that changes nothing. In that order.
// Trace: as in FrozenStepTests.al; dn the control trigger that changes nothing, xir / xgr the triggers of a page
// extension, ir also with BelowxRec and xRec, after '|' the rows of the source table.
// D_cA_S_N leaves its page open. The log drops the gr lines of a page that an earlier test left open ("LT FZT Log".Own).
codeunit 94152 "LT FZT Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT FZT Log";

    local procedure Finish(Expected: Text)
    begin
        if L.Result() <> Expected then
            Error('expected <%1> but the trace was <%2>', Expected, L.Result());
    end;

    local procedure Begins(Shape: Text; Md: Text; ActCode: Text)
    begin
        if StrPos(Shape, 'b') > 0 then
            L.Start(Md, ActCode, 30)
        else
            L.Start(Md, ActCode, 4);
    end;

    local procedure TA(Shape: Text; Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT CardGet";
    begin
        Begins(Shape, Md, ActCode);
        if StrPos(Shape, 'e') > 0 then P.OpenEdit() else P.OpenView();
        if StrPos(Shape, 'f') > 0 then P.Filter.SetFilter("No.", '1..4');
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'P': L.B(P.Previous());
                    'K4': L.B(P.GoToKey(4));
                    'F4': L.B(P.FindFirstField(P.No, 4));
                    'S4': P.Filter.SetFilter("No.", '1..4');
                    'SE': P.Filter.SetFilter("No.", '');
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TG(Shape: Text; Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT ListGet";
    begin
        Begins(Shape, Md, ActCode);
        if StrPos(Shape, 'e') > 0 then P.OpenEdit() else P.OpenView();
        if StrPos(Shape, 'f') > 0 then P.Filter.SetFilter("No.", '1..4');
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'P': L.B(P.Previous());
                    'L': L.B(P.Last());
                    'K4': L.B(P.GoToKey(4));
                    'K25': L.B(P.GoToKey(25));
                    'K3': L.B(P.GoToKey(3));
                    'K2': L.B(P.GoToKey(2));
                    'F': L.B(P.First());
                    'GO': P.Go.Invoke();
                    'DN': P.DN.Drilldown();
                    'F4': L.B(P.FindFirstField(P.No, 4));
                    'S4': P.Filter.SetFilter("No.", '1..4');
                    'SE': P.Filter.SetFilter("No.", '');
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TJ(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT CardInsertNo";
    begin
        Begins('', Md, ActCode);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TM(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT ListInsert";
    begin
        Begins('', Md, ActCode);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TE(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT CardExtInsert";
    begin
        Begins('', Md, ActCode);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TW(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT ListReadOnly";
    begin
        Begins('', Md, ActCode);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TH(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT ListExtGet";
    begin
        Begins('', Md, ActCode);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'F': L.B(P.First());
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TQ(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT ListByGrp";
    begin
        Begins('', Md, ActCode);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'K1': L.B(P.GoToKey(1));
                    'K4': L.B(P.GoToKey(4));
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TV(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT ListWithPart";
    begin
        Begins('', Md, ActCode);
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    local procedure TD(Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        P: TestPage "LT FZT ListDb";
    begin
        Begins('', Md, ActCode);
        L.FillDb();
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After();
        L.Cut();
        asserterror begin P.DD2.Drilldown(); Commit(); Error('~'); end;
        L.After();
        foreach O in Steps.Split(',') do begin
            L.Add('/');
            asserterror begin
                case O of
                    'N': L.B(P.Next());
                    'F': L.B(P.First());
                    'K3': L.B(P.GoToKey(3));
                    'C': P.Close();
                end;
                if O <> 'C' then L.Add(P.No.Value() + P.Status.Value());
                Commit();
                Error('~');
            end;
            L.After();
        end;
        Finish(Expected);
    end;

    [Test]
    procedure J_cD_S_N()
    begin
        TJ('cD', 'S', 'N,C',
          'u ir2No2 v2c / N 2c / | 1n1 3n3 4n4');
    end;

    [Test]
    procedure J_cD_U_N()
    begin
        TJ('cD', 'U', 'N,N,C',
          'u ir2No2 v2c / N 3n3 / Y 4n4 / qc4 cl4 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure M_cD_S_N()
    begin
        TM('cD', 'S', 'N,C',
          'u ir2Yes2 ti2 v2c / N 2c / | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure M_cD_U_N()
    begin
        TM('cD', 'U', 'N,N,C',
          'u ir2Yes2 ti2 v2c / N 2c / Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure E_cD_S_N()
    begin
        TE('cD', 'S', 'N,C',
          'u xir2No ti2 v2c / N 2c / | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure E_cD_U_N()
    begin
        TE('cD', 'U', 'N,N,C',
          'u xir2No ti2 v2c / N 2c / Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_SE()
    begin
        TA('A', 'cA', 'U', 'SE,N,C',
          'u tm2 v2d / gr2 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Af_cA_U_SE()
    begin
        TA('Af', 'cA', 'U', 'SE,N,C',
          'u tm2 v2d / gr2 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Af_cA_U_S4()
    begin
        TA('Af', 'cA', 'U', 'S4,N,C',
          'u tm2 v2d / gr2 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Af_cA_U_N()
    begin
        TA('Af', 'cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_K4()
    begin
        TA('A', 'cA', 'U', 'K4,P,C',
          'u tm2 v2d / gr2 gr3 gr4 Y 4n4 / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_F4()
    begin
        TA('A', 'cA', 'U', 'F4,P,C',
          'u tm2 v2d / gr2 gr3 gr4 Y 4n4 / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Ae_cA_U_N()
    begin
        TA('Ae', 'cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Ae_cA_U_F4()
    begin
        TA('Ae', 'cA', 'U', 'F4,C',
          'u tm2 v2d / gr2 gr3 gr4 Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_SE()
    begin
        TG('G', 'cA', 'U', 'SE,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Gf_cA_U_SE()
    begin
        TG('Gf', 'cA', 'U', 'SE,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Gf_cA_U_S4()
    begin
        TG('Gf', 'cA', 'U', 'S4,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Gf_cA_U_N()
    begin
        TG('Gf', 'cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_K4()
    begin
        TG('G', 'cA', 'U', 'K4,P,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 4n4 / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_F4()
    begin
        TG('G', 'cA', 'U', 'F4,P,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 4n4 / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Ge_cA_U_N()
    begin
        TG('Ge', 'cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Gb_cA_U_N()
    begin
        TG('Gb', 'cA', 'U', 'N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr5 gr6 gr7 gr8 gr9 gr10 gr11 gr12 gr13 gr14 gr15 gr16 gr17 gr18 gr19 gr20 gr21 gr2 gr1 N 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4 5n5 6n6 7n7 8n8 9n9 10n10 11n11 12n12 13n13 14n14 15n15 16n16 17n17 18n18 19n19 20n20 21n21 22n22 23n23 24n24 25n25 26n26 27n27 28n28 29n29 30n30');
    end;

    [Test]
    procedure Gb_cA_U_L()
    begin
        TG('Gb', 'cA', 'U', 'L,C',
          'u tm2 v2d / gr20 gr21 gr22 gr23 gr24 gr25 gr26 gr27 gr28 gr29 gr30 gr2 gr2 gr3 gr4 gr5 gr6 gr7 gr8 gr9 gr10 gr11 gr12 gr13 gr14 gr15 gr16 gr17 gr18 gr19 gr20 gr21 gr2 gr1 Y 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4 5n5 6n6 7n7 8n8 9n9 10n10 11n11 12n12 13n13 14n14 15n15 16n16 17n17 18n18 19n19 20n20 21n21 22n22 23n23 24n24 25n25 26n26 27n27 28n28 29n29 30n30');
    end;

    [Test]
    procedure Gb_cA_U_K25()
    begin
        TG('Gb', 'cA', 'U', 'K25,C',
          'u tm2 v2d / gr2 gr3 gr4 gr5 gr6 gr7 gr8 gr9 gr10 gr11 gr12 gr13 gr14 gr15 gr16 gr17 gr18 gr19 gr20 gr21 gr2 gr1 gr20 gr21 gr22 gr23 gr24 gr25 gr26 gr27 gr28 gr29 gr30 Y 25n25 / gr25 qc25 cl25 | 1n1 2d 3n3 4n4 5n5 6n6 7n7 8n8 9n9 10n10 11n11 12n12 13n13 14n14 15n15 16n16 17n17 18n18 19n19 20n20 21n21 22n22 23n23 24n24 25n25 26n26 27n27 28n28 29n29 30n30');
    end;

    [Test]
    procedure G_cA_U_NF()
    begin
        TG('G', 'cA', 'U', 'N,F,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 1n1 / qc1 cl1 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NNGO()
    begin
        TG('G', 'cA', 'U', 'N,N,GO,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 gr3 go3n3 gr3 gr3 gr4 gr3 gr2 gr1 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_GOGO()
    begin
        TG('G', 'cA', 'U', 'GO,GO,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 gr2 gr2 go2d gr2 gr2 gr3 gr4 gr2 gr1 2d / gr2 gr2 go2d gr2 gr2 gr3 gr4 gr2 gr1 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_K3GO()
    begin
        TG('G', 'cA', 'U', 'K3,GO,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 3n3 / gr3 gr3 go3n3 gr3 gr3 gr4 gr3 gr2 gr1 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_K3N()
    begin
        TG('G', 'cA', 'U', 'K3,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NK2()
    begin
        TG('G', 'cA', 'U', 'N,K2,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_DN()
    begin
        TG('G', 'cA', 'U', 'DN,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 gr2 dn2d 2d / qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NDN()
    begin
        TG('G', 'cA', 'U', 'N,DN,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / gr2 dn2d 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NS4()
    begin
        TG('G', 'cA', 'U', 'N,S4,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / gr1 gr2 gr3 gr4 1n1 / gr1 qc1 cl1 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure W_cA_U_N()
    begin
        TW('cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure H_cA_U_N()
    begin
        TH('cA', 'U', 'N,N,C',
          'u tm2 v2d / xgr2 xgr3 xgr4 xgr2 xgr1 N 2d / Y 3n3 / xgr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure H_cA_U_F()
    begin
        TH('cA', 'U', 'F,N,C',
          'u tm2 v2d / xgr2 xgr3 xgr4 xgr2 xgr1 N 2d / Y 3n3 / xgr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure Q_cA_U_N()
    begin
        TQ('cA', 'U', 'N,N,C',
          'u tm3 v3d / gr3 gr3 gr2 gr1 gr3 gr4 N 3d / Y 2n2 / gr2 qc2 cl2 | 1n1 2n2 3d 4n4');
    end;

    [Test]
    procedure Q_cA_U_K1()
    begin
        TQ('cA', 'U', 'K1,C',
          'u tm3 v3d / gr3 gr3 gr2 gr1 gr3 gr4 Y 1n1 / gr1 qc1 cl1 | 1n1 2n2 3d 4n4');
    end;

    [Test]
    procedure Q_cA_U_K4()
    begin
        TQ('cA', 'U', 'K4,N,C',
          'u tm3 v3d / gr3 gr3 gr2 gr1 gr3 gr4 N 3d / Y 2n2 / gr2 qc2 cl2 | 1n1 2n2 3d 4n4');
    end;

    [Test]
    procedure V_cA_U_N()
    begin
        TV('cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure D_cA_U_N()
    begin
        TD('cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure D_cA_U_F()
    begin
        TD('cA', 'U', 'F,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure D_cA_U_K3()
    begin
        TD('cA', 'U', 'K3,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure D_cA_F_N()
    begin
        TD('cA', 'F', 'N,N,C',
          'u v2d / gr2 gr3 gr4 gr2 gr1 N 2c / Y 3n3 / gr3 qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure D_cA_S_N()
    begin
        TD('cA', 'S', 'N,C',
          'u tm2 v2d / N 2d / | 1n1 2d 3n3 4n4');
    end;
}
