// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope
// The same cells as ListHeaderFilterListMovesViewFilterTests.al on page "NLM QNRC", which has an OnNewRecord trigger:
// q_NRC_<rows>_<filter><change>_<moves>. Filter: R2 = Rank 2, R12 = 1..2, R23 = 2..3, R0 = 0, R02 = 0..2, R9 = 2..29 (30
// and 45 rows; at 45 rows the test calls New() before the action). Change: N = none, S = modify a row that stays in the
// filter, D = modify a row the filter takes out, B = modify that row so that it comes into the filter. Moves: Read = no
// move, the controls are read again; P, N, F, L = Previous, Next, First, Last.
// The expected texts are numbered in "NLM Expected"; a test lists one number per step, "a / b" = BC 28 / BC 29.
// Fixtures: ListHeaderFilterListMovesFixtures.al, ...Pages.al and ...Expected.al.
// Measured on BC 28.5 and 29.0.
// BC versions: 27-29

codeunit 53065 "NLM New Record Run"
{
    var
        Log: Codeunit "NLM Log";
        Expected: Codeunit "NLM Expected";

    local procedure Shown(var P: TestPage "NLM QNRC"): Text
    begin
        exit(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
    end;

    local procedure ChangeRow(RowNo: Code[20]; NewRank: Integer)
    var
        Row: Record "NLM Row";
    begin
        Row.Get(RowNo);
        Row.Note := 'm';
        if NewRank < 0 then
            Row.Kind := 9
        else
            Row.Rank := NewRank;
        Row.Modify();
    end;

    procedure Run(var Observer: Codeunit "Probe Observer"; Rows: Integer; Filter: Text; Change: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM QNRC";
        Seen: List of [Text];
        Stays: Code[20];
        Gone: Code[20];
        Back: Integer;
        Moved: Boolean;
        I: Integer;
    begin
        Observer.Discard();
        Log.Seed(Rows);
        P.OpenEdit();
        Seen.Add(Shown(P));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P));
        if Rows > 40 then begin
            P.New();
            Seen.Add(Shown(P));
        end;
        Stays := 'K002';
        Gone := 'K001';
        Back := 2;
        case Filter of
            'R2':
                P.AR2.Invoke();
            'R12':
                begin
                    P.AR12.Invoke();
                    Gone := 'K003';
                end;
            'R23':
                P.AR23.Invoke();
            'R0':
                begin
                    P.AR0.Invoke();
                    Stays := 'K001A';
                    Gone := 'K002';
                    Back := 0;
                end;
            'R02':
                begin
                    P.AR02.Invoke();
                    Gone := 'K003';
                end;
            'R9':
                P.AR9.Invoke();
        end;
        Seen.Add(Shown(P));
        case Change of
            'S':
                ChangeRow(Stays, -1);
            'D':
                ChangeRow(Gone, -1);
            'B':
                ChangeRow(Gone, Back);
        end;
        if Moves = 'Read' then
            Seen.Add(Shown(P))
        else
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
                Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P));
            end;
        P.Close();
        Seen.Add(Log.Take());
        Seen.Add(Log.Stored());
        Expected.Verify(Observer, Seen, Ids);
    end;
}

