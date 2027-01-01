// A control trigger changes the row of a temporary page with ModifyAllowed = false (first drill-down, Modify(true)); the
// next move is refused; a second drill-down then changes the record again and calls a page method. The test runs steps on
// the page and compares the whole trace with what BC did.
//
// Test <page>_<change>_<method>_<step>:
//   page    A card with OnAfterGetRecord, I card with OnInsertRecord, L list without record triggers,
//           G list with OnAfterGetRecord. A '4' after the letter: the page is on the last row (4), else on row 2.
//   change  c0 none, cA assigned only, cM Modify(true), cO Modify(true) through another variable, cD Delete(true),
//           cK Rename(9).
//   method  S CurrPage.SaveRecord(), U CurrPage.Update(), F CurrPage.Update(false), X CurrPage.Close().
//   step    N Next, P Previous, F First, L Last, C Close, OK the OK action, GO a page action, GO2 it twice, NEW New(),
//           SK Filter.SetCurrentKey, SF/SX/SY Filter.SetFilter '2..3' / '3..4' / '1', FH/FO/FE/FM FindFirstField of
//           row 2/3/1/9, FN/FP FindNextField 3 / FindPreviousField 1, KO/KE/KM GoToKey 3/1/9. N or NGO etc.: in that order.
// Trace: t / u the two drill-downs, ti / tm table OnInsert / OnModify, nr / gr / ir / qc / cl page OnNewRecord /
// OnAfterGetRecord / OnInsertRecord / OnQueryClosePage / OnClosePage with the row number, v the record in the trigger
// after the method, go the page action, Y / N the answer of a move, '/' the next step followed by the row on the page,
// after '|' the rows of the temporary table.
//
// FrozenStepMoreTests.al adds a database source table, page extension triggers, OnInsertRecord that returns false, 30
// rows, a sort key other than the primary key, a list part and OpenEdit.
//
// Not measured in either file: OnModifyRecord or OnAfterGetCurrRecord on these pages, SetAscending,
// TestPage.Edit/View after the refusal, a list part with rows or triggers, a database source table on a card.
codeunit 93771 "LT FZS Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT FZS Log";

    local procedure T(Shape: Text; Md: Text; ActCode: Text; Steps: Text; Expected: Text)
    var
        O: Text;
        AtLast: Boolean;
        A: TestPage "LT FZS CardGet";
        I: TestPage "LT FZS CardInsert";
        G: TestPage "LT FZS ListGet";
        LL: TestPage "LT FZS ListPlain";
    begin
        L.Start(Md, ActCode);
        AtLast := StrPos(Shape, '4') > 0;
        case CopyStr(Shape, 1, 1) of
            'A':
                begin
                    A.OpenView();
                    if AtLast then A.Last() else A.Next();
                    A.DD.Drilldown();
                    Commit();
                    asserterror begin if AtLast then L.B(A.Previous()) else L.B(A.Next()); Commit(); Error('~'); end;
                    L.After();
                    L.Cut();
                    asserterror begin A.DD2.Drilldown(); Commit(); Error('~'); end;
                    L.After();
                    foreach O in Steps.Split(',') do begin
                        L.Add('/');
                        asserterror begin
                            case O of
                                'N': L.B(A.Next());
                                'P': L.B(A.Previous());
                                'F': L.B(A.First());
                                'L': L.B(A.Last());
                                'FH': L.B(A.FindFirstField(A.No, 2));
                                'FO': L.B(A.FindFirstField(A.No, 3));
                                'FN': L.B(A.FindNextField(A.No, 3));
                                'FP': L.B(A.FindPreviousField(A.No, 1));
                                'SK': A.Filter.SetCurrentKey("No.");
                                'SF': A.Filter.SetFilter("No.", '2..3');
                                'FE': L.B(A.FindFirstField(A.No, 1));
                                'FM': L.B(A.FindFirstField(A.No, 9));
                                'KE': L.B(A.GoToKey(1));
                                'KM': L.B(A.GoToKey(9));
                                'SX': A.Filter.SetFilter("No.", '3..4');
                                'SY': A.Filter.SetFilter("No.", '1');
                                'NEW': A.New();
                                'GO': A.Go.Invoke();
                                'OK': A.OK().Invoke();
                                'C': A.Close();
                            end;
                            if not (O in ['C', 'OK']) then L.Add(A.No.Value() + A.Status.Value());
                            Commit();
                            Error('~');
                        end;
                        L.After();
                    end;
                end;
            'I':
                begin
                    I.OpenView();
                    I.Next();
                    I.DD.Drilldown();
                    Commit();
                    asserterror begin L.B(I.Next()); Commit(); Error('~'); end;
                    L.After();
                    L.Cut();
                    asserterror begin I.DD2.Drilldown(); Commit(); Error('~'); end;
                    L.After();
                    foreach O in Steps.Split(',') do begin
                        L.Add('/');
                        asserterror begin
                            case O of
                                'N': L.B(I.Next());
                                'F': L.B(I.First());
                                'C': I.Close();
                            end;
                            if O <> 'C' then L.Add(I.No.Value() + I.Status.Value());
                            Commit();
                            Error('~');
                        end;
                        L.After();
                    end;
                end;
            'G':
                begin
                    G.OpenView();
                    if AtLast then G.Last() else G.Next();
                    G.DD.Drilldown();
                    Commit();
                    asserterror begin if AtLast then L.B(G.Previous()) else L.B(G.Next()); Commit(); Error('~'); end;
                    L.After();
                    L.Cut();
                    asserterror begin G.DD2.Drilldown(); Commit(); Error('~'); end;
                    L.After();
                    foreach O in Steps.Split(',') do begin
                        L.Add('/');
                        asserterror begin
                            case O of
                                'N': L.B(G.Next());
                                'P': L.B(G.Previous());
                                'F': L.B(G.First());
                                'L': L.B(G.Last());
                                'KO': L.B(G.GoToKey(3));
                                'FO': L.B(G.FindFirstField(G.No, 3));
                                'SF': G.Filter.SetFilter("No.", '2..3');
                                'FE': L.B(G.FindFirstField(G.No, 1));
                                'FM': L.B(G.FindFirstField(G.No, 9));
                                'KE': L.B(G.GoToKey(1));
                                'KM': L.B(G.GoToKey(9));
                                'SX': G.Filter.SetFilter("No.", '3..4');
                                'SY': G.Filter.SetFilter("No.", '1');
                                'GO': G.Go.Invoke();
                                'C': G.Close();
                            end;
                            if O <> 'C' then L.Add(G.No.Value() + G.Status.Value());
                            Commit();
                            Error('~');
                        end;
                        L.After();
                    end;
                end;
            'L':
                begin
                    LL.OpenView();
                    if AtLast then LL.Last() else LL.Next();
                    LL.DD.Drilldown();
                    Commit();
                    asserterror begin if AtLast then L.B(LL.Previous()) else L.B(LL.Next()); Commit(); Error('~'); end;
                    L.After();
                    L.Cut();
                    asserterror begin LL.DD2.Drilldown(); Commit(); Error('~'); end;
                    L.After();
                    foreach O in Steps.Split(',') do begin
                        L.Add('/');
                        asserterror begin
                            case O of
                                'N': L.B(LL.Next());
                                'P': L.B(LL.Previous());
                                'F': L.B(LL.First());
                                'L': L.B(LL.Last());
                                'KO': L.B(LL.GoToKey(3));
                                'FH': L.B(LL.FindFirstField(LL.No, 2));
                                'FO': L.B(LL.FindFirstField(LL.No, 3));
                                'FN': L.B(LL.FindNextField(LL.No, 3));
                                'FP': L.B(LL.FindPreviousField(LL.No, 1));
                                'SK': LL.Filter.SetCurrentKey("No.");
                                'SF': LL.Filter.SetFilter("No.", '2..3');
                                'FE': L.B(LL.FindFirstField(LL.No, 1));
                                'FM': L.B(LL.FindFirstField(LL.No, 9));
                                'KE': L.B(LL.GoToKey(1));
                                'KM': L.B(LL.GoToKey(9));
                                'SX': LL.Filter.SetFilter("No.", '3..4');
                                'SY': LL.Filter.SetFilter("No.", '1');
                                'NEW': LL.New();
                                'GO': LL.Go.Invoke();
                                'OK': LL.OK().Invoke();
                                'C': LL.Close();
                            end;
                            if not (O in ['C', 'OK']) then L.Add(LL.No.Value() + LL.Status.Value());
                            Commit();
                            Error('~');
                        end;
                        L.After();
                    end;
                end;
        end;
        if L.Result() <> Expected then
            Error('expected <%1> but the trace was <%2>', Expected, L.Result());
    end;

    [Test]
    procedure A_cA_U_FH()
    begin
        T('A', 'cA', 'U', 'FH,N,C',
          'u tm2 v2d / gr2 Y 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_FE()
    begin
        T('A', 'cA', 'U', 'FE,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr1 gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_FM()
    begin
        T('A', 'cA', 'U', 'FM,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr1 gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_KE()
    begin
        T('A', 'cA', 'U', 'KE,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr1 gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_KM()
    begin
        T('A', 'cA', 'U', 'KM,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr1 gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_SX()
    begin
        T('A', 'cA', 'U', 'SX,P,N,C',
          'u tm2 v2d / gr3 3n3 / N 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_SY()
    begin
        T('A', 'cA', 'U', 'SY,P,N,C',
          'u tm2 v2d / gr1 1n1 / N 1n1 / N 1n1 / qc1 cl1 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cD_F_FO()
    begin
        T('A', 'cD', 'F', 'FO,N,C',
          'u v2c / gr3 Y 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_FE()
    begin
        T('L', 'cA', 'U', 'FE,N,C',
          'u tm2 v2d / N 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_FM()
    begin
        T('L', 'cA', 'U', 'FM,N,C',
          'u tm2 v2d / N 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_KE()
    begin
        T('L', 'cA', 'U', 'KE,N,C',
          'u tm2 v2d / N 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_KM()
    begin
        T('L', 'cA', 'U', 'KM,N,C',
          'u tm2 v2d / N 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_SX()
    begin
        T('L', 'cA', 'U', 'SX,P,N,C',
          'u tm2 v2d / 3n3 / N 3n3 / Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_SY()
    begin
        T('L', 'cA', 'U', 'SY,P,N,C',
          'u tm2 v2d / 1n1 / N 1n1 / N 1n1 / qc1 cl1 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cD_F_FO()
    begin
        T('L', 'cD', 'F', 'FO,N,C',
          'u v2c / Y 3n3 / Y 4n4 / qc4 cl4 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_FE()
    begin
        T('G', 'cA', 'U', 'FE,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_FM()
    begin
        T('G', 'cA', 'U', 'FM,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_KE()
    begin
        T('G', 'cA', 'U', 'KE,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_KM()
    begin
        T('G', 'cA', 'U', 'KM,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_SX()
    begin
        T('G', 'cA', 'U', 'SX,P,N,C',
          'u tm2 v2d / gr3 gr4 gr3 3n3 / N 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_SY()
    begin
        T('G', 'cA', 'U', 'SY,P,N,C',
          'u tm2 v2d / gr1 1n1 / N 1n1 / N 1n1 / qc1 cl1 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NP()
    begin
        T('G', 'cA', 'U', 'N,N,P,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / Y 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NL()
    begin
        T('G', 'cA', 'U', 'N,L,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NKO()
    begin
        T('G', 'cA', 'U', 'N,KO,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_NGO()
    begin
        T('G', 'cA', 'U', 'N,GO,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / gr2 gr2 go2d gr2 gr2 gr3 gr4 gr2 gr1 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_KOC()
    begin
        T('G', 'cA', 'U', 'KO,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_FO()
    begin
        T('A', 'cA', 'U', 'FO,N,C',
          'u tm2 v2d / gr2 gr3 Y 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_FN()
    begin
        T('A', 'cA', 'U', 'FN,N,C',
          'u tm2 v2d / gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_FP()
    begin
        T('A', 'cA', 'U', 'FP,N,C',
          'u tm2 v2d / gr2 N 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_SK()
    begin
        T('A', 'cA', 'U', 'SK,N,C',
          'u tm2 v2d / gr2 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_SF()
    begin
        T('A', 'cA', 'U', 'SF,P,N,N,N,C',
          'u tm2 v2d / gr2 2d / N 2d / gr3 Y 3n3 / N 3n3 / N 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_NEW()
    begin
        T('A', 'cA', 'U', 'NEW,N,C',
          'u tm2 v2d / 2d / gr2 N 2d / qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_GO()
    begin
        T('A', 'cA', 'U', 'GO,N,C',
          'u tm2 v2d / gr2 gr2 go2d gr2 gr2 2d / gr3 Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_GO2()
    begin
        T('A', 'cA', 'U', 'GO,GO,C',
          'u tm2 v2d / gr2 gr2 go2d gr2 gr2 2d / gr2 go2d gr2 gr2 2d / qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_U_OK()
    begin
        T('A', 'cA', 'U', 'OK',
          'u tm2 v2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_FH()
    begin
        T('A', 'cA', 'F', 'FH,N,C',
          'u v2d / gr2 Y 2c / gr3 Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_FO()
    begin
        T('A', 'cA', 'F', 'FO,N,C',
          'u v2d / gr2 gr3 Y 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_FN()
    begin
        T('A', 'cA', 'F', 'FN,N,C',
          'u v2d / gr2 N 2c / gr3 Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_FP()
    begin
        T('A', 'cA', 'F', 'FP,N,C',
          'u v2d / gr2 N 2c / gr3 Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_SK()
    begin
        T('A', 'cA', 'F', 'SK,N,C',
          'u v2d / gr2 2c / gr3 Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_SF()
    begin
        T('A', 'cA', 'F', 'SF,P,N,N,N,C',
          'u v2d / gr2 2c / N 2c / gr3 Y 3n3 / N 3n3 / N 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_NEW()
    begin
        T('A', 'cA', 'F', 'NEW,N,C',
          'u v2d / 2d / gr2 N 2c / qc2 cl2 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_GO()
    begin
        T('A', 'cA', 'F', 'GO,N,C',
          'u v2d / gr2 gr2 go2c gr2 gr2 2c / gr3 Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cA_F_OK()
    begin
        T('A', 'cA', 'F', 'OK',
          'u v2d / gr2 qc2 cl2 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cD_F_N()
    begin
        T('A', 'cD', 'F', 'N,P,C',
          'u v2c / gr3 N 3n3 / gr1 Y 1n1 / qc1 cl1 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure A_cD_F_P()
    begin
        T('A', 'cD', 'F', 'P,N,C',
          'u v2c / gr3 N 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure A_cD_F_SF()
    begin
        T('A', 'cD', 'F', 'SF,N,C',
          'u v2c / gr3 3n3 / N 3n3 / qc3 cl3 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure A4_cD_F_N()
    begin
        T('A4', 'cD', 'F', 'N,N,C',
          'u v4c / gr3 N 3n3 / N 3n3 / qc3 cl3 | 1n1 2n2 3n3');
    end;

    [Test]
    procedure A4_cD_F_P()
    begin
        T('A4', 'cD', 'F', 'P,P,C',
          'u v4c / gr3 N 3n3 / gr2 Y 2n2 / qc2 cl2 | 1n1 2n2 3n3');
    end;

    [Test]
    procedure A_cD_S_N()
    begin
        T('A', 'cD', 'S', 'N,C',
          'u ti2 v2c / N 2c / | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure A_cD_U_N()
    begin
        T('A', 'cD', 'U', 'N,N,C',
          'u ti2 v2c / gr2 N 2c / gr3 Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure I_cD_S_N()
    begin
        T('I', 'cD', 'S', 'N,C',
          'u ir2 ti2 v2c / N 2c / | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure I_cD_U_N()
    begin
        T('I', 'cD', 'U', 'N,N,C',
          'u ir2 ti2 v2c / N 2c / Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure I_cD_F_N()
    begin
        T('I', 'cD', 'F', 'N,N,C',
          'u v2c / N 3n3 / Y 4n4 / qc4 cl4 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure I_cA_S_N()
    begin
        T('I', 'cA', 'S', 'N,C',
          'u tm2 v2d / N 2d / | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_FH()
    begin
        T('L', 'cA', 'U', 'FH,N,C',
          'u tm2 v2d / Y 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_FO()
    begin
        T('L', 'cA', 'U', 'FO,N,C',
          'u tm2 v2d / Y 3n3 / Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_FN()
    begin
        T('L', 'cA', 'U', 'FN,N,C',
          'u tm2 v2d / N 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_FP()
    begin
        T('L', 'cA', 'U', 'FP,N,C',
          'u tm2 v2d / N 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_SK()
    begin
        T('L', 'cA', 'U', 'SK,N,C',
          'u tm2 v2d / 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_SF()
    begin
        T('L', 'cA', 'U', 'SF,P,N,N,N,C',
          'u tm2 v2d / 2d / N 2d / Y 3n3 / N 3n3 / N 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_NEW()
    begin
        T('L', 'cA', 'U', 'NEW,N,C',
          'u tm2 v2d / 2d / N 2d / qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_GO()
    begin
        T('L', 'cA', 'U', 'GO,N,C',
          'u tm2 v2d / go2d 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_OK()
    begin
        T('L', 'cA', 'U', 'OK',
          'u tm2 v2d / qc2 cl2 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_KO()
    begin
        T('L', 'cA', 'U', 'KO,N,C',
          'u tm2 v2d / Y 3n3 / Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_F()
    begin
        T('L', 'cA', 'U', 'F,N,C',
          'u tm2 v2d / N 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_U_L()
    begin
        T('L', 'cA', 'U', 'L,N,C',
          'u tm2 v2d / Y 2d / Y 3n3 / qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure L_cA_F_FO()
    begin
        T('L', 'cA', 'F', 'FO,N,C',
          'u v2d / Y 3n3 / Y 4n4 / qc4 cl4 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure L_cA_F_SF()
    begin
        T('L', 'cA', 'F', 'SF,P,N,N,N,C',
          'u v2d / 2c / N 2c / Y 3n3 / N 3n3 / N 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure L_cA_F_NEW()
    begin
        T('L', 'cA', 'F', 'NEW,N,C',
          'u v2d / 2d / N 2c / qc2 cl2 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure L_cA_F_GO()
    begin
        T('L', 'cA', 'F', 'GO,N,C',
          'u v2d / go2c 2c / Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure L_cA_F_OK()
    begin
        T('L', 'cA', 'F', 'OK',
          'u v2d / qc2 cl2 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure L_cD_F_N()
    begin
        T('L', 'cD', 'F', 'N,P,C',
          'u v2c / N 3n3 / Y 1n1 / qc1 cl1 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure L_cD_F_P()
    begin
        T('L', 'cD', 'F', 'P,N,C',
          'u v2c / N 3n3 / Y 4n4 / qc4 cl4 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure L4_cD_F_N()
    begin
        T('L4', 'cD', 'F', 'N,N,C',
          'u v4c / N 3n3 / N 3n3 / qc3 cl3 | 1n1 2n2 3n3');
    end;

    [Test]
    procedure L4_cD_F_P()
    begin
        T('L4', 'cD', 'F', 'P,P,C',
          'u v4c / N 3n3 / Y 2n2 / qc2 cl2 | 1n1 2n2 3n3');
    end;

    [Test]
    procedure G_c0_S_N()
    begin
        T('G', 'c0', 'S', 'N,F,C',
          'u tm2 v2c / N 2c / N 2c / | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure G_cA_S_N()
    begin
        T('G', 'cA', 'S', 'N,F,C',
          'u tm2 v2d / N 2d / N 2d / | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cD_S_N()
    begin
        T('G', 'cD', 'S', 'N,F,C',
          'u ti2 v2c / N 2c / N 2c / | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure G_cA_X_N()
    begin
        T('G', 'cA', 'X', 'N,F,C',
          'u v2d / N 2d / N 2d / | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure G_c0_U_N()
    begin
        T('G', 'c0', 'U', 'N,N,C',
          'u tm2 v2c / gr2 gr3 gr4 gr2 gr1 N 2c / Y 3n3 / gr3 qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_N()
    begin
        T('G', 'cA', 'U', 'N,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_F()
    begin
        T('G', 'cA', 'U', 'F,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_L()
    begin
        T('G', 'cA', 'U', 'L,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_KO()
    begin
        T('G', 'cA', 'U', 'KO,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_FO()
    begin
        T('G', 'cA', 'U', 'FO,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_SF()
    begin
        T('G', 'cA', 'U', 'SF,P,N,N,N,C',
          'u tm2 v2d / gr2 gr3 gr2 2d / N 2d / Y 3n3 / N 3n3 / N 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_GO()
    begin
        T('G', 'cA', 'U', 'GO,N,C',
          'u tm2 v2d / gr2 gr3 gr4 gr2 gr1 gr2 gr2 go2d gr2 gr2 gr3 gr4 gr2 gr1 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cA_U_C()
    begin
        T('G', 'cA', 'U', 'C',
          'u tm2 v2d / | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cM_U_N()
    begin
        T('G', 'cM', 'U', 'N,N,C',
          'u tm2 tm2 v2d / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cO_U_N()
    begin
        T('G', 'cO', 'U', 'N,N,C',
          'u tm2 tm2 v2c / gr2 gr3 gr4 gr2 gr1 N 2c / Y 3n3 / gr3 qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure G_cK_U_N()
    begin
        T('G', 'cK', 'U', 'N,N,C',
          'u tm9 v9c / gr9 gr4 gr3 gr1 N 9c / N 9c / gr9 qc9 cl9 | 1n1 3n3 4n4 9c');
    end;

    [Test]
    procedure G_cA_F_N()
    begin
        T('G', 'cA', 'F', 'N,N,C',
          'u v2d / gr2 gr3 gr4 gr2 gr1 N 2c / Y 3n3 / gr3 qc3 cl3 | 1n1 2c 3n3 4n4');
    end;

    [Test]
    procedure G_cO_F_N()
    begin
        T('G', 'cO', 'F', 'N,N,C',
          'u tm2 v2c / gr2 gr3 gr4 gr2 gr1 N 2d / Y 3n3 / gr3 qc3 cl3 | 1n1 2d 3n3 4n4');
    end;

    [Test]
    procedure G_cD_F_N()
    begin
        T('G', 'cD', 'F', 'N,N,C',
          'u v2c / gr3 gr4 gr3 gr1 N 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 3n3 4n4');
    end;

    [Test]
    procedure G4_cD_F_N()
    begin
        T('G4', 'cD', 'F', 'N,N,C',
          'u v4c / gr3 gr2 gr1 N 3n3 / N 3n3 / gr3 qc3 cl3 | 1n1 2n2 3n3');
    end;
}
