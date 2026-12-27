// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope
// Moves of a List page of 3 rows after an action stored the new line K001A and then set a filter on the view. The list is
// opened, a header field filters its rows, the action writes the key into Rec, calls SaveRecord and sets SetRange(Rank).
// The test may then change one row and moves.
// q_RC_3_<filter><change>_<moves>: page "NLM QRC". Filter: R2 = Rank 2, R12 = 1..2, R23 = 2..3, R0 = 0, R02 = 0..2.
//   Change: N = none, S = modify a row that stays in the filter, D = modify a row the filter takes out, B = modify that row
//   so that it comes into the filter. Moves: Read = no move, the controls are read again; P, N, F, L = Previous, Next,
//   First, Last.
// The expected texts are numbered in "NLM Expected"; a test lists one number per step, "a / b" = BC 28 / BC 29.
// Fixtures: ListHeaderFilterListMovesFixtures.al, ...Pages.al and ...Expected.al.
// Measured on BC 28.5 and 29.0.
// BC versions: 27-29

codeunit 53092 "NLM View Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLM Log";
        Expected: Codeunit "NLM Expected";

    local procedure Shown(var P: TestPage "NLM QRC"): Text
    begin
        exit(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
    end;

    local procedure Touch(RowNo: Code[20])
    var
        Row: Record "NLM Row";
    begin
        Row.Get(RowNo);
        Row.Note := 'm';
        Row.Kind := 9;
        Row.Modify();
    end;

    local procedure Rerank(RowNo: Code[20]; NewRank: Integer)
    var
        Row: Record "NLM Row";
    begin
        Row.Get(RowNo);
        Row.Note := 'm';
        Row.Rank := NewRank;
        Row.Modify();
    end;

    local procedure Run(Filter: Text; Change: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM QRC";
        Seen: List of [Text];
        Stays: Code[20];
        Gone: Code[20];
        Back: Integer;
        Moved: Boolean;
        I: Integer;
    begin
        Observer.Discard();
        Log.Seed(3);
        P.OpenEdit();
        Seen.Add(Shown(P));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P));
        Stays := 'K002';
        Back := 2;
        case Filter of
            'R2':
                begin
                    P.AR2.Invoke();
                    Gone := 'K001';
                end;
            'R12':
                begin
                    P.AR12.Invoke();
                    Gone := 'K003';
                end;
            'R23':
                begin
                    P.AR23.Invoke();
                    Gone := 'K001';
                end;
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
        end;
        Seen.Add(Shown(P));
        case Change of
            'S':
                Touch(Stays);
            'D':
                Touch(Gone);
            'B':
                Rerank(Gone, Back);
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

    [Test]
    procedure q_RC_3_R2N_FNN()
    begin
        Run('R2', 'N', 'FNN', '3 5 7 106 29 15 1 30 / 3 5 7 106 15 11 1 30');
    end;

    [Test]
    procedure q_RC_3_R2N_NP()
    begin
        Run('R2', 'N', 'NP', '3 5 7 11 29 1 30');
    end;

    [Test]
    procedure q_RC_3_R2N_PN()
    begin
        Run('R2', 'N', 'PN', '3 5 7 29 15 1 30');
    end;

    [Test]
    procedure q_RC_3_R2N_LP()
    begin
        Run('R2', 'N', 'LP', '3 5 7 117 106 1 30 / 3 5 7 117 97 1 30');
    end;

    [Test]
    procedure q_RC_3_R2S_Read()
    begin
        Run('R2', 'S', 'Read', '3 5 7 31 1 20');
    end;

    [Test]
    procedure q_RC_3_R2S_FNN()
    begin
        Run('R2', 'S', 'FNN', '3 5 7 78 32 15 1 20 / 3 5 7 78 15 11 1 20');
    end;

    [Test]
    procedure q_RC_3_R2S_NP()
    begin
        Run('R2', 'S', 'NP', '3 5 7 11 32 1 20');
    end;

    [Test]
    procedure q_RC_3_R2S_PN()
    begin
        Run('R2', 'S', 'PN', '3 5 7 32 15 1 20');
    end;

    [Test]
    procedure q_RC_3_R2S_LP()
    begin
        Run('R2', 'S', 'LP', '3 5 7 123 78 1 20 / 3 5 7 123 151 1 20');
    end;

    [Test]
    procedure q_RC_3_R2D_Read()
    begin
        Run('R2', 'D', 'Read', '3 5 7 31 1 45');
    end;

    [Test]
    procedure q_RC_3_R2D_FNN()
    begin
        Run('R2', 'D', 'FNN', '3 5 7 107 29 15 1 45 / 3 5 7 107 15 11 1 45');
    end;

    [Test]
    procedure q_RC_3_R2D_NP()
    begin
        Run('R2', 'D', 'NP', '3 5 7 11 29 1 45');
    end;

    [Test]
    procedure q_RC_3_R2D_PN()
    begin
        Run('R2', 'D', 'PN', '3 5 7 29 15 1 45');
    end;

    [Test]
    procedure q_RC_3_R2D_LP()
    begin
        Run('R2', 'D', 'LP', '3 5 7 117 107 1 45 / 3 5 7 117 97 1 45');
    end;

    [Test]
    procedure q_RC_3_R2B_Read()
    begin
        Run('R2', 'B', 'Read', '3 5 7 31 1 63');
    end;

    [Test]
    procedure q_RC_3_R2B_FNN()
    begin
        Run('R2', 'B', 'FNN', '3 5 7 64 12 29 1 63 / 3 5 7 64 12 127 1 63');
    end;

    [Test]
    procedure q_RC_3_R2B_NP()
    begin
        Run('R2', 'B', 'NP', '3 5 7 11 29 1 63 / 3 5 7 11 127 1 63');
    end;

    [Test]
    procedure q_RC_3_R2B_PN()
    begin
        Run('R2', 'B', 'PN', '3 5 7 29 15 1 63 / 3 5 7 127 15 1 63');
    end;

    [Test]
    procedure q_RC_3_R2B_LP()
    begin
        Run('R2', 'B', 'LP', '3 5 7 117 64 1 63 / 3 5 7 214 64 1 63');
    end;

    [Test]
    procedure q_RC_3_R12N_FNN()
    begin
        Run('R12', 'N', 'FNN', '3 5 7 9 12 29 1 30 / 3 5 7 9 12 109 1 30');
    end;

    [Test]
    procedure q_RC_3_R12N_NP()
    begin
        Run('R12', 'N', 'NP', '3 5 7 11 29 1 30 / 3 5 7 11 109 1 30');
    end;

    [Test]
    procedure q_RC_3_R12N_PN()
    begin
        Run('R12', 'N', 'PN', '3 5 7 29 15 1 30 / 3 5 7 109 15 1 30');
    end;

    [Test]
    procedure q_RC_3_R12N_LP()
    begin
        Run('R12', 'N', 'LP', '3 5 7 117 9 1 30 / 3 5 7 191 9 1 30');
    end;

    [Test]
    procedure q_RC_3_R12S_Read()
    begin
        Run('R12', 'S', 'Read', '3 5 7 31 1 20');
    end;

    [Test]
    procedure q_RC_3_R12S_FNN()
    begin
        Run('R12', 'S', 'FNN', '3 5 7 9 75 32 1 20 / 3 5 7 9 75 79 1 20');
    end;

    [Test]
    procedure q_RC_3_R12S_NP()
    begin
        Run('R12', 'S', 'NP', '3 5 7 11 32 1 20 / 3 5 7 11 79 1 20');
    end;

    [Test]
    procedure q_RC_3_R12S_PN()
    begin
        Run('R12', 'S', 'PN', '3 5 7 32 15 1 20 / 3 5 7 79 15 1 20');
    end;

    [Test]
    procedure q_RC_3_R12S_LP()
    begin
        Run('R12', 'S', 'LP', '3 5 7 123 9 1 20 / 3 5 7 159 9 1 20');
    end;

    [Test]
    procedure q_RC_3_R12D_Read()
    begin
        Run('R12', 'D', 'Read', '3 5 7 31 1 46');
    end;

    [Test]
    procedure q_RC_3_R12D_FNN()
    begin
        Run('R12', 'D', 'FNN', '3 5 7 9 12 83 1 46 / 3 5 7 9 12 110 1 46');
    end;

    [Test]
    procedure q_RC_3_R12D_NP()
    begin
        Run('R12', 'D', 'NP', '3 5 7 11 83 1 46 / 3 5 7 11 110 1 46');
    end;

    [Test]
    procedure q_RC_3_R12D_PN()
    begin
        Run('R12', 'D', 'PN', '3 5 7 83 15 1 46 / 3 5 7 110 15 1 46');
    end;

    [Test]
    procedure q_RC_3_R12D_LP()
    begin
        Run('R12', 'D', 'LP', '3 5 7 181 9 1 46 / 3 5 7 192 9 1 46');
    end;

    [Test]
    procedure q_RC_3_R12B_Read()
    begin
        Run('R12', 'B', 'Read', '3 5 7 31 1 65');
    end;

    [Test]
    procedure q_RC_3_R12B_FNN()
    begin
        Run('R12', 'B', 'FNN', '3 5 7 9 12 52 1 65');
    end;

    [Test]
    procedure q_RC_3_R12B_NP()
    begin
        Run('R12', 'B', 'NP', '3 5 7 11 52 1 65');
    end;

    [Test]
    procedure q_RC_3_R12B_PN()
    begin
        Run('R12', 'B', 'PN', '3 5 7 52 15 1 65');
    end;

    [Test]
    procedure q_RC_3_R12B_LP()
    begin
        Run('R12', 'B', 'LP', '3 5 7 146 12 1 65');
    end;

    [Test]
    procedure q_RC_3_R23N_FNN()
    begin
        Run('R23', 'N', 'FNN', '3 5 7 106 23 15 1 30 / 3 5 7 193 23 15 1 30');
    end;

    [Test]
    procedure q_RC_3_R23N_NP()
    begin
        Run('R23', 'N', 'NP', '3 5 7 11 23 1 30');
    end;

    [Test]
    procedure q_RC_3_R23N_PN()
    begin
        Run('R23', 'N', 'PN', '3 5 7 23 15 1 30');
    end;

    [Test]
    procedure q_RC_3_R23N_LP()
    begin
        Run('R23', 'N', 'LP', '3 5 7 118 12 1 30');
    end;

    [Test]
    procedure q_RC_3_R23S_Read()
    begin
        Run('R23', 'S', 'Read', '3 5 7 31 1 20');
    end;

    [Test]
    procedure q_RC_3_R23S_FNN()
    begin
        Run('R23', 'S', 'FNN', '3 5 7 78 23 15 1 20 / 3 5 7 194 23 15 1 20');
    end;

    [Test]
    procedure q_RC_3_R23S_NP()
    begin
        Run('R23', 'S', 'NP', '3 5 7 11 23 1 20');
    end;

    [Test]
    procedure q_RC_3_R23S_PN()
    begin
        Run('R23', 'S', 'PN', '3 5 7 23 15 1 20');
    end;

    [Test]
    procedure q_RC_3_R23S_LP()
    begin
        Run('R23', 'S', 'LP', '3 5 7 118 75 1 20');
    end;

    [Test]
    procedure q_RC_3_R23D_Read()
    begin
        Run('R23', 'D', 'Read', '3 5 7 31 1 45');
    end;

    [Test]
    procedure q_RC_3_R23D_FNN()
    begin
        Run('R23', 'D', 'FNN', '3 5 7 107 23 15 1 45 / 3 5 7 195 23 15 1 45');
    end;

    [Test]
    procedure q_RC_3_R23D_NP()
    begin
        Run('R23', 'D', 'NP', '3 5 7 11 23 1 45');
    end;

    [Test]
    procedure q_RC_3_R23D_PN()
    begin
        Run('R23', 'D', 'PN', '3 5 7 23 15 1 45');
    end;

    [Test]
    procedure q_RC_3_R23D_LP()
    begin
        Run('R23', 'D', 'LP', '3 5 7 118 12 1 45');
    end;

    [Test]
    procedure q_RC_3_R23B_Read()
    begin
        Run('R23', 'B', 'Read', '3 5 7 31 1 63');
    end;

    [Test]
    procedure q_RC_3_R23B_FNN()
    begin
        Run('R23', 'B', 'FNN', '3 5 7 64 12 23 1 63');
    end;

    [Test]
    procedure q_RC_3_R23B_NP()
    begin
        Run('R23', 'B', 'NP', '3 5 7 11 23 1 63');
    end;

    [Test]
    procedure q_RC_3_R23B_PN()
    begin
        Run('R23', 'B', 'PN', '3 5 7 23 15 1 63');
    end;

    [Test]
    procedure q_RC_3_R23B_LP()
    begin
        Run('R23', 'B', 'LP', '3 5 7 118 12 1 63');
    end;

    [Test]
    procedure q_RC_3_R0N_Read()
    begin
        Run('R0', 'N', 'Read', '3 5 66 31 1 30 / 3 5 71 31 1 30');
    end;

    [Test]
    procedure q_RC_3_R0N_FNN()
    begin
        Run('R0', 'N', 'FNN', '3 5 66 11 11 11 1 30 / 3 5 71 11 11 11 1 30');
    end;

    [Test]
    procedure q_RC_3_R0N_NP()
    begin
        Run('R0', 'N', 'NP', '3 5 66 11 11 1 30 / 3 5 71 11 11 1 30');
    end;

    [Test]
    procedure q_RC_3_R0N_PN()
    begin
        Run('R0', 'N', 'PN', '3 5 66 11 11 1 30 / 3 5 71 11 11 1 30');
    end;

    [Test]
    procedure q_RC_3_R0N_LP()
    begin
        Run('R0', 'N', 'LP', '3 5 66 119 11 1 30 / 3 5 71 119 11 1 30');
    end;

    [Test]
    procedure q_RC_3_R0S_Read()
    begin
        Run('R0', 'S', 'Read', '3 5 66 31 1 95 / 3 5 71 31 1 95');
    end;

    [Test]
    procedure q_RC_3_R0S_FNN()
    begin
        Run('R0', 'S', 'FNN', '3 5 66 11 11 11 1 95 / 3 5 71 11 11 11 1 95');
    end;

    [Test]
    procedure q_RC_3_R0S_NP()
    begin
        Run('R0', 'S', 'NP', '3 5 66 11 11 1 95 / 3 5 71 11 11 1 95');
    end;

    [Test]
    procedure q_RC_3_R0S_PN()
    begin
        Run('R0', 'S', 'PN', '3 5 66 11 11 1 95 / 3 5 71 11 11 1 95');
    end;

    [Test]
    procedure q_RC_3_R0S_LP()
    begin
        Run('R0', 'S', 'LP', '3 5 66 119 11 1 95 / 3 5 71 119 11 1 95');
    end;

    [Test]
    procedure q_RC_3_R0D_Read()
    begin
        Run('R0', 'D', 'Read', '3 5 66 31 1 20 / 3 5 71 31 1 20');
    end;

    [Test]
    procedure q_RC_3_R0D_FNN()
    begin
        Run('R0', 'D', 'FNN', '3 5 66 11 11 11 1 20 / 3 5 71 11 11 11 1 20');
    end;

    [Test]
    procedure q_RC_3_R0D_NP()
    begin
        Run('R0', 'D', 'NP', '3 5 66 11 11 1 20 / 3 5 71 11 11 1 20');
    end;

    [Test]
    procedure q_RC_3_R0D_PN()
    begin
        Run('R0', 'D', 'PN', '3 5 66 11 11 1 20 / 3 5 71 11 11 1 20');
    end;

    [Test]
    procedure q_RC_3_R0D_LP()
    begin
        Run('R0', 'D', 'LP', '3 5 66 119 11 1 20 / 3 5 71 119 11 1 20');
    end;

    [Test]
    procedure q_RC_3_R0B_Read()
    begin
        Run('R0', 'B', 'Read', '3 5 66 31 1 96 / 3 5 71 31 1 96');
    end;

    [Test]
    procedure q_RC_3_R0B_FNN()
    begin
        Run('R0', 'B', 'FNN', '3 5 66 11 11 11 1 96 / 3 5 71 11 11 11 1 96');
    end;

    [Test]
    procedure q_RC_3_R0B_NP()
    begin
        Run('R0', 'B', 'NP', '3 5 66 11 11 1 96 / 3 5 71 11 11 1 96');
    end;

    [Test]
    procedure q_RC_3_R0B_PN()
    begin
        Run('R0', 'B', 'PN', '3 5 66 11 11 1 96 / 3 5 71 11 11 1 96');
    end;

    [Test]
    procedure q_RC_3_R0B_LP()
    begin
        Run('R0', 'B', 'LP', '3 5 66 119 11 1 96 / 3 5 71 119 11 1 96');
    end;

    [Test]
    procedure q_RC_3_R02N_Read()
    begin
        Run('R02', 'N', 'Read', '3 5 7 31 1 30');
    end;

    [Test]
    procedure q_RC_3_R02N_FNN()
    begin
        Run('R02', 'N', 'FNN', '3 5 7 9 12 29 1 30 / 3 5 7 9 12 109 1 30');
    end;

    [Test]
    procedure q_RC_3_R02N_NP()
    begin
        Run('R02', 'N', 'NP', '3 5 7 11 29 1 30 / 3 5 7 11 109 1 30');
    end;

    [Test]
    procedure q_RC_3_R02N_PN()
    begin
        Run('R02', 'N', 'PN', '3 5 7 29 15 1 30 / 3 5 7 109 15 1 30');
    end;

    [Test]
    procedure q_RC_3_R02N_LP()
    begin
        Run('R02', 'N', 'LP', '3 5 7 117 9 1 30 / 3 5 7 191 9 1 30');
    end;

    [Test]
    procedure q_RC_3_R02S_Read()
    begin
        Run('R02', 'S', 'Read', '3 5 7 31 1 20');
    end;

    [Test]
    procedure q_RC_3_R02S_FNN()
    begin
        Run('R02', 'S', 'FNN', '3 5 7 9 75 32 1 20 / 3 5 7 9 75 79 1 20');
    end;

    [Test]
    procedure q_RC_3_R02S_NP()
    begin
        Run('R02', 'S', 'NP', '3 5 7 11 32 1 20 / 3 5 7 11 79 1 20');
    end;

    [Test]
    procedure q_RC_3_R02S_PN()
    begin
        Run('R02', 'S', 'PN', '3 5 7 32 15 1 20 / 3 5 7 79 15 1 20');
    end;

    [Test]
    procedure q_RC_3_R02S_LP()
    begin
        Run('R02', 'S', 'LP', '3 5 7 123 9 1 20 / 3 5 7 159 9 1 20');
    end;

    [Test]
    procedure q_RC_3_R02D_Read()
    begin
        Run('R02', 'D', 'Read', '3 5 7 31 1 46');
    end;

    [Test]
    procedure q_RC_3_R02D_FNN()
    begin
        Run('R02', 'D', 'FNN', '3 5 7 9 12 83 1 46 / 3 5 7 9 12 110 1 46');
    end;

    [Test]
    procedure q_RC_3_R02D_NP()
    begin
        Run('R02', 'D', 'NP', '3 5 7 11 83 1 46 / 3 5 7 11 110 1 46');
    end;

    [Test]
    procedure q_RC_3_R02D_PN()
    begin
        Run('R02', 'D', 'PN', '3 5 7 83 15 1 46 / 3 5 7 110 15 1 46');
    end;

    [Test]
    procedure q_RC_3_R02D_LP()
    begin
        Run('R02', 'D', 'LP', '3 5 7 181 9 1 46 / 3 5 7 192 9 1 46');
    end;

    [Test]
    procedure q_RC_3_R02B_Read()
    begin
        Run('R02', 'B', 'Read', '3 5 7 31 1 65');
    end;

    [Test]
    procedure q_RC_3_R02B_FNN()
    begin
        Run('R02', 'B', 'FNN', '3 5 7 9 12 52 1 65');
    end;

    [Test]
    procedure q_RC_3_R02B_NP()
    begin
        Run('R02', 'B', 'NP', '3 5 7 11 52 1 65');
    end;

    [Test]
    procedure q_RC_3_R02B_PN()
    begin
        Run('R02', 'B', 'PN', '3 5 7 52 15 1 65');
    end;

    [Test]
    procedure q_RC_3_R02B_LP()
    begin
        Run('R02', 'B', 'LP', '3 5 7 146 12 1 65');
    end;
}
