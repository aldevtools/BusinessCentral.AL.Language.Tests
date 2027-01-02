// A control trigger changes the row of a page with ModifyAllowed = false (first drill-down, Modify(true)); the next move is
// refused; then the test changes the sort order or runs a second control trigger, moves and closes. Each test compares the
// whole trace with what BC did.
//
// A card and G list over temporary rows, B card and D list over database rows; test <page>_<change>_<method>.
//   change  cA assigned only, cM Modify(true), cD Delete(true), cK Rename(9).
//   method  S CurrPage.SaveRecord(), U CurrPage.Update(), F CurrPage.Update(false).
//   Z_ sorts descending first, _Z_ after the second drill-down; AE AssistEdit, LK Lookup instead of DrillDown; GK the list
//   sorted by the second key.
// X, Y, U, W have InsertAllowed = false and one drill-down: X list over temporary rows, Y list over database rows, U card
// over temporary rows, W card over database rows; K second key, Z descending. Steps: N Next, K1 GoToKey(1), GO a page
// action, SF Filter.SetFilter "No." '1..3', C Close, NNN = N, N, drill-down, N.
//
// D_Z_S_N, D_cD_S, D_cD_U and D_cK_S leave their page open. Such a page reads its row again when a later test changes the
// table. The log drops those lines ("LT FZU Log".Own). Not asserted: how often they come; the count differs per BC version.
codeunit 94155 "LT FZU Tests"
{
    Subtype = Test;

    var
        R: Codeunit "LT FZU Run";

    local procedure Is(Trace: Text; Expected: Text)
    begin
        if Trace <> Expected then
            Error('expected <%1> but the trace was <%2>', Expected, Trace);
    end;

    [Test] procedure A_Z_S_N() begin Is(R.FrozenA('cA', 'S', 'D,N,C', 'Z'), '/ 2c / u tm2 v2d / N 2d / | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_Z_U_N() begin Is(R.FrozenA('cA', 'U', 'D,N,C', 'Z'), '/ 2c / u tm2 v2d / gr2 N 2d / qc2 cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_Z_F_N() begin Is(R.FrozenA('cA', 'F', 'D,N,C', 'Z'), '/ 2c / u v2d / gr2 N 2c / qc2 cl2 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure A_U_Z_N() begin Is(R.FrozenA('cA', 'U', 'Z,N,C', 'D'), '/ u tm2 v2d / gr2 2d / gr1 Y 1n1 / qc1 cl1 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_F_Z_N() begin Is(R.FrozenA('cA', 'F', 'Z,N,C', 'D'), '/ u v2d / gr2 2c / gr1 Y 1n1 / qc1 cl1 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure G_Z_S_N() begin Is(R.FrozenG('', 'cA', 'S', 'D,N,C', 'Z'), '/ 2c / u tm2 v2d / N 2d / | 1n1 2d 3n3 4n4'); end;
    [Test] procedure G_Z_U_N() begin Is(R.FrozenG('', 'cA', 'U', 'D,N,C', 'Z'), '/ 2c / u tm2 v2d / gr2 gr1 gr2 gr3 gr4 N 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure G_Z_F_N() begin Is(R.FrozenG('', 'cA', 'F', 'D,N,C', 'Z'), '/ 2c / u v2d / gr2 gr1 gr2 gr3 gr4 N 2c / gr2 qc2 cl2 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure G_U_Z_N() begin Is(R.FrozenG('', 'cA', 'U', 'Z,N,C', 'D'), '/ u tm2 v2d / gr2 gr1 gr2 gr3 gr4 2d / Y 1n1 / gr1 qc1 cl1 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure G_F_Z_N() begin Is(R.FrozenG('', 'cA', 'F', 'Z,N,C', 'D'), '/ u v2d / gr2 gr1 gr2 gr3 gr4 2c / Y 1n1 / gr1 qc1 cl1 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure GK_Z_U_N() begin Is(R.FrozenG('K', 'cA', 'U', 'D,N,C', 'Z'), '/ 1c / u tm1 v1d / gr1 gr1 gr2 gr3 gr4 gr1 N 1d / qc1 cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure GK_U_Z_N() begin Is(R.FrozenG('K', 'cA', 'U', 'Z,N,C', 'D'), '/ u tm1 v1d / gr1 gr2 gr3 gr4 gr1 gr1 gr2 gr3 gr4 gr1 1d / Y 2n2 / gr2 qc2 cl2 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure D_Z_S_N() begin Is(R.FrozenD('cA', 'S', 'Z,D,N,C'), '/ 2c / u tm2 v2d / N 2d / | 1n1 2d 3n3 4n4'); end;
    [Test] procedure D_Z_U_N() begin Is(R.FrozenD('cA', 'U', 'Z,D,N,C'), '/ 2c / u tm2 v2d / gr2 gr1 gr2 gr3 gr4 N 2d / gr2 qc2 cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure D_Z_F_N() begin Is(R.FrozenD('cA', 'F', 'Z,D,N,C'), '/ 2c / u v2d / gr2 gr1 gr2 gr3 gr4 N 2c / gr2 qc2 cl2 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure D_U_Z_N() begin Is(R.FrozenD('cA', 'U', 'D,Z,N,C'), '/ u tm2 v2d / gr2 gr1 gr2 gr3 gr4 2d / Y 1n1 / gr1 qc1 cl1 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_AE_S() begin Is(R.FrozenA('cA', 'S', 'N,N,C', 'A'), '/ u tm2 v2d gr2 / gr3 Y 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_AE_U() begin Is(R.FrozenA('cA', 'U', 'N,N,C', 'A'), '/ u tm2 v2d gr2 / gr3 gr3 Y 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_AE_F() begin Is(R.FrozenA('cA', 'F', 'N,N,C', 'A'), '/ u v2d / gr2 N 2c / gr3 Y 3n3 / qc3 cl3 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure A_LK_S() begin Is(R.FrozenA('cA', 'S', 'N,N,C', 'K'), '/ u tm2 v2d / N 2d / N 2d / | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_LK_U() begin Is(R.FrozenA('cA', 'U', 'N,N,C', 'K'), '/ u tm2 v2d gr2 / gr3 Y 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure A_LK_F() begin Is(R.FrozenA('cA', 'F', 'N,N,C', 'K'), '/ u v2d gr2 / gr3 Y 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure G_AE_S() begin Is(R.FrozenG('', 'cA', 'S', 'N,N,C', 'A'), '/ u tm2 v2d gr2 / Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure G_AE_U() begin Is(R.FrozenG('', 'cA', 'U', 'N,N,C', 'A'), '/ u tm2 v2d gr2 / gr3 gr3 gr4 gr3 gr2 gr1 Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure G_AE_F() begin Is(R.FrozenG('', 'cA', 'F', 'N,N,C', 'A'), '/ u v2d / gr2 gr3 gr4 gr2 gr1 N 2c / Y 3n3 / gr3 qc3 cl3 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure G_LK_S() begin Is(R.FrozenG('', 'cA', 'S', 'N,N,C', 'K'), '/ u tm2 v2d / N 2d / N 2d / | 1n1 2d 3n3 4n4'); end;
    [Test] procedure G_LK_U() begin Is(R.FrozenG('', 'cA', 'U', 'N,N,C', 'K'), '/ u tm2 v2d gr2 gr3 gr4 gr2 gr1 / Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure G_LK_F() begin Is(R.FrozenG('', 'cA', 'F', 'N,N,C', 'K'), '/ u v2d gr2 gr3 gr4 gr2 gr1 / Y 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 2c 3n3 4n4'); end;
    [Test] procedure B_cD_S() begin Is(R.FrozenB('cD', 'S', 'D,N,N,C'), '/ u tm2 ERR[TestWrapped:CSideRecordNotFound: The LT FZU Row does not exist. Identification fields and values: No.=''2''] / N 2c / N 2c / | 1n1 2c 3n3 4n4'); end;
    [Test] procedure B_cD_U() begin Is(R.FrozenB('cD', 'U', 'D,N,N,C'), '/ u tm2 ERR[TestWrapped:CSideRecordNotFound: The LT FZU Row does not exist. Identification fields and values: No.=''2''] / N 2c / N 2c / | 1n1 2c 3n3 4n4'); end;
    [Test] procedure B_cD_F() begin Is(R.FrozenB('cD', 'F', 'D,N,N,C'), '/ u v2c / N 2c / N 2c / | 1n1 3n3 4n4'); end;
    [Test] procedure B_cK_S() begin Is(R.FrozenB('cK', 'S', 'D,N,N,C'), '/ u v2c / N 2c / N 2c / | 1n1 3n3 4n4 9c'); end;
    [Test] procedure B_cK_U() begin Is(R.FrozenB('cK', 'U', 'D,N,N,C'), '/ u v2c / gr3 N 3n3 / gr4 Y 4n4 / qc4 cl4 | 1n1 3n3 4n4 9c'); end;
    [Test] procedure B_cK_F() begin Is(R.FrozenB('cK', 'F', 'D,N,N,C'), '/ u v9c / gr9 N 9c / N 9c / qc9 cl9 | 1n1 3n3 4n4 9c'); end;
    [Test] procedure D_cD_S() begin Is(R.FrozenD('cD', 'S', 'D,N,N,C'), '/ u tm2 ERR[TestWrapped:CSideRecordNotFound: The LT FZU Row does not exist. Identification fields and values: No.=''2''] / N 2c / N 2c / | 1n1 2c 3n3 4n4'); end;
    [Test] procedure D_cD_U() begin Is(R.FrozenD('cD', 'U', 'D,N,N,C'), '/ u tm2 ERR[TestWrapped:CSideRecordNotFound: The LT FZU Row does not exist. Identification fields and values: No.=''2''] / N 2c / N 2c / | 1n1 2c 3n3 4n4'); end;
    [Test] procedure D_cD_F() begin Is(R.FrozenD('cD', 'F', 'D,N,N,C'), '/ u v2c / gr3 gr4 gr3 gr1 N 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 3n3 4n4'); end;
    [Test] procedure D_cK_S() begin Is(R.FrozenD('cK', 'S', 'D,N,N,C'), '/ u v2c / N 2c / N 2c / | 1n1 3n3 4n4 9c'); end;
    [Test] procedure D_cK_U() begin Is(R.FrozenD('cK', 'U', 'D,N,N,C'), '/ u v2c / gr3 gr4 gr9 gr3 gr1 N 3n3 / Y 4n4 / gr4 qc4 cl4 | 1n1 3n3 4n4 9c'); end;
    [Test] procedure D_cK_F() begin Is(R.FrozenD('cK', 'F', 'D,N,N,C'), '/ u v9c / gr9 gr4 gr3 gr1 N 9c / N 9c / gr9 qc9 cl9 | 1n1 3n3 4n4 9c'); end;

    [Test] procedure XK_cA_N() begin Is(R.NoInsertX('K', 'cA', 'N,C'), '/ gr1 u 1d / N 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XK_cA_K1() begin Is(R.NoInsertX('K', 'cA', 'K1,C'), '/ gr1 u 1d / Y 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XK_cA_GO() begin Is(R.NoInsertX('K', 'cA', 'GO,C'), '/ gr1 u 1d / 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XK_cA_SF() begin Is(R.NoInsertX('K', 'cA', 'SF,C'), '/ gr1 u 1d / gr3 gr2 gr1 3n3 / gr3 cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XK_cA_C() begin Is(R.NoInsertX('K', 'cA', 'C'), '/ gr1 u 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XK_cM_N() begin Is(R.NoInsertX('K', 'cM', 'N,C'), '/ gr1 u tm1 1d / N 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XK_cM_K1() begin Is(R.NoInsertX('K', 'cM', 'K1,C'), '/ gr1 u tm1 1d / Y 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XK_cM_GO() begin Is(R.NoInsertX('K', 'cM', 'GO,C'), '/ gr1 u tm1 1d / 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XK_cM_SF() begin Is(R.NoInsertX('K', 'cM', 'SF,C'), '/ gr1 u tm1 1d / gr3 gr2 gr1 3n3 / gr3 cl3 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XK_cM_C() begin Is(R.NoInsertX('K', 'cM', 'C'), '/ gr1 u tm1 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cA_N() begin Is(R.NoInsertX('Z', 'cA', 'N,C'), '/ gr1 u 1d / N 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cA_K1() begin Is(R.NoInsertX('Z', 'cA', 'K1,C'), '/ gr1 u 1d / Y 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cA_GO() begin Is(R.NoInsertX('Z', 'cA', 'GO,C'), '/ gr1 u 1d / 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cA_SF() begin Is(R.NoInsertX('Z', 'cA', 'SF,C'), '/ gr1 u 1d / gr3 gr2 gr1 3n3 / gr3 cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cA_C() begin Is(R.NoInsertX('Z', 'cA', 'C'), '/ gr1 u 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cM_N() begin Is(R.NoInsertX('Z', 'cM', 'N,C'), '/ gr1 u tm1 1d / N 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cM_K1() begin Is(R.NoInsertX('Z', 'cM', 'K1,C'), '/ gr1 u tm1 1d / Y 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cM_GO() begin Is(R.NoInsertX('Z', 'cM', 'GO,C'), '/ gr1 u tm1 1d / 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cM_SF() begin Is(R.NoInsertX('Z', 'cM', 'SF,C'), '/ gr1 u tm1 1d / gr3 gr2 gr1 3n3 / gr3 cl3 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure XZ_cM_C() begin Is(R.NoInsertX('Z', 'cM', 'C'), '/ gr1 u tm1 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure YK_cA_N() begin Is(R.NoInsertY('K', 'cA', 'N,C'), '/ gr3 u 3d / Y 2n2 / gr2 cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YK_cA_K1() begin Is(R.NoInsertY('K', 'cA', 'K1,C'), '/ gr3 u 3d / Y 1n1 / gr1 cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YK_cA_GO() begin Is(R.NoInsertY('K', 'cA', 'GO,C'), '/ gr3 u 3d / 3d / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YK_cA_SF() begin Is(R.NoInsertY('K', 'cA', 'SF,C'), '/ gr3 u 3d / gr3 gr2 gr1 3n3 / gr3 cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YK_cA_C() begin Is(R.NoInsertY('K', 'cA', 'C'), '/ gr3 u 3d / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YK_cM_N() begin Is(R.NoInsertY('K', 'cM', 'N,C'), '/ gr3 u tm3 3d / Y 2n2 / gr2 cl2 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YK_cM_K1() begin Is(R.NoInsertY('K', 'cM', 'K1,C'), '/ gr3 u tm3 3d / Y 1n1 / gr1 cl1 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YK_cM_GO() begin Is(R.NoInsertY('K', 'cM', 'GO,C'), '/ gr3 u tm3 3d / 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YK_cM_SF() begin Is(R.NoInsertY('K', 'cM', 'SF,C'), '/ gr3 u tm3 3d / gr3 gr2 gr1 3d / gr3 cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YK_cM_C() begin Is(R.NoInsertY('K', 'cM', 'C'), '/ gr3 u tm3 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YZ_cA_N() begin Is(R.NoInsertY('Z', 'cA', 'N,C'), '/ gr3 u 3d / Y 2n2 / gr2 cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YZ_cA_K1() begin Is(R.NoInsertY('Z', 'cA', 'K1,C'), '/ gr3 u 3d / Y 1n1 / gr1 cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YZ_cA_GO() begin Is(R.NoInsertY('Z', 'cA', 'GO,C'), '/ gr3 u 3d / 3d / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YZ_cA_SF() begin Is(R.NoInsertY('Z', 'cA', 'SF,C'), '/ gr3 u 3d / gr3 gr2 gr1 3n3 / gr3 cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YZ_cA_C() begin Is(R.NoInsertY('Z', 'cA', 'C'), '/ gr3 u 3d / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure YZ_cM_N() begin Is(R.NoInsertY('Z', 'cM', 'N,C'), '/ gr3 u tm3 3d / Y 2n2 / gr2 cl2 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YZ_cM_K1() begin Is(R.NoInsertY('Z', 'cM', 'K1,C'), '/ gr3 u tm3 3d / Y 1n1 / gr1 cl1 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YZ_cM_GO() begin Is(R.NoInsertY('Z', 'cM', 'GO,C'), '/ gr3 u tm3 3d / 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YZ_cM_SF() begin Is(R.NoInsertY('Z', 'cM', 'SF,C'), '/ gr3 u tm3 3d / gr3 gr2 gr1 3d / gr3 cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure YZ_cM_C() begin Is(R.NoInsertY('Z', 'cM', 'C'), '/ gr3 u tm3 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure UK_cA_N() begin Is(R.NoInsertU('K', 'cA', 'N,C'), '/ u 1d / N 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UK_cA_K1() begin Is(R.NoInsertU('K', 'cA', 'K1,C'), '/ u 1d / gr4 gr3 gr2 gr1 Y 1n1 / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UK_cA_GO() begin Is(R.NoInsertU('K', 'cA', 'GO,C'), '/ u 1d / 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UK_cA_SF() begin Is(R.NoInsertU('K', 'cA', 'SF,C'), '/ u 1d / gr3 3n3 / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UK_cA_C() begin Is(R.NoInsertU('K', 'cA', 'C'), '/ u 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cA_N() begin Is(R.NoInsertU('Z', 'cA', 'N,C'), '/ u 1d / N 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cA_K1() begin Is(R.NoInsertU('Z', 'cA', 'K1,C'), '/ u 1d / gr4 gr3 gr2 gr1 Y 1n1 / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cA_GO() begin Is(R.NoInsertU('Z', 'cA', 'GO,C'), '/ u 1d / 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cA_SF() begin Is(R.NoInsertU('Z', 'cA', 'SF,C'), '/ u 1d / gr3 3n3 / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cA_C() begin Is(R.NoInsertU('Z', 'cA', 'C'), '/ u 1d / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WK_cA_N() begin Is(R.NoInsertW('K', 'cA', 'N,C'), '/ u 3d / gr2 Y 2n2 / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WK_cA_K1() begin Is(R.NoInsertW('K', 'cA', 'K1,C'), '/ u 3d / gr4 gr3 gr2 gr1 Y 1n1 / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WK_cA_GO() begin Is(R.NoInsertW('K', 'cA', 'GO,C'), '/ u 3d / 3d / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WK_cA_SF() begin Is(R.NoInsertW('K', 'cA', 'SF,C'), '/ u 3d / gr3 3n3 / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WK_cA_C() begin Is(R.NoInsertW('K', 'cA', 'C'), '/ u 3d / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WZ_cA_N() begin Is(R.NoInsertW('Z', 'cA', 'N,C'), '/ u 3d / gr2 Y 2n2 / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WZ_cA_K1() begin Is(R.NoInsertW('Z', 'cA', 'K1,C'), '/ u 3d / gr4 gr3 gr2 gr1 Y 1n1 / cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WZ_cA_GO() begin Is(R.NoInsertW('Z', 'cA', 'GO,C'), '/ u 3d / 3d / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WZ_cA_SF() begin Is(R.NoInsertW('Z', 'cA', 'SF,C'), '/ u 3d / gr3 3n3 / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure WZ_cA_C() begin Is(R.NoInsertW('Z', 'cA', 'C'), '/ u 3d / cl3 | 1n1 2n2 3n3 4n4'); end;

    [Test] procedure X_cA_N() begin Is(R.NoInsertX('', 'cA', 'N,C'), '/ gr2 u 2d / Y 3n3 / gr3 cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure X_cA_K1() begin Is(R.NoInsertX('', 'cA', 'K1,C'), '/ gr2 u 2d / Y 1n1 / gr1 cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure X_cA_GO() begin Is(R.NoInsertX('', 'cA', 'GO,C'), '/ gr2 u 2d / 2d / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure X_cA_SF() begin Is(R.NoInsertX('', 'cA', 'SF,C'), '/ gr2 u 2d / gr1 gr2 gr3 1n1 / gr1 cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure X_cA_C() begin Is(R.NoInsertX('', 'cA', 'C'), '/ gr2 u 2d / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure X_cM_N() begin Is(R.NoInsertX('', 'cM', 'N,C'), '/ gr2 u tm2 2d / Y 3n3 / gr3 cl3 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure X_cM_K1() begin Is(R.NoInsertX('', 'cM', 'K1,C'), '/ gr2 u tm2 2d / Y 1n1 / gr1 cl1 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure X_cM_GO() begin Is(R.NoInsertX('', 'cM', 'GO,C'), '/ gr2 u tm2 2d / 2d / cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure X_cM_SF() begin Is(R.NoInsertX('', 'cM', 'SF,C'), '/ gr2 u tm2 2d / gr1 gr2 gr3 1n1 / gr1 cl1 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure X_cM_C() begin Is(R.NoInsertX('', 'cM', 'C'), '/ gr2 u tm2 2d / cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure Y_cA_N() begin Is(R.NoInsertY('', 'cA', 'N,C'), '/ gr2 u 2d / Y 3n3 / gr3 cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure Y_cA_K1() begin Is(R.NoInsertY('', 'cA', 'K1,C'), '/ gr2 u 2d / Y 1n1 / gr1 cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure Y_cA_GO() begin Is(R.NoInsertY('', 'cA', 'GO,C'), '/ gr2 u 2d / 2d / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure Y_cA_SF() begin Is(R.NoInsertY('', 'cA', 'SF,C'), '/ gr2 u 2d / gr1 gr2 gr3 1n1 / gr1 cl1 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure Y_cA_C() begin Is(R.NoInsertY('', 'cA', 'C'), '/ gr2 u 2d / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure Y_cM_N() begin Is(R.NoInsertY('', 'cM', 'N,C'), '/ gr2 u tm2 2d / Y 3n3 / gr3 cl3 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure Y_cM_K1() begin Is(R.NoInsertY('', 'cM', 'K1,C'), '/ gr2 u tm2 2d / Y 1n1 / gr1 cl1 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure Y_cM_GO() begin Is(R.NoInsertY('', 'cM', 'GO,C'), '/ gr2 u tm2 2d / 2d / cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure Y_cM_SF() begin Is(R.NoInsertY('', 'cM', 'SF,C'), '/ gr2 u tm2 2d / gr1 gr2 gr3 1n1 / gr1 cl1 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure Y_cM_C() begin Is(R.NoInsertY('', 'cM', 'C'), '/ gr2 u tm2 2d / cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure UK_cM_N() begin Is(R.NoInsertU('K', 'cM', 'N,C'), '/ u tm1 1d / N 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UK_cM_K1() begin Is(R.NoInsertU('K', 'cM', 'K1,C'), '/ u tm1 1d / gr4 gr3 gr2 gr1 Y 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UK_cM_GO() begin Is(R.NoInsertU('K', 'cM', 'GO,C'), '/ u tm1 1d / 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UK_cM_SF() begin Is(R.NoInsertU('K', 'cM', 'SF,C'), '/ u tm1 1d / gr3 3n3 / cl3 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UK_cM_C() begin Is(R.NoInsertU('K', 'cM', 'C'), '/ u tm1 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cM_N() begin Is(R.NoInsertU('Z', 'cM', 'N,C'), '/ u tm1 1d / N 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cM_K1() begin Is(R.NoInsertU('Z', 'cM', 'K1,C'), '/ u tm1 1d / gr4 gr3 gr2 gr1 Y 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cM_GO() begin Is(R.NoInsertU('Z', 'cM', 'GO,C'), '/ u tm1 1d / 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cM_SF() begin Is(R.NoInsertU('Z', 'cM', 'SF,C'), '/ u tm1 1d / gr3 3n3 / cl3 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure UZ_cM_C() begin Is(R.NoInsertU('Z', 'cM', 'C'), '/ u tm1 1d / cl1 | 1d 2n2 3n3 4n4'); end;
    [Test] procedure WK_cM_N() begin Is(R.NoInsertW('K', 'cM', 'N,C'), '/ u tm3 3d / gr2 Y 2n2 / cl2 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WK_cM_K1() begin Is(R.NoInsertW('K', 'cM', 'K1,C'), '/ u tm3 3d / gr4 gr3 gr2 gr1 Y 1n1 / cl1 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WK_cM_GO() begin Is(R.NoInsertW('K', 'cM', 'GO,C'), '/ u tm3 3d / 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WK_cM_SF() begin Is(R.NoInsertW('K', 'cM', 'SF,C'), '/ u tm3 3d / gr3 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WK_cM_C() begin Is(R.NoInsertW('K', 'cM', 'C'), '/ u tm3 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WZ_cM_N() begin Is(R.NoInsertW('Z', 'cM', 'N,C'), '/ u tm3 3d / gr2 Y 2n2 / cl2 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WZ_cM_K1() begin Is(R.NoInsertW('Z', 'cM', 'K1,C'), '/ u tm3 3d / gr4 gr3 gr2 gr1 Y 1n1 / cl1 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WZ_cM_GO() begin Is(R.NoInsertW('Z', 'cM', 'GO,C'), '/ u tm3 3d / 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WZ_cM_SF() begin Is(R.NoInsertW('Z', 'cM', 'SF,C'), '/ u tm3 3d / gr3 3d / cl3 | 1n1 2n2 3d 4n4'); end;
    [Test] procedure WZ_cM_C() begin Is(R.NoInsertW('Z', 'cM', 'C'), '/ u tm3 3d / cl3 | 1n1 2n2 3d 4n4'); end;

    [Test] procedure U_cA_N() begin Is(R.NoInsertU('', 'cA', 'N,C'), '/ u 2d / gr3 Y 3n3 / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure U_cA_NNN() begin Is(R.NoInsertU('', 'cA', 'N,N,D,N,C'), '/ u 2d / gr3 Y 3n3 / gr4 Y 4n4 / u 4d / N 4d / cl4 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure U_cA_C() begin Is(R.NoInsertU('', 'cA', 'C'), '/ u 2d / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure U_cM_N() begin Is(R.NoInsertU('', 'cM', 'N,C'), '/ u tm2 2d / gr3 Y 3n3 / cl3 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure U_cM_NNN() begin Is(R.NoInsertU('', 'cM', 'N,N,D,N,C'), '/ u tm2 2d / gr3 Y 3n3 / gr4 Y 4n4 / u tm4 4d / N 4d / cl4 | 1n1 2d 3n3 4d'); end;
    [Test] procedure U_cM_C() begin Is(R.NoInsertU('', 'cM', 'C'), '/ u tm2 2d / cl2 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure W_cA_N() begin Is(R.NoInsertW('', 'cA', 'N,C'), '/ u 2d / gr3 Y 3n3 / cl3 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure W_cA_NNN() begin Is(R.NoInsertW('', 'cA', 'N,N,D,N,C'), '/ u 2d / gr3 Y 3n3 / gr4 Y 4n4 / u 4d / N 4d / cl4 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure W_cA_C() begin Is(R.NoInsertW('', 'cA', 'C'), '/ u 2d / cl2 | 1n1 2n2 3n3 4n4'); end;
    [Test] procedure W_cM_N() begin Is(R.NoInsertW('', 'cM', 'N,C'), '/ u tm2 2d / gr3 Y 3n3 / cl3 | 1n1 2d 3n3 4n4'); end;
    [Test] procedure W_cM_NNN() begin Is(R.NoInsertW('', 'cM', 'N,N,D,N,C'), '/ u tm2 2d / gr3 Y 3n3 / gr4 Y 4n4 / u tm4 4d / N 4d / cl4 | 1n1 2d 3n3 4d'); end;
    [Test] procedure W_cM_C() begin Is(R.NoInsertW('', 'cM', 'C'), '/ u tm2 2d / cl2 | 1n1 2d 3n3 4n4'); end;
}
