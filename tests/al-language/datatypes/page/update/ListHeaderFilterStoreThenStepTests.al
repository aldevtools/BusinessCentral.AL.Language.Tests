// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// A List page with a header filter is opened with OpenEdit. An action stores the new-row line with CurrPage.SaveRecord
// alone. The test then does a step and moves on the page.
// Test names: <store><rows>_<steps>_<moves>. Store: Z = the action sets the key Z9; K = it keeps the key Y9 of
// OnNewRecord; A = as Z, with a Commit in the action; S = as Z, with the seeded rows committed before the page opens.
// Steps: 0 = none; C = Commit; D0, DT0, M0, MT0, R0 = DeleteAll, DeleteAll(true), ModifyAll, ModifyAll(true),
// RecordRef.DeleteAll that match no row; M = Modify that keeps the row in the view; D = Delete of the middle row; X =
// DeleteAll of the stored row; E = asserterror Error, a rollback. Two steps are written together (DC = D, then C).
// Moves: F First, L Last, N Next, P Previous.
// The expected texts are numbered in "NLS Expected"; "a / b" = a on BC 28, b on BC 27 and 29.
// Fixtures: ListHeaderFilterStoreThenStepFixtures.al and ...Expected.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 53105 "NLS Store Then Step Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "NLS Log";
        Expected: Codeunit "NLS Expected";

    [Test] procedure Z3_0_FNN() begin Cell('Z', 3, '', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_0_LPP() begin Cell('Z', 3, '', 'LPP', '1 2 8 9 10 6 7'); end;
    [Test] procedure Z3_0_NP() begin Cell('Z', 3, '', 'NP', '1 2 11 12 6 7'); end;
    [Test] procedure Z3_0_PPPP() begin Cell('Z', 3, '', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure Z3_C_FNN() begin Cell('Z', 3, 'C', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_C_LPP() begin Cell('Z', 3, 'C', 'LPP', '1 2 8 9 10 6 7'); end;
    [Test] procedure Z3_C_NP() begin Cell('Z', 3, 'C', 'NP', '1 2 11 12 6 7'); end;
    [Test] procedure Z3_C_PPPP() begin Cell('Z', 3, 'C', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure A3_0_FNN() begin Cell('A', 3, '', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure A3_0_LPP() begin Cell('A', 3, '', 'LPP', '1 2 8 9 10 6 7'); end;
    [Test] procedure A3_0_NP() begin Cell('A', 3, '', 'NP', '1 2 11 12 6 7'); end;
    [Test] procedure A3_0_PPPP() begin Cell('A', 3, '', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure Z45_0_FNN() begin Cell('Z', 45, '', 'FNN', '1 2 15 4 5 6 16'); end;
    [Test] procedure Z45_0_LPP() begin Cell('Z', 45, '', 'LPP', '1 2 8 17 18 6 16'); end;
    [Test] procedure Z45_0_NP() begin Cell('Z', 45, '', 'NP', '1 2 11 12 6 16'); end;
    [Test] procedure Z45_0_PPPP() begin Cell('Z', 45, '', 'PPPP', '1 2 17 18 19 20 6 16'); end;
    [Test] procedure Z45_C_FNN() begin Cell('Z', 45, 'C', 'FNN', '1 2 15 4 5 6 16'); end;
    [Test] procedure Z45_C_LPP() begin Cell('Z', 45, 'C', 'LPP', '1 2 8 17 18 6 16'); end;
    [Test] procedure Z45_C_NP() begin Cell('Z', 45, 'C', 'NP', '1 2 11 12 6 16'); end;
    [Test] procedure Z45_C_PPPP() begin Cell('Z', 45, 'C', 'PPPP', '1 2 17 18 19 20 6 16'); end;
    [Test] procedure K3_0_FNN() begin Cell('K', 3, '', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure K3_0_LPP() begin Cell('K', 3, '', 'LPP', '21 22 24 9 10 6 23'); end;
    [Test] procedure K3_0_NP() begin Cell('K', 3, '', 'NP', '21 22 11 25 6 23'); end;
    [Test] procedure K3_0_PPPP() begin Cell('K', 3, '', 'PPPP', '21 22 9 10 13 14 6 23'); end;
    [Test] procedure K3_C_FNN() begin Cell('K', 3, 'C', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure K3_C_LPP() begin Cell('K', 3, 'C', 'LPP', '21 22 24 9 10 6 23'); end;
    [Test] procedure K3_C_NP() begin Cell('K', 3, 'C', 'NP', '21 22 11 25 6 23'); end;
    [Test] procedure K3_C_PPPP() begin Cell('K', 3, 'C', 'PPPP', '21 22 9 10 13 14 6 23'); end;
    [Test] procedure Z3_D0_FNN() begin Cell('Z', 3, 'D0', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_D0_LPP() begin Cell('Z', 3, 'D0', 'LPP', '1 2 8 9 10 6 7'); end;
    [Test] procedure Z3_D0_NP() begin Cell('Z', 3, 'D0', 'NP', '1 2 11 12 6 7'); end;
    [Test] procedure Z3_D0_PPPP() begin Cell('Z', 3, 'D0', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure Z3_M0_FNN() begin Cell('Z', 3, 'M0', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_M0_LPP() begin Cell('Z', 3, 'M0', 'LPP', '1 2 8 9 10 6 7'); end;
    [Test] procedure Z3_M0_NP() begin Cell('Z', 3, 'M0', 'NP', '1 2 11 12 6 7'); end;
    [Test] procedure Z3_M0_PPPP() begin Cell('Z', 3, 'M0', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure Z3_DT0_FNN() begin Cell('Z', 3, 'DT0', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_DT0_PPPP() begin Cell('Z', 3, 'DT0', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure Z3_MT0_FNN() begin Cell('Z', 3, 'MT0', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_MT0_PPPP() begin Cell('Z', 3, 'MT0', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure Z3_R0_FNN() begin Cell('Z', 3, 'R0', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_R0_PPPP() begin Cell('Z', 3, 'R0', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure Z3_D0C_FNN() begin Cell('Z', 3, 'D0,C', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure K3_D0_FNN() begin Cell('K', 3, 'D0', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure K3_M0_FNN() begin Cell('K', 3, 'M0', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure Z3_M_FNN() begin Cell('Z', 3, 'M', 'FNN', '1 2 3 26 5 6 7'); end;
    [Test] procedure Z3_M_LPP() begin Cell('Z', 3, 'M', 'LPP', '1 2 8 9 27 6 7'); end;
    [Test] procedure Z3_M_PPPP() begin Cell('Z', 3, 'M', 'PPPP', '1 2 9 27 13 14 6 7'); end;
    [Test] procedure Z3_MC_FNN() begin Cell('Z', 3, 'M,C', 'FNN', '1 2 3 26 5 6 7'); end;
    [Test] procedure Z3_MC_LPP() begin Cell('Z', 3, 'M,C', 'LPP', '1 2 8 9 27 6 7'); end;
    [Test] procedure Z3_MC_NP() begin Cell('Z', 3, 'M,C', 'NP', '1 2 11 12 6 7'); end;
    [Test] procedure Z3_MC_PPPP() begin Cell('Z', 3, 'M,C', 'PPPP', '1 2 9 27 13 14 6 7'); end;
    [Test] procedure Z3_CM_FNN() begin Cell('Z', 3, 'C,M', 'FNN', '1 2 3 26 5 6 7'); end;
    [Test] procedure Z3_CM_PPPP() begin Cell('Z', 3, 'C,M', 'PPPP', '1 2 9 27 13 14 6 7'); end;
    [Test] procedure Z3_D_FNN() begin Cell('Z', 3, 'D', 'FNN', '1 2 3 28 5 6 29 / 1 2 3 30 5 6 29'); end;
    [Test] procedure Z3_D_LPP() begin Cell('Z', 3, 'D', 'LPP', '1 2 8 9 31 6 29 / 1 2 8 9 32 6 29'); end;
    [Test] procedure Z3_D_PPPP() begin Cell('Z', 3, 'D', 'PPPP', '1 2 9 31 14 14 6 29 / 1 2 9 32 13 14 6 29'); end;
    [Test] procedure Z3_DC_FNN() begin Cell('Z', 3, 'D,C', 'FNN', '1 2 3 28 5 6 29 / 1 2 3 30 5 6 29'); end;
    [Test] procedure Z3_DC_LPP() begin Cell('Z', 3, 'D,C', 'LPP', '1 2 8 9 31 6 29 / 1 2 8 9 32 6 29'); end;
    [Test] procedure Z3_DC_NP() begin Cell('Z', 3, 'D,C', 'NP', '1 2 11 12 6 29'); end;
    [Test] procedure Z3_DC_PPPP() begin Cell('Z', 3, 'D,C', 'PPPP', '1 2 9 31 14 14 6 29 / 1 2 9 32 13 14 6 29'); end;
    [Test] procedure Z3_CD_FNN() begin Cell('Z', 3, 'C,D', 'FNN', '1 2 3 28 5 6 29 / 1 2 3 30 5 6 29'); end;
    [Test] procedure Z3_CD_PPPP() begin Cell('Z', 3, 'C,D', 'PPPP', '1 2 9 31 14 14 6 29 / 1 2 9 32 13 14 6 29'); end;
    [Test] procedure Z3_X_FNN() begin Cell('Z', 3, 'X', 'FNN', '1 2 3 4 5 6 33'); end;
    [Test] procedure Z3_XC_FNN() begin Cell('Z', 3, 'X,C', 'FNN', '1 2 3 4 5 6 33'); end;
    [Test] procedure Z3_CX_FNN() begin Cell('Z', 3, 'C,X', 'FNN', '1 2 3 4 5 6 33'); end;
    [Test] procedure Z3_CE_FNN() begin Cell('Z', 3, 'C,E', 'FNN', '1 2 3 4 5 6 7'); end;
    [Test] procedure Z3_CE_PPPP() begin Cell('Z', 3, 'C,E', 'PPPP', '1 2 9 10 13 14 6 7'); end;
    [Test] procedure K3_CE_FNN() begin Cell('K', 3, 'C,E', 'FNN', '21 22 3 4 5 6 23'); end;
    [Test] procedure S3_E_FNN() begin Cell('S', 3, 'E', 'FNN', '1 2 3 4 5 6 33'); end;
    [Test] procedure S3_E_PPPP() begin Cell('S', 3, 'E', 'PPPP', '1 2 9 10 13 14 6 33'); end;
    [Test] procedure K122_0_FNN() begin Cell('K', 122, '', 'FNN', '21 22 34 4 5 6 35'); end;
    [Test] procedure K122_C_FNN() begin Cell('K', 122, 'C', 'FNN', '21 22 34 4 5 6 35'); end;
    [Test] procedure Z122_0_FNN() begin Cell('Z', 122, '', 'FNN', '1 2 34 4 5 6 36'); end;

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
            Insert('K' + CopyStr(Format(1000 + I, 0, 9), 2));
        if Store = 'S' then
            Commit();
        P.OpenEdit();
        P.BatchCtl.SetValue(1);
        Log.Take();
        case Store of
            'K':
                P.KeepKey.Invoke();
            'A':
                P.NewKeyCommit.Invoke();
            else
                P.NewKey.Invoke();
        end;
        Seen := 'store=' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(',') do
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
            'C':
                Commit();
            'D0':
                begin
                    Row.SetRange("No.", 'NONE');
                    Row.DeleteAll();
                end;
            'DT0':
                begin
                    Row.SetRange("No.", 'NONE');
                    Row.DeleteAll(true);
                end;
            'M0':
                begin
                    Row.SetRange("No.", 'NONE');
                    Row.ModifyAll(Note, 'm');
                end;
            'MT0':
                begin
                    Row.SetRange("No.", 'NONE');
                    Row.ModifyAll(Note, 'm', true);
                end;
            'R0':
                begin
                    Ref.Open(Database::"NLS Row");
                    Ref.Field(1).SetRange('NONE');
                    Ref.DeleteAll();
                end;
            'M':
                begin
                    Row.Get('K002');
                    Row.Note := 'm';
                    Row.Modify();
                end;
            'D':
                begin
                    Row.Get('K002');
                    Row.Delete();
                end;
            'X':
                begin
                    Row.SetRange("No.", 'Z9');
                    Row.DeleteAll();
                end;
            'E':
                asserterror Error('stop');
        end;
    end;

    local procedure Insert(No: Text)
    var
        Row: Record "NLS Row";
    begin
        Row."No." := CopyStr(No, 1, 20);
        Row.Batch := 1;
        Row.Insert();
    end;
}
