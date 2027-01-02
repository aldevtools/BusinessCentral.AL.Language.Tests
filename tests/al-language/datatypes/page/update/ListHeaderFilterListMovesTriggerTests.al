// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope
// Moves of a List page of 3 rows after an action stored the new line, per set of row triggers of the page. The list is opened,
// a header field filters its rows, the action writes a key into Rec and calls SaveRecord, then the test moves.
// p_<triggers>_3_<place>_<moves>: T0 = none, R = OnAfterGetRecord, C = OnAfterGetCurrRecord, N = OnNewRecord, NR = both
//   OnNewRecord and OnAfterGetRecord (page "NLM P<triggers>"); place of the stored key = Bef (before the rows), Bet (between
//   the first two), Aft (after the rows); moves: P = Previous, N = Next, F = First, L = Last.
// The expected texts are numbered in "NLM Expected"; a test lists one number per step.
// Fixtures: ListHeaderFilterListMovesFixtures.al, ...Pages.al and ...Expected.al.
// Measured on BC 28.5 and 29.0.
// BC versions: 27-29

codeunit 53091 "NLM Row Trigger Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLM Log";
        Expected: Codeunit "NLM Expected";

    local procedure Start()
    begin
        Observer.Discard();
        Log.Seed(3);
    end;

    local procedure Finish(Seen: List of [Text]; Ids: Text)
    begin
        Seen.Add(Log.Take());
        Seen.Add(Log.Stored());
        Expected.Verify(Observer, Seen, Ids);
    end;

    local procedure Shown(No: Text; Note: Text; Kind: Text): Text
    begin
        exit(No + '/' + Note + '/' + Kind + ':' + Log.Take());
    end;

    local procedure T0(Place: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM PT0";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Start();
        P.OpenEdit();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        for I := 1 to StrLen(Moves) do begin
            case Moves[I] of
                'P':
                    Moved := P.Previous();
                'N':
                    Moved := P.Next();
                'F':
                    Moved := P.First();
                'L':
                    Moved := P.Last();
            end;
            Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        end;
        P.Close();
        Finish(Seen, Ids);
    end;

    local procedure R(Place: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM PR";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Start();
        P.OpenEdit();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        for I := 1 to StrLen(Moves) do begin
            case Moves[I] of
                'P':
                    Moved := P.Previous();
                'N':
                    Moved := P.Next();
                'F':
                    Moved := P.First();
                'L':
                    Moved := P.Last();
            end;
            Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        end;
        P.Close();
        Finish(Seen, Ids);
    end;

    local procedure C(Place: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM PC";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Start();
        P.OpenEdit();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        for I := 1 to StrLen(Moves) do begin
            case Moves[I] of
                'P':
                    Moved := P.Previous();
                'N':
                    Moved := P.Next();
                'F':
                    Moved := P.First();
                'L':
                    Moved := P.Last();
            end;
            Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        end;
        P.Close();
        Finish(Seen, Ids);
    end;

    local procedure N(Place: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM PN";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Start();
        P.OpenEdit();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        for I := 1 to StrLen(Moves) do begin
            case Moves[I] of
                'P':
                    Moved := P.Previous();
                'N':
                    Moved := P.Next();
                'F':
                    Moved := P.First();
                'L':
                    Moved := P.Last();
            end;
            Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        end;
        P.Close();
        Finish(Seen, Ids);
    end;

    local procedure NR(Place: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM PNR";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Start();
        P.OpenEdit();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        for I := 1 to StrLen(Moves) do begin
            case Moves[I] of
                'P':
                    Moved := P.Previous();
                'N':
                    Moved := P.Next();
                'F':
                    Moved := P.First();
                'L':
                    Moved := P.Last();
            end;
            Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        end;
        P.Close();
        Finish(Seen, Ids);
    end;

    [Test]
    procedure p_T0_3_Bef_P()
    begin
        T0('Bef', 'P', '25 37 58 8 1 38');
    end;

    [Test]
    procedure p_T0_3_Bef_PNN()
    begin
        T0('Bef', 'PNN', '25 37 58 8 113 81 1 38');
    end;

    [Test]
    procedure p_T0_3_Bef_PPFN()
    begin
        T0('Bef', 'PPFN', '25 37 58 8 13 24 13 1 38');
    end;

    [Test]
    procedure p_T0_3_Bef_PFN()
    begin
        T0('Bef', 'PFN', '25 37 58 8 24 13 1 38');
    end;

    [Test]
    procedure p_T0_3_Bef_PLP()
    begin
        T0('Bef', 'PLP', '25 37 58 8 113 8 1 38');
    end;

    [Test]
    procedure p_T0_3_Bet_P()
    begin
        T0('Bet', 'P', '25 37 59 8 1 39');
    end;

    [Test]
    procedure p_T0_3_Bet_PNN()
    begin
        T0('Bet', 'PNN', '25 37 59 8 114 81 1 39');
    end;

    [Test]
    procedure p_T0_3_Bet_PPFN()
    begin
        T0('Bet', 'PPFN', '25 37 59 8 13 24 13 1 39');
    end;

    [Test]
    procedure p_T0_3_Bet_PFN()
    begin
        T0('Bet', 'PFN', '25 37 59 8 24 13 1 39');
    end;

    [Test]
    procedure p_T0_3_Bet_PLP()
    begin
        T0('Bet', 'PLP', '25 37 59 8 114 8 1 39');
    end;

    [Test]
    procedure p_T0_3_Aft_P()
    begin
        T0('Aft', 'P', '25 37 60 8 1 40');
    end;

    [Test]
    procedure p_T0_3_Aft_PNN()
    begin
        T0('Aft', 'PNN', '25 37 60 8 115 81 1 40');
    end;

    [Test]
    procedure p_T0_3_Aft_PPFN()
    begin
        T0('Aft', 'PPFN', '25 37 60 8 13 24 13 1 40');
    end;

    [Test]
    procedure p_T0_3_Aft_PFN()
    begin
        T0('Aft', 'PFN', '25 37 60 8 24 13 1 40');
    end;

    [Test]
    procedure p_T0_3_Aft_PLP()
    begin
        T0('Aft', 'PLP', '25 37 60 8 115 8 1 40');
    end;

    [Test]
    procedure p_R_3_Bef_P()
    begin
        R('Bef', 'P', '25 41 53 8 50 38');
    end;

    [Test]
    procedure p_R_3_Bef_PNN()
    begin
        R('Bef', 'PNN', '25 41 53 8 113 81 1 38');
    end;

    [Test]
    procedure p_R_3_Bef_PPFN()
    begin
        R('Bef', 'PPFN', '25 41 53 8 13 24 13 51 38');
    end;

    [Test]
    procedure p_R_3_Bef_PFN()
    begin
        R('Bef', 'PFN', '25 41 53 8 24 13 51 38');
    end;

    [Test]
    procedure p_R_3_Bef_PLP()
    begin
        R('Bef', 'PLP', '25 41 53 8 113 8 50 38');
    end;

    [Test]
    procedure p_R_3_Bet_P()
    begin
        R('Bet', 'P', '25 41 54 8 50 39');
    end;

    [Test]
    procedure p_R_3_Bet_PNN()
    begin
        R('Bet', 'PNN', '25 41 54 8 114 81 1 39');
    end;

    [Test]
    procedure p_R_3_Bet_PPFN()
    begin
        R('Bet', 'PPFN', '25 41 54 8 13 24 13 51 39');
    end;

    [Test]
    procedure p_R_3_Bet_PFN()
    begin
        R('Bet', 'PFN', '25 41 54 8 24 13 51 39');
    end;

    [Test]
    procedure p_R_3_Bet_PLP()
    begin
        R('Bet', 'PLP', '25 41 54 8 114 8 50 39');
    end;

    [Test]
    procedure p_R_3_Aft_P()
    begin
        R('Aft', 'P', '25 41 55 8 50 40');
    end;

    [Test]
    procedure p_R_3_Aft_PNN()
    begin
        R('Aft', 'PNN', '25 41 55 8 115 81 1 40');
    end;

    [Test]
    procedure p_R_3_Aft_PPFN()
    begin
        R('Aft', 'PPFN', '25 41 55 8 13 24 13 51 40');
    end;

    [Test]
    procedure p_R_3_Aft_PFN()
    begin
        R('Aft', 'PFN', '25 41 55 8 24 13 51 40');
    end;

    [Test]
    procedure p_R_3_Aft_PLP()
    begin
        R('Aft', 'PLP', '25 41 55 8 115 8 50 40');
    end;

    [Test]
    procedure p_C_3_Bef_P()
    begin
        C('Bef', 'P', '3 42 58 33 1 38');
    end;

    [Test]
    procedure p_C_3_Bef_PNN()
    begin
        C('Bef', 'PNN', '3 42 58 33 175 15 1 38');
    end;

    [Test]
    procedure p_C_3_Bef_PPFN()
    begin
        C('Bef', 'PPFN', '3 42 58 33 72 82 72 1 38');
    end;

    [Test]
    procedure p_C_3_Bef_PFN()
    begin
        C('Bef', 'PFN', '3 42 58 33 82 72 1 38');
    end;

    [Test]
    procedure p_C_3_Bef_PLP()
    begin
        C('Bef', 'PLP', '3 42 58 33 176 33 1 38');
    end;

    [Test]
    procedure p_C_3_Bet_P()
    begin
        C('Bet', 'P', '3 42 59 33 1 39');
    end;

    [Test]
    procedure p_C_3_Bet_PNN()
    begin
        C('Bet', 'PNN', '3 42 59 33 177 15 1 39');
    end;

    [Test]
    procedure p_C_3_Bet_PPFN()
    begin
        C('Bet', 'PPFN', '3 42 59 33 72 82 72 1 39');
    end;

    [Test]
    procedure p_C_3_Bet_PFN()
    begin
        C('Bet', 'PFN', '3 42 59 33 82 72 1 39');
    end;

    [Test]
    procedure p_C_3_Bet_PLP()
    begin
        C('Bet', 'PLP', '3 42 59 33 178 33 1 39');
    end;

    [Test]
    procedure p_C_3_Aft_P()
    begin
        C('Aft', 'P', '3 42 60 33 1 40');
    end;

    [Test]
    procedure p_C_3_Aft_PNN()
    begin
        C('Aft', 'PNN', '3 42 60 33 179 15 1 40');
    end;

    [Test]
    procedure p_C_3_Aft_PPFN()
    begin
        C('Aft', 'PPFN', '3 42 60 33 72 82 72 1 40');
    end;

    [Test]
    procedure p_C_3_Aft_PFN()
    begin
        C('Aft', 'PFN', '3 42 60 33 82 72 1 40');
    end;

    [Test]
    procedure p_C_3_Aft_PLP()
    begin
        C('Aft', 'PLP', '3 42 60 33 180 33 1 40');
    end;

    [Test]
    procedure p_N_3_Bef_P()
    begin
        N('Bef', 'P', '26 43 92 8 1 61');
    end;

    [Test]
    procedure p_N_3_Bef_PNN()
    begin
        N('Bef', 'PNN', '26 43 92 8 139 116 1 61');
    end;

    [Test]
    procedure p_N_3_Bef_PPFN()
    begin
        N('Bef', 'PPFN', '26 43 92 8 13 24 13 1 61');
    end;

    [Test]
    procedure p_N_3_Bef_PFN()
    begin
        N('Bef', 'PFN', '26 43 92 8 24 13 1 61');
    end;

    [Test]
    procedure p_N_3_Bef_PLP()
    begin
        N('Bef', 'PLP', '26 43 92 8 140 8 1 61');
    end;

    [Test]
    procedure p_N_3_Bet_P()
    begin
        N('Bet', 'P', '26 43 93 8 1 19');
    end;

    [Test]
    procedure p_N_3_Bet_PNN()
    begin
        N('Bet', 'PNN', '26 43 93 8 141 116 1 19');
    end;

    [Test]
    procedure p_N_3_Bet_PPFN()
    begin
        N('Bet', 'PPFN', '26 43 93 8 13 24 13 1 19');
    end;

    [Test]
    procedure p_N_3_Bet_PFN()
    begin
        N('Bet', 'PFN', '26 43 93 8 24 13 1 19');
    end;

    [Test]
    procedure p_N_3_Bet_PLP()
    begin
        N('Bet', 'PLP', '26 43 93 8 142 8 1 19');
    end;

    [Test]
    procedure p_N_3_Aft_P()
    begin
        N('Aft', 'P', '26 43 94 8 1 62');
    end;

    [Test]
    procedure p_N_3_Aft_PNN()
    begin
        N('Aft', 'PNN', '26 43 94 8 143 144 1 62');
    end;

    [Test]
    procedure p_N_3_Aft_PPFN()
    begin
        N('Aft', 'PPFN', '26 43 94 8 13 24 13 1 62');
    end;

    [Test]
    procedure p_N_3_Aft_PFN()
    begin
        N('Aft', 'PFN', '26 43 94 8 24 13 1 62');
    end;

    [Test]
    procedure p_N_3_Aft_PLP()
    begin
        N('Aft', 'PLP', '26 43 94 8 145 8 1 62');
    end;

    [Test]
    procedure p_NR_3_Bef_P()
    begin
        NR('Bef', 'P', '26 44 35 8 50 61');
    end;

    [Test]
    procedure p_NR_3_Bef_PNN()
    begin
        NR('Bef', 'PNN', '26 44 35 8 139 116 1 61');
    end;

    [Test]
    procedure p_NR_3_Bef_PPFN()
    begin
        NR('Bef', 'PPFN', '26 44 35 8 13 24 13 51 61');
    end;

    [Test]
    procedure p_NR_3_Bef_PFN()
    begin
        NR('Bef', 'PFN', '26 44 35 8 24 13 51 61');
    end;

    [Test]
    procedure p_NR_3_Bef_PLP()
    begin
        NR('Bef', 'PLP', '26 44 35 8 140 8 50 61');
    end;

    [Test]
    procedure p_NR_3_Bet_P()
    begin
        NR('Bet', 'P', '26 44 10 8 50 19');
    end;

    [Test]
    procedure p_NR_3_Bet_PNN()
    begin
        NR('Bet', 'PNN', '26 44 10 8 141 116 1 19');
    end;

    [Test]
    procedure p_NR_3_Bet_PPFN()
    begin
        NR('Bet', 'PPFN', '26 44 10 8 13 24 13 51 19');
    end;

    [Test]
    procedure p_NR_3_Bet_PFN()
    begin
        NR('Bet', 'PFN', '26 44 10 8 24 13 51 19');
    end;

    [Test]
    procedure p_NR_3_Bet_PLP()
    begin
        NR('Bet', 'PLP', '26 44 10 8 142 8 50 19');
    end;

    [Test]
    procedure p_NR_3_Aft_P()
    begin
        NR('Aft', 'P', '26 44 36 8 50 62');
    end;

    [Test]
    procedure p_NR_3_Aft_PNN()
    begin
        NR('Aft', 'PNN', '26 44 36 8 143 144 1 62');
    end;

    [Test]
    procedure p_NR_3_Aft_PPFN()
    begin
        NR('Aft', 'PPFN', '26 44 36 8 13 24 13 51 62');
    end;

    [Test]
    procedure p_NR_3_Aft_PFN()
    begin
        NR('Aft', 'PFN', '26 44 36 8 24 13 51 62');
    end;

    [Test]
    procedure p_NR_3_Aft_PLP()
    begin
        NR('Aft', 'PLP', '26 44 36 8 145 8 50 62');
    end;
}