codeunit 53093 "NLM New Record Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "NLM New Record Run";

    local procedure Run(Filter: Text; Change: Text; Moves: Text; Ids: Text)
    begin
        Runner.Run(Observer, 3, Filter, Change, Moves, Ids);
    end;

    [Test] procedure q_NRC_3_R2N_Read() begin Run('R2', 'N', 'Read', '2 4 6 28 1 19'); end;
    [Test] procedure q_NRC_3_R2N_FNN() begin Run('R2', 'N', 'FNN', '2 4 6 106 29 27 1 19 / 2 4 6 106 27 22 1 19'); end;
    [Test] procedure q_NRC_3_R2N_NP() begin Run('R2', 'N', 'NP', '2 4 6 22 29 1 19'); end;
    [Test] procedure q_NRC_3_R2N_PN() begin Run('R2', 'N', 'PN', '2 4 6 29 27 1 19'); end;
    [Test] procedure q_NRC_3_R2N_LP() begin Run('R2', 'N', 'LP', '2 4 6 124 106 1 19 / 2 4 6 124 97 1 19'); end;
    [Test] procedure q_NRC_3_R2S_Read() begin Run('R2', 'S', 'Read', '2 4 6 28 1 21'); end;
    [Test] procedure q_NRC_3_R2S_FNN() begin Run('R2', 'S', 'FNN', '2 4 6 78 32 27 1 21 / 2 4 6 78 27 22 1 21'); end;
    [Test] procedure q_NRC_3_R2S_NP() begin Run('R2', 'S', 'NP', '2 4 6 22 32 1 21'); end;
    [Test] procedure q_NRC_3_R2S_PN() begin Run('R2', 'S', 'PN', '2 4 6 32 27 1 21'); end;
    [Test] procedure q_NRC_3_R2S_LP() begin Run('R2', 'S', 'LP', '2 4 6 126 78 1 21 / 2 4 6 126 151 1 21'); end;
    [Test] procedure q_NRC_3_R2D_Read() begin Run('R2', 'D', 'Read', '2 4 6 28 1 47'); end;
    [Test] procedure q_NRC_3_R2D_FNN() begin Run('R2', 'D', 'FNN', '2 4 6 107 29 27 1 47 / 2 4 6 107 27 22 1 47'); end;
    [Test] procedure q_NRC_3_R2D_NP() begin Run('R2', 'D', 'NP', '2 4 6 22 29 1 47'); end;
    [Test] procedure q_NRC_3_R2D_PN() begin Run('R2', 'D', 'PN', '2 4 6 29 27 1 47'); end;
    [Test] procedure q_NRC_3_R2D_LP() begin Run('R2', 'D', 'LP', '2 4 6 124 107 1 47 / 2 4 6 124 97 1 47'); end;
    [Test] procedure q_NRC_3_R2B_Read() begin Run('R2', 'B', 'Read', '2 4 6 28 1 68'); end;
    [Test] procedure q_NRC_3_R2B_FNN() begin Run('R2', 'B', 'FNN', '2 4 6 64 12 29 1 68 / 2 4 6 64 12 127 1 68'); end;
    [Test] procedure q_NRC_3_R2B_NP() begin Run('R2', 'B', 'NP', '2 4 6 22 29 1 68 / 2 4 6 22 127 1 68'); end;
    [Test] procedure q_NRC_3_R2B_PN() begin Run('R2', 'B', 'PN', '2 4 6 29 27 1 68 / 2 4 6 127 27 1 68'); end;
    [Test] procedure q_NRC_3_R2B_LP() begin Run('R2', 'B', 'LP', '2 4 6 124 64 1 68 / 2 4 6 215 64 1 68'); end;
    [Test] procedure q_NRC_3_R12N_Read() begin Run('R12', 'N', 'Read', '2 4 6 28 1 19'); end;
    [Test] procedure q_NRC_3_R12N_FNN() begin Run('R12', 'N', 'FNN', '2 4 6 9 12 29 1 19 / 2 4 6 9 12 109 1 19'); end;
    [Test] procedure q_NRC_3_R12N_NP() begin Run('R12', 'N', 'NP', '2 4 6 22 29 1 19 / 2 4 6 22 109 1 19'); end;
    [Test] procedure q_NRC_3_R12N_PN() begin Run('R12', 'N', 'PN', '2 4 6 29 27 1 19 / 2 4 6 109 27 1 19'); end;
    [Test] procedure q_NRC_3_R12N_LP() begin Run('R12', 'N', 'LP', '2 4 6 124 9 1 19 / 2 4 6 216 9 1 19'); end;
    [Test] procedure q_NRC_3_R12S_Read() begin Run('R12', 'S', 'Read', '2 4 6 28 1 21'); end;
    [Test] procedure q_NRC_3_R12S_FNN() begin Run('R12', 'S', 'FNN', '2 4 6 9 75 32 1 21 / 2 4 6 9 75 79 1 21'); end;
    [Test] procedure q_NRC_3_R12S_NP() begin Run('R12', 'S', 'NP', '2 4 6 22 32 1 21 / 2 4 6 22 79 1 21'); end;
    [Test] procedure q_NRC_3_R12S_PN() begin Run('R12', 'S', 'PN', '2 4 6 32 27 1 21 / 2 4 6 79 27 1 21'); end;
    [Test] procedure q_NRC_3_R12S_LP() begin Run('R12', 'S', 'LP', '2 4 6 126 9 1 21 / 2 4 6 197 9 1 21'); end;
    [Test] procedure q_NRC_3_R12D_Read() begin Run('R12', 'D', 'Read', '2 4 6 28 1 48'); end;
    [Test] procedure q_NRC_3_R12D_FNN() begin Run('R12', 'D', 'FNN', '2 4 6 9 12 83 1 48 / 2 4 6 9 12 110 1 48'); end;
    [Test] procedure q_NRC_3_R12D_NP() begin Run('R12', 'D', 'NP', '2 4 6 22 83 1 48 / 2 4 6 22 110 1 48'); end;
    [Test] procedure q_NRC_3_R12D_PN() begin Run('R12', 'D', 'PN', '2 4 6 83 27 1 48 / 2 4 6 110 27 1 48'); end;
    [Test] procedure q_NRC_3_R12D_LP() begin Run('R12', 'D', 'LP', '2 4 6 207 9 1 48 / 2 4 6 217 9 1 48'); end;
    [Test] procedure q_NRC_3_R12B_Read() begin Run('R12', 'B', 'Read', '2 4 6 28 1 69'); end;
    [Test] procedure q_NRC_3_R12B_FNN() begin Run('R12', 'B', 'FNN', '2 4 6 9 12 52 1 69'); end;
    [Test] procedure q_NRC_3_R12B_NP() begin Run('R12', 'B', 'NP', '2 4 6 22 52 1 69'); end;
    [Test] procedure q_NRC_3_R12B_PN() begin Run('R12', 'B', 'PN', '2 4 6 52 73 1 69'); end;
    [Test] procedure q_NRC_3_R12B_LP() begin Run('R12', 'B', 'LP', '2 4 6 182 12 1 69'); end;
    [Test] procedure q_NRC_3_R23N_Read() begin Run('R23', 'N', 'Read', '2 4 6 28 1 19'); end;
    [Test] procedure q_NRC_3_R23N_FNN() begin Run('R23', 'N', 'FNN', '2 4 6 106 23 73 1 19 / 2 4 6 193 23 73 1 19'); end;
    [Test] procedure q_NRC_3_R23N_NP() begin Run('R23', 'N', 'NP', '2 4 6 22 23 1 19'); end;
    [Test] procedure q_NRC_3_R23N_PN() begin Run('R23', 'N', 'PN', '2 4 6 23 73 1 19'); end;
    [Test] procedure q_NRC_3_R23N_LP() begin Run('R23', 'N', 'LP', '2 4 6 120 12 1 19'); end;
    [Test] procedure q_NRC_3_R23S_Read() begin Run('R23', 'S', 'Read', '2 4 6 28 1 21'); end;
    [Test] procedure q_NRC_3_R23S_FNN() begin Run('R23', 'S', 'FNN', '2 4 6 78 23 73 1 21 / 2 4 6 194 23 73 1 21'); end;
    [Test] procedure q_NRC_3_R23S_NP() begin Run('R23', 'S', 'NP', '2 4 6 22 23 1 21'); end;
    [Test] procedure q_NRC_3_R23S_PN() begin Run('R23', 'S', 'PN', '2 4 6 23 73 1 21'); end;
    [Test] procedure q_NRC_3_R23S_LP() begin Run('R23', 'S', 'LP', '2 4 6 120 75 1 21'); end;
    [Test] procedure q_NRC_3_R23D_Read() begin Run('R23', 'D', 'Read', '2 4 6 28 1 47'); end;
    [Test] procedure q_NRC_3_R23D_FNN() begin Run('R23', 'D', 'FNN', '2 4 6 107 23 73 1 47 / 2 4 6 195 23 73 1 47'); end;
    [Test] procedure q_NRC_3_R23D_NP() begin Run('R23', 'D', 'NP', '2 4 6 22 23 1 47'); end;
    [Test] procedure q_NRC_3_R23D_PN() begin Run('R23', 'D', 'PN', '2 4 6 23 73 1 47'); end;
    [Test] procedure q_NRC_3_R23D_LP() begin Run('R23', 'D', 'LP', '2 4 6 120 12 1 47'); end;
    [Test] procedure q_NRC_3_R23B_Read() begin Run('R23', 'B', 'Read', '2 4 6 28 1 68'); end;
    [Test] procedure q_NRC_3_R23B_FNN() begin Run('R23', 'B', 'FNN', '2 4 6 64 12 23 1 68'); end;
    [Test] procedure q_NRC_3_R23B_NP() begin Run('R23', 'B', 'NP', '2 4 6 22 23 1 68'); end;
    [Test] procedure q_NRC_3_R23B_PN() begin Run('R23', 'B', 'PN', '2 4 6 23 73 1 68'); end;
    [Test] procedure q_NRC_3_R23B_LP() begin Run('R23', 'B', 'LP', '2 4 6 120 12 1 68'); end;
}

