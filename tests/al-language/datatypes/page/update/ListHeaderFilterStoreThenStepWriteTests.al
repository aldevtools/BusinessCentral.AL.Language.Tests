// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// The same page and shape as ListHeaderFilterStoreThenStepTests.al, with writes that add, remove or change rows between
// the store and the moves.
// Test names: <store><rows>_<steps>_<moves>. Store: Z = the action sets the key Z9; K = it keeps the key Y9 of
// OnNewRecord; KS = K with the seeded rows committed before the page opens; KO = K with a row K0015 outside the view.
// Steps: IA, IB, IX, IZ, IO = Insert above the held rows, between them, below them, below the stored row, outside the
// view; RN = Rename; D, DF, DL = Delete of the middle, first, last row; MO = Modify that takes a row out of the view; MI
// = one that brings a row in; DAH, MAH = DeleteAll, ModifyAll of a row the page holds; RI, RM = Insert, Modify through a
// RecordRef; DO, DAO = Delete, DeleteAll of the row outside the view; E = asserterror Error, a rollback; C = Commit; M =
// Modify that keeps the row in the view; 2 = the action again. Steps are written together (CIE = C, IZ, E; CME = C, M, E).
// Moves: F First, L Last, N Next, P Previous.
// The expected texts are numbered in "NLS Expected"; "a / b" = a on BC 28, b on BC 27 and 29.
// Fixtures: ListHeaderFilterStoreThenStepFixtures.al and ...Expected.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 53106 "NLS Store Then Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "NLS Log";
        Expected: Codeunit "NLS Expected";

    [Test] procedure K3_IA_FNN() begin Cell('K', 3, 'IA', 'FNN', '21 22 3 4 5 6 37'); end;
    [Test] procedure K3_IA_LPP() begin Cell('K', 3, 'IA', 'LPP', '21 22 24 9 10 6 37'); end;
    [Test] procedure K3_IA_NP() begin Cell('K', 3, 'IA', 'NP', '21 22 11 25 6 37'); end;
    [Test] procedure K3_IA_PPPP() begin Cell('K', 3, 'IA', 'PPPP', '21 22 9 10 13 14 6 37'); end;
    [Test] procedure K3_IB_FNN() begin Cell('K', 3, 'IB', 'FNN', '21 22 3 4 5 6 37'); end;
    [Test] procedure K3_IB_LPP() begin Cell('K', 3, 'IB', 'LPP', '21 22 24 9 10 6 37'); end;
    [Test] procedure K3_IB_NP() begin Cell('K', 3, 'IB', 'NP', '21 22 11 25 6 37'); end;
    [Test] procedure K3_IB_PPPP() begin Cell('K', 3, 'IB', 'PPPP', '21 22 9 10 13 14 6 37'); end;
    [Test] procedure K3_IX_FNN() begin Cell('K', 3, 'IX', 'FNN', '21 22 3 4 5 6 37'); end;
    [Test] procedure K3_IX_LPP() begin Cell('K', 3, 'IX', 'LPP', '21 22 24 9 10 6 37'); end;
    [Test] procedure K3_IX_NP() begin Cell('K', 3, 'IX', 'NP', '21 22 11 25 6 37'); end;
    [Test] procedure K3_IX_PPPP() begin Cell('K', 3, 'IX', 'PPPP', '21 22 9 10 13 14 6 37'); end;
    [Test] procedure K3_IZ_FNN() begin Cell('K', 3, 'IZ', 'FNN', '21 22 3 4 5 6 38'); end;
    [Test] procedure K3_IZ_LPP() begin Cell('K', 3, 'IZ', 'LPP', '21 22 24 9 10 6 38'); end;
    [Test] procedure K3_IZ_NP() begin Cell('K', 3, 'IZ', 'NP', '21 22 11 25 6 38'); end;
    [Test] procedure K3_IZ_PPPP() begin Cell('K', 3, 'IZ', 'PPPP', '21 22 9 10 13 14 6 38'); end;
    [Test] procedure K3_IO_FNN() begin Cell('K', 3, 'IO', 'FNN', '21 22 3 4 5 6 37'); end;
    [Test] procedure K3_IO_LPP() begin Cell('K', 3, 'IO', 'LPP', '21 22 24 9 10 6 37'); end;
    [Test] procedure K3_IO_NP() begin Cell('K', 3, 'IO', 'NP', '21 22 11 25 6 37'); end;
    [Test] procedure K3_IO_PPPP() begin Cell('K', 3, 'IO', 'PPPP', '21 22 9 10 13 14 6 37'); end;
    [Test] procedure K3_IBC_FNN() begin Cell('K', 3, 'IB,C', 'FNN', '21 22 3 4 5 6 37'); end;
    [Test] procedure K3_IBC_LPP() begin Cell('K', 3, 'IB,C', 'LPP', '21 22 24 9 10 6 37'); end;
    [Test] procedure Z3_IA_FNN() begin Cell('Z', 3, 'IA', 'FNN', '1 2 3 4 5 6 39'); end;
    [Test] procedure Z3_IA_LPP() begin Cell('Z', 3, 'IA', 'LPP', '1 2 8 9 10 6 39'); end;
    [Test] procedure Z3_IA_NP() begin Cell('Z', 3, 'IA', 'NP', '1 2 11 12 6 39'); end;
    [Test] procedure Z3_IA_PPPP() begin Cell('Z', 3, 'IA', 'PPPP', '1 2 9 10 13 14 6 39'); end;
    [Test] procedure Z3_IB_FNN() begin Cell('Z', 3, 'IB', 'FNN', '1 2 3 4 5 6 39'); end;
    [Test] procedure Z3_IB_LPP() begin Cell('Z', 3, 'IB', 'LPP', '1 2 8 9 10 6 39'); end;
    [Test] procedure Z3_IB_NP() begin Cell('Z', 3, 'IB', 'NP', '1 2 11 12 6 39'); end;
    [Test] procedure Z3_IB_PPPP() begin Cell('Z', 3, 'IB', 'PPPP', '1 2 9 10 13 14 6 39'); end;
    [Test] procedure Z3_IX_FNN() begin Cell('Z', 3, 'IX', 'FNN', '1 2 3 4 5 6 39'); end;
    [Test] procedure Z3_IX_LPP() begin Cell('Z', 3, 'IX', 'LPP', '1 2 8 9 10 6 39'); end;
    [Test] procedure Z3_IX_NP() begin Cell('Z', 3, 'IX', 'NP', '1 2 11 12 6 39'); end;
    [Test] procedure Z3_IX_PPPP() begin Cell('Z', 3, 'IX', 'PPPP', '1 2 9 10 13 14 6 39'); end;
    [Test] procedure Z3_IZ_FNN() begin Cell('Z', 3, 'IZ', 'FNN', '1 2 3 4 5 6 38'); end;
    [Test] procedure Z3_IZ_LPP() begin Cell('Z', 3, 'IZ', 'LPP', '1 2 8 9 10 6 38'); end;
    [Test] procedure Z3_IZ_NP() begin Cell('Z', 3, 'IZ', 'NP', '1 2 11 12 6 38'); end;
    [Test] procedure Z3_IZ_PPPP() begin Cell('Z', 3, 'IZ', 'PPPP', '1 2 9 10 13 14 6 38'); end;
    [Test] procedure Z3_IO_FNN() begin Cell('Z', 3, 'IO', 'FNN', '1 2 3 4 5 6 39'); end;
    [Test] procedure Z3_IO_LPP() begin Cell('Z', 3, 'IO', 'LPP', '1 2 8 9 10 6 39'); end;
    [Test] procedure Z3_IO_NP() begin Cell('Z', 3, 'IO', 'NP', '1 2 11 12 6 39'); end;
    [Test] procedure Z3_IO_PPPP() begin Cell('Z', 3, 'IO', 'PPPP', '1 2 9 10 13 14 6 39'); end;
    [Test] procedure Z3_IBC_FNN() begin Cell('Z', 3, 'IB,C', 'FNN', '1 2 3 4 5 6 39'); end;
    [Test] procedure Z3_IBC_LPP() begin Cell('Z', 3, 'IB,C', 'LPP', '1 2 8 9 10 6 39'); end;
    [Test] procedure K3_RN_FNN() begin Cell('K', 3, 'RN', 'FNN', '21 22 3 28 5 6 23 / 21 22 3 40 41 6 23'); end;
    [Test] procedure K3_RN_LPP() begin Cell('K', 3, 'RN', 'LPP', '21 22 24 9 31 6 23 / 21 22 24 9 42 6 23'); end;
    [Test] procedure K3_RN_NP() begin Cell('K', 3, 'RN', 'NP', '21 22 11 25 6 23'); end;
    [Test] procedure K3_RN_PPPP() begin Cell('K', 3, 'RN', 'PPPP', '21 22 9 31 14 14 6 23 / 21 22 9 42 43 13 6 23'); end;
    [Test] procedure K3_D_FNN() begin Cell('K', 3, 'D', 'FNN', '21 22 3 28 5 6 44 / 21 22 3 30 5 6 44'); end;
    [Test] procedure K3_D_LPP() begin Cell('K', 3, 'D', 'LPP', '21 22 24 9 31 6 44 / 21 22 24 9 32 6 44'); end;
    [Test] procedure K3_D_NP() begin Cell('K', 3, 'D', 'NP', '21 22 11 25 6 44'); end;
    [Test] procedure K3_D_PPPP() begin Cell('K', 3, 'D', 'PPPP', '21 22 9 31 14 14 6 44 / 21 22 9 32 13 14 6 44'); end;
    [Test] procedure K3_DC_FNN() begin Cell('K', 3, 'D,C', 'FNN', '21 22 3 28 5 6 44 / 21 22 3 30 5 6 44'); end;
    [Test] procedure K3_DF_FNN() begin Cell('K', 3, 'DF', 'FNN', '21 22 45 5 46 6 44 / 21 22 47 11 48 6 44'); end;
    [Test] procedure K3_DF_LPP() begin Cell('K', 3, 'DF', 'LPP', '21 22 24 9 10 6 44'); end;
    [Test] procedure K3_DF_PPPP() begin Cell('K', 3, 'DF', 'PPPP', '21 22 9 10 49 50 6 44 / 21 22 9 10 51 50 6 44'); end;
    [Test] procedure K3_DL_FNN() begin Cell('K', 3, 'DL', 'FNN', '21 22 3 4 52 6 44 / 21 22 3 4 53 6 44'); end;
    [Test] procedure K3_DL_LPP() begin Cell('K', 3, 'DL', 'LPP', '21 22 24 54 13 6 44 / 21 22 24 55 10 6 44'); end;
    [Test] procedure K3_DL_NP() begin Cell('K', 3, 'DL', 'NP', '21 22 11 25 6 44'); end;
    [Test] procedure K3_DL_PPPP() begin Cell('K', 3, 'DL', 'PPPP', '21 22 54 13 14 14 6 44 / 21 22 55 10 13 14 6 44'); end;
    [Test] procedure K3_MO_FNN() begin Cell('K', 3, 'MO', 'FNN', '21 22 3 56 5 6 23 / 21 22 3 57 46 6 23'); end;
    [Test] procedure K3_MO_LPP() begin Cell('K', 3, 'MO', 'LPP', '21 22 24 9 58 6 23 / 21 22 24 9 59 6 23'); end;
    [Test] procedure K3_MO_PPPP() begin Cell('K', 3, 'MO', 'PPPP', '21 22 9 58 14 14 6 23 / 21 22 9 59 13 14 6 23'); end;
    [Test] procedure K3_DAH_FNN() begin Cell('K', 3, 'DAH', 'FNN', '21 22 3 28 5 6 44 / 21 22 3 30 5 6 44'); end;
    [Test] procedure K3_DAH_LPP() begin Cell('K', 3, 'DAH', 'LPP', '21 22 24 9 31 6 44 / 21 22 24 9 32 6 44'); end;
    [Test] procedure K3_DAH_PPPP() begin Cell('K', 3, 'DAH', 'PPPP', '21 22 9 31 14 14 6 44 / 21 22 9 32 13 14 6 44'); end;
    [Test] procedure K3_MAH_FNN() begin Cell('K', 3, 'MAH', 'FNN', '21 22 3 26 5 6 23'); end;
    [Test] procedure K3_MAH_LPP() begin Cell('K', 3, 'MAH', 'LPP', '21 22 24 9 27 6 23'); end;
    [Test] procedure K3_MAH_PPPP() begin Cell('K', 3, 'MAH', 'PPPP', '21 22 9 27 13 14 6 23'); end;
    [Test] procedure K3_RI_FNN() begin Cell('K', 3, 'RI', 'FNN', '21 22 3 4 5 6 37'); end;
    [Test] procedure K3_RI_LPP() begin Cell('K', 3, 'RI', 'LPP', '21 22 24 9 10 6 37'); end;
    [Test] procedure K3_RM_FNN() begin Cell('K', 3, 'RM', 'FNN', '21 22 3 26 5 6 23'); end;
    [Test] procedure K3_RM_LPP() begin Cell('K', 3, 'RM', 'LPP', '21 22 24 9 27 6 23'); end;
    [Test] procedure K3_RM_NP() begin Cell('K', 3, 'RM', 'NP', '21 22 11 25 6 23'); end;
    [Test] procedure K3_RM_PPPP() begin Cell('K', 3, 'RM', 'PPPP', '21 22 9 27 13 14 6 23'); end;
    [Test] procedure K3_2_FNN() begin Cell('K', 3, '2', 'FNN', '21 60 3 4 5 6 23'); end;
    [Test] procedure K3_2_LPP() begin Cell('K', 3, '2', 'LPP', '21 60 24 9 10 6 23'); end;
    [Test] procedure K3_2_NP() begin Cell('K', 3, '2', 'NP', '21 60 11 25 6 23'); end;
    [Test] procedure K3_2_PPPP() begin Cell('K', 3, '2', 'PPPP', '21 60 9 10 13 14 6 23'); end;
    [Test] procedure K3_CME_FNN() begin Cell('K', 3, 'C,M,E', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure K3_CME_LPP() begin Cell('K', 3, 'C,M,E', 'LPP', '21 22 24 9 10 6 23'); end;
    [Test] procedure K3_CIE_FNN() begin Cell('K', 3, 'C,IZ,E', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure K3_CIE_LPP() begin Cell('K', 3, 'C,IZ,E', 'LPP', '21 22 24 9 10 6 23'); end;
    [Test] procedure Z3_CME_FNN() begin Cell('Z', 3, 'C,M,E', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_CIE_FNN() begin Cell('Z', 3, 'C,IZ,E', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure KS3_E_FNN() begin Cell('KS', 3, 'E', 'FNN', '21 22 3 4 5 6 33'); end;
    [Test] procedure KS3_E_LPP() begin Cell('KS', 3, 'E', 'LPP', '21 22 61 10 13 6 33 / 21 22 62 10 13 6 33'); end;
    [Test] procedure KS3_E_NP() begin Cell('KS', 3, 'E', 'NP', '21 22 11 9 6 33 / 21 22 11 63 6 33'); end;
    [Test] procedure KS3_E_PPPP() begin Cell('KS', 3, 'E', 'PPPP', '21 22 9 10 13 14 6 33'); end;
    [Test] procedure KO3_MI_FNN() begin Cell('KO', 3, 'MI', 'FNN', '21 22 3 4 5 6 37'); end;
    [Test] procedure KO3_MI_LPP() begin Cell('KO', 3, 'MI', 'LPP', '21 22 24 9 10 6 37'); end;
    [Test] procedure KO3_DO_FNN() begin Cell('KO', 3, 'DO', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure KO3_DO_LPP() begin Cell('KO', 3, 'DO', 'LPP', '21 22 24 9 10 6 23'); end;
    [Test] procedure KO3_DAO_FNN() begin Cell('KO', 3, 'DAO', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure KO3_DAO_LPP() begin Cell('KO', 3, 'DAO', 'LPP', '21 22 24 9 10 6 23'); end;

    local procedure Cell(Store: Text; Count: Integer; Steps: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLS List";
        Row: Record "NLS Row";
        Seen: Text;
        Step: Text;
        Moved: Boolean;
        I: Integer;
    begin
        Log.Start();
        Row.DeleteAll();
        for I := 1 to Count do
            Insert('K' + CopyStr(Format(1000 + I, 0, 9), 2), 1);
        if Store = 'KO' then
            Insert('K0015', 2);
        if Store = 'KS' then
            Commit();
        P.OpenEdit();
        P.BatchCtl.SetValue(1);
        Log.Take();
        if Store = 'Z' then
            P.NewKey.Invoke()
        else
            P.KeepKey.Invoke();
        Seen := 'store=' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(',') do
            if Step = '2' then
                P.KeepKey.Invoke()
            else
                After(Step);
        Seen += '|after=' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        for I := 1 to StrLen(Moves) do begin
            case CopyStr(Moves, I, 1) of
                'F':
                    Moved := P.First();
                'L':
                    Moved := P.Last();
                'N':
                    Moved := P.Next();
                'P':
                    Moved := P.Previous();
            end;
            Seen += '|' + CopyStr(Moves, I, 1) + '=' + Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        end;
        P.Close();
        Seen += '|close=' + Log.Take() + '|db=' + Format(Row.Count());
        if Row.FindLast() then
            Seen += ',' + Row."No.";
        Assert.AreEqual(Expected.Text(Ids), Seen, 'what the page showed');
    end;

    local procedure After(Step: Text)
    var
        Row: Record "NLS Row";
        Ref: RecordRef;
    begin
        case Step of
            'RN':
                begin
                    Row.Get('K002');
                    Row.Rename('K0025');
                end;
            'D':
                begin
                    Row.Get('K002');
                    Row.Delete();
                end;
            'DF':
                begin
                    Row.Get('K001');
                    Row.Delete();
                end;
            'DL':
                begin
                    Row.Get('K003');
                    Row.Delete();
                end;
            'DO':
                begin
                    Row.Get('K0015');
                    Row.Delete();
                end;
            'M':
                begin
                    Row.Get('K002');
                    Row.Note := 'm';
                    Row.Modify();
                end;
            'MO':
                begin
                    Row.Get('K002');
                    Row.Batch := 2;
                    Row.Modify();
                end;
            'MI':
                begin
                    Row.Get('K0015');
                    Row.Batch := 1;
                    Row.Modify();
                end;
            'DAH':
                begin
                    Row.SetRange("No.", 'K002');
                    Row.DeleteAll();
                end;
            'DAO':
                begin
                    Row.SetRange("No.", 'K0015');
                    Row.DeleteAll();
                end;
            'MAH':
                begin
                    Row.SetRange("No.", 'K002');
                    Row.ModifyAll(Note, 'm');
                end;
            'RI':
                begin
                    Ref.Open(Database::"NLS Row");
                    Ref.Field(1).Value := 'K0015';
                    Ref.Field(2).Value := 1;
                    Ref.Insert();
                end;
            'RM':
                begin
                    Row.Get('K002');
                    Ref.GetTable(Row);
                    Ref.Field(3).Value := 'm';
                    Ref.Modify();
                end;
            'E':
                asserterror Error('stop');
            'IA':
                Insert('A0', 1);
            'IB':
                Insert('K0015', 1);
            'IX':
                Insert('X5', 1);
            'IZ':
                Insert('Z99', 1);
            'IO':
                Insert('K0015', 2);
            'C':
                Commit();
        end;
    end;

    local procedure Insert(No: Text; Batch: Integer)
    var
        Row: Record "NLS Row";
    begin
        Row."No." := CopyStr(No, 1, 20);
        Row.Batch := Batch;
        Row.Insert();
    end;
}