codeunit 53094 "NLM New Record Range Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "NLM New Record Run";

    local procedure Run(Filter: Text; Change: Text; Moves: Text; Ids: Text)
    begin
        Runner.Run(Observer, 3, Filter, Change, Moves, Ids);
    end;

    local procedure Long(Rows: Integer; Change: Text; Moves: Text; Ids: Text)
    begin
        Runner.Run(Observer, Rows, 'R9', Change, Moves, Ids);
    end;

    [Test] procedure q_NRC_3_R0N_Read() begin Run('R0', 'N', 'Read', '2 4 10 76 1 19'); end;
    [Test] procedure q_NRC_3_R0N_FNN() begin Run('R0', 'N', 'FNN', '2 4 10 208 74 22 1 19 / 2 4 10 198 74 22 1 19'); end;
    [Test] procedure q_NRC_3_R0N_NP() begin Run('R0', 'N', 'NP', '2 4 10 74 49 1 19'); end;
    [Test] procedure q_NRC_3_R0N_PN() begin Run('R0', 'N', 'PN', '2 4 10 183 74 1 19 / 2 4 10 153 74 1 19'); end;
    [Test] procedure q_NRC_3_R0N_LP() begin Run('R0', 'N', 'LP', '2 4 10 147 183 1 19 / 2 4 10 147 153 1 19'); end;
    [Test] procedure q_NRC_3_R0S_Read() begin Run('R0', 'S', 'Read', '2 4 10 76 1 98'); end;
    [Test] procedure q_NRC_3_R0S_FNN() begin Run('R0', 'S', 'FNN', '2 4 10 209 74 22 1 98 / 2 4 10 218 74 22 1 98'); end;
    [Test] procedure q_NRC_3_R0S_NP() begin Run('R0', 'S', 'NP', '2 4 10 74 184 1 98'); end;
    [Test] procedure q_NRC_3_R0S_PN() begin Run('R0', 'S', 'PN', '2 4 10 185 74 1 98 / 2 4 10 199 74 1 98'); end;
    [Test] procedure q_NRC_3_R0S_LP() begin Run('R0', 'S', 'LP', '2 4 10 186 185 1 98 / 2 4 10 186 199 1 98'); end;
    [Test] procedure q_NRC_3_R0D_Read() begin Run('R0', 'D', 'Read', '2 4 10 76 1 21'); end;
    [Test] procedure q_NRC_3_R0D_FNN() begin Run('R0', 'D', 'FNN', '2 4 10 210 74 22 1 21 / 2 4 10 198 74 22 1 21'); end;
    [Test] procedure q_NRC_3_R0D_NP() begin Run('R0', 'D', 'NP', '2 4 10 74 49 1 21'); end;
    [Test] procedure q_NRC_3_R0D_PN() begin Run('R0', 'D', 'PN', '2 4 10 187 74 1 21 / 2 4 10 153 74 1 21'); end;
    [Test] procedure q_NRC_3_R0D_LP() begin Run('R0', 'D', 'LP', '2 4 10 147 187 1 21 / 2 4 10 147 153 1 21'); end;
    [Test] procedure q_NRC_3_R0B_Read() begin Run('R0', 'B', 'Read', '2 4 10 76 1 99'); end;
    [Test] procedure q_NRC_3_R0B_FNN() begin Run('R0', 'B', 'FNN', '2 4 10 211 158 49 1 99 / 2 4 10 219 220 27 1 99'); end;
    [Test] procedure q_NRC_3_R0B_NP() begin Run('R0', 'B', 'NP', '2 4 10 27 49 1 99'); end;
    [Test] procedure q_NRC_3_R0B_PN() begin Run('R0', 'B', 'PN', '2 4 10 158 49 1 99 / 2 4 10 200 27 1 99'); end;
    [Test] procedure q_NRC_3_R0B_LP() begin Run('R0', 'B', 'LP', '2 4 10 121 158 1 99 / 2 4 10 121 200 1 99'); end;
    [Test] procedure q_NRC_3_R02N_Read() begin Run('R02', 'N', 'Read', '2 4 10 76 1 19'); end;
    [Test] procedure q_NRC_3_R02N_FNN() begin Run('R02', 'N', 'FNN', '2 4 10 9 12 29 1 19 / 2 4 10 9 12 160 1 19'); end;
    [Test] procedure q_NRC_3_R02N_NP() begin Run('R02', 'N', 'NP', '2 4 10 27 49 1 19'); end;
    [Test] procedure q_NRC_3_R02N_PN() begin Run('R02', 'N', 'PN', '2 4 10 29 49 1 19 / 2 4 10 160 27 1 19'); end;
    [Test] procedure q_NRC_3_R02N_LP() begin Run('R02', 'N', 'LP', '2 4 10 121 29 1 19 / 2 4 10 121 160 1 19'); end;
    [Test] procedure q_NRC_3_R02S_Read() begin Run('R02', 'S', 'Read', '2 4 10 76 1 21'); end;
    [Test] procedure q_NRC_3_R02S_FNN() begin Run('R02', 'S', 'FNN', '2 4 10 9 75 32 1 21 / 2 4 10 9 75 161 1 21'); end;
    [Test] procedure q_NRC_3_R02S_NP() begin Run('R02', 'S', 'NP', '2 4 10 27 49 1 21'); end;
    [Test] procedure q_NRC_3_R02S_PN() begin Run('R02', 'S', 'PN', '2 4 10 32 49 1 21 / 2 4 10 161 27 1 21'); end;
    [Test] procedure q_NRC_3_R02S_LP() begin Run('R02', 'S', 'LP', '2 4 10 121 32 1 21 / 2 4 10 121 161 1 21'); end;
    [Test] procedure q_NRC_3_R02D_Read() begin Run('R02', 'D', 'Read', '2 4 10 76 1 48'); end;
    [Test] procedure q_NRC_3_R02D_FNN() begin Run('R02', 'D', 'FNN', '2 4 10 9 12 83 1 48 / 2 4 10 9 12 162 1 48'); end;
    [Test] procedure q_NRC_3_R02D_NP() begin Run('R02', 'D', 'NP', '2 4 10 27 49 1 48'); end;
    [Test] procedure q_NRC_3_R02D_PN() begin Run('R02', 'D', 'PN', '2 4 10 83 49 1 48 / 2 4 10 162 27 1 48'); end;
    [Test] procedure q_NRC_3_R02D_LP() begin Run('R02', 'D', 'LP', '2 4 10 121 83 1 48 / 2 4 10 121 162 1 48'); end;
    [Test] procedure q_NRC_3_R02B_Read() begin Run('R02', 'B', 'Read', '2 4 10 76 1 69'); end;
    [Test] procedure q_NRC_3_R02B_FNN() begin Run('R02', 'B', 'FNN', '2 4 10 9 12 52 1 69'); end;
    [Test] procedure q_NRC_3_R02B_NP() begin Run('R02', 'B', 'NP', '2 4 10 73 49 1 69'); end;
    [Test] procedure q_NRC_3_R02B_PN() begin Run('R02', 'B', 'PN', '2 4 10 52 49 1 69'); end;
    [Test] procedure q_NRC_3_R02B_LP() begin Run('R02', 'B', 'LP', '2 4 10 188 52 1 69'); end;
    [Test] procedure q_NRC_30_R9N_Read() begin Long(30, 'N', 'Read', '2 16 6 28 1 56'); end;
    [Test] procedure q_NRC_30_R9N_FNN() begin Long(30, 'N', 'FNN', '2 16 6 106 23 108 1 56 / 2 16 6 154 23 108 1 56'); end;
    [Test] procedure q_NRC_30_R9N_NP() begin Long(30, 'N', 'NP', '2 16 6 22 122 1 56 / 2 16 6 22 155 1 56'); end;
    [Test] procedure q_NRC_30_R9N_PN() begin Long(30, 'N', 'PN', '2 16 6 122 84 1 56 / 2 16 6 155 84 1 56'); end;
    [Test] procedure q_NRC_30_R9N_LP() begin Long(30, 'N', 'LP', '2 16 6 148 77 1 56 / 2 16 6 201 77 1 56'); end;
    [Test] procedure q_NRC_30_R9S_Read() begin Long(30, 'S', 'Read', '2 16 6 28 1 100'); end;
    [Test] procedure q_NRC_30_R9S_FNN() begin Long(30, 'S', 'FNN', '2 16 6 78 23 108 1 100 / 2 16 6 156 23 108 1 100'); end;
    [Test] procedure q_NRC_30_R9S_NP() begin Long(30, 'S', 'NP', '2 16 6 22 122 1 100 / 2 16 6 22 202 1 100'); end;
    [Test] procedure q_NRC_30_R9S_PN() begin Long(30, 'S', 'PN', '2 16 6 122 84 1 100 / 2 16 6 202 84 1 100'); end;
    [Test] procedure q_NRC_30_R9S_LP() begin Long(30, 'S', 'LP', '2 16 6 148 77 1 100 / 2 16 6 221 77 1 100'); end;
    [Test] procedure q_NRC_30_R9D_Read() begin Long(30, 'D', 'Read', '2 16 6 28 1 101'); end;
    [Test] procedure q_NRC_30_R9D_FNN() begin Long(30, 'D', 'FNN', '2 16 6 107 23 108 1 101 / 2 16 6 157 23 108 1 101'); end;
    [Test] procedure q_NRC_30_R9D_NP() begin Long(30, 'D', 'NP', '2 16 6 22 122 1 101 / 2 16 6 22 155 1 101'); end;
    [Test] procedure q_NRC_30_R9D_PN() begin Long(30, 'D', 'PN', '2 16 6 122 84 1 101 / 2 16 6 155 84 1 101'); end;
    [Test] procedure q_NRC_30_R9D_LP() begin Long(30, 'D', 'LP', '2 16 6 148 77 1 101 / 2 16 6 201 77 1 101'); end;
    [Test] procedure q_NRC_30_R9B_Read() begin Long(30, 'B', 'Read', '2 16 6 28 1 102'); end;
    [Test] procedure q_NRC_30_R9B_FNN() begin Long(30, 'B', 'FNN', '2 16 6 64 12 23 1 102'); end;
    [Test] procedure q_NRC_30_R9B_NP() begin Long(30, 'B', 'NP', '2 16 6 22 122 1 102 / 2 16 6 22 203 1 102'); end;
    [Test] procedure q_NRC_30_R9B_PN() begin Long(30, 'B', 'PN', '2 16 6 122 84 1 102 / 2 16 6 203 84 1 102'); end;
    [Test] procedure q_NRC_30_R9B_LP() begin Long(30, 'B', 'LP', '2 16 6 148 77 1 102 / 2 16 6 222 77 1 102'); end;
    [Test] procedure q_NRC_45_R9N_Read() begin Long(45, 'N', 'Read', '2 17 18 6 28 1 57'); end;
    [Test] procedure q_NRC_45_R9N_FNN() begin Long(45, 'N', 'FNN', '2 17 18 6 189 22 22 1 57 / 2 17 18 6 154 23 108 1 57'); end;
    [Test] procedure q_NRC_45_R9N_NP() begin Long(45, 'N', 'NP', '2 17 18 6 22 149 1 57 / 2 17 18 6 22 154 1 57'); end;
    [Test] procedure q_NRC_45_R9N_PN() begin Long(45, 'N', 'PN', '2 17 18 6 149 22 1 57 / 2 17 18 6 154 23 1 57'); end;
    [Test] procedure q_NRC_45_R9N_LP() begin Long(45, 'N', 'LP', '2 17 18 6 150 77 1 57 / 2 17 18 6 204 77 1 57'); end;
    [Test] procedure q_NRC_45_R9S_Read() begin Long(45, 'S', 'Read', '2 17 18 6 28 1 103'); end;
    [Test] procedure q_NRC_45_R9S_FNN() begin Long(45, 'S', 'FNN', '2 17 18 6 189 22 22 1 103 / 2 17 18 6 156 23 108 1 103'); end;
    [Test] procedure q_NRC_45_R9S_NP() begin Long(45, 'S', 'NP', '2 17 18 6 22 149 1 103 / 2 17 18 6 22 156 1 103'); end;
    [Test] procedure q_NRC_45_R9S_PN() begin Long(45, 'S', 'PN', '2 17 18 6 149 22 1 103 / 2 17 18 6 156 23 1 103'); end;
    [Test] procedure q_NRC_45_R9S_LP() begin Long(45, 'S', 'LP', '2 17 18 6 150 77 1 103 / 2 17 18 6 223 77 1 103'); end;
    [Test] procedure q_NRC_45_R9D_Read() begin Long(45, 'D', 'Read', '2 17 18 6 28 1 104'); end;
    [Test] procedure q_NRC_45_R9D_FNN() begin Long(45, 'D', 'FNN', '2 17 18 6 212 22 22 1 104 / 2 17 18 6 157 23 108 1 104'); end;
    [Test] procedure q_NRC_45_R9D_NP() begin Long(45, 'D', 'NP', '2 17 18 6 22 190 1 104 / 2 17 18 6 22 157 1 104'); end;
    [Test] procedure q_NRC_45_R9D_PN() begin Long(45, 'D', 'PN', '2 17 18 6 190 22 1 104 / 2 17 18 6 157 23 1 104'); end;
    [Test] procedure q_NRC_45_R9D_LP() begin Long(45, 'D', 'LP', '2 17 18 6 150 77 1 104 / 2 17 18 6 204 77 1 104'); end;
    [Test] procedure q_NRC_45_R9B_Read() begin Long(45, 'B', 'Read', '2 17 18 6 28 1 105'); end;
    [Test] procedure q_NRC_45_R9B_FNN() begin Long(45, 'B', 'FNN', '2 17 18 6 64 84 22 1 105'); end;
    [Test] procedure q_NRC_45_R9B_NP() begin Long(45, 'B', 'NP', '2 17 18 6 22 64 1 105'); end;
    [Test] procedure q_NRC_45_R9B_PN() begin Long(45, 'B', 'PN', '2 17 18 6 64 84 1 105'); end;
    [Test] procedure q_NRC_45_R9B_LP() begin Long(45, 'B', 'LP', '2 17 18 6 150 77 1 105 / 2 17 18 6 224 77 1 105'); end;
}
