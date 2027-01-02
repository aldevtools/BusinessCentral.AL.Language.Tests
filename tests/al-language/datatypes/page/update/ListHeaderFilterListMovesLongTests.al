// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope
// Moves of a List page of 30 and 45 rows after an action stored the new line. The list is opened, a header field filters its
// rows, the action writes a key into Rec and calls SaveRecord, then the test moves. At 45 rows the test calls New() first.
// p_<page>_<rows>_<place>_<moves>: RC = page "NLM PRC", NRC = page "NLM PNRC"; place of the stored key = Bef (before the
//   rows), Bet (between the first two), Aft (after the rows); moves: P = Previous, N = Next, F = First, L = Last.
// The expected texts are numbered in "NLM Expected"; a test lists one number per step.
// Fixtures: ListHeaderFilterListMovesFixtures.al, ...Pages.al and ...Expected.al.
// Measured on BC 28.5 and 29.0.
// BC versions: 27-29

codeunit 53090 "NLM Long List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLM Log";
        Expected: Codeunit "NLM Expected";

    local procedure Shown(var P: TestPage "NLM PRC"): Text
    begin
        exit(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
    end;

    local procedure ShownN(var P: TestPage "NLM PNRC"): Text
    begin
        exit(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
    end;

    local procedure RunRC(Rows: Integer; Place: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM PRC";
        Seen: List of [Text];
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
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Seen.Add(Shown(P));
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

    local procedure RunNRC(Rows: Integer; Place: Text; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM PNRC";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Observer.Discard();
        Log.Seed(Rows);
        P.OpenEdit();
        Seen.Add(ShownN(P));
        P.BatchCtl.SetValue(1);
        Seen.Add(ShownN(P));
        if Rows > 40 then begin
            P.New();
            Seen.Add(ShownN(P));
        end;
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Seen.Add(ShownN(P));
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
            Seen.Add(Format(Moved, 0, 9) + ',' + ShownN(P));
        end;
        P.Close();
        Seen.Add(Log.Take());
        Seen.Add(Log.Stored());
        Expected.Verify(Observer, Seen, Ids);
    end;

    [Test]
    procedure p_RC_30_Bef_P()
    begin
        RunRC(30, 'Bef', 'P', '3 34 53 14 1 85');
    end;

    [Test]
    procedure p_RC_30_Bef_PNN()
    begin
        RunRC(30, 'Bef', 'PNN', '3 34 53 14 163 15 1 85');
    end;

    [Test]
    procedure p_RC_30_Bef_PPFN()
    begin
        RunRC(30, 'Bef', 'PPFN', '3 34 53 14 80 9 12 1 85');
    end;

    [Test]
    procedure p_RC_30_Bef_PFN()
    begin
        RunRC(30, 'Bef', 'PFN', '3 34 53 14 9 12 1 85');
    end;

    [Test]
    procedure p_RC_30_Bef_PLP()
    begin
        RunRC(30, 'Bef', 'PLP', '3 34 53 14 164 14 1 85');
    end;

    [Test]
    procedure p_RC_30_Bet_P()
    begin
        RunRC(30, 'Bet', 'P', '3 34 54 14 1 86');
    end;

    [Test]
    procedure p_RC_30_Bet_PNN()
    begin
        RunRC(30, 'Bet', 'PNN', '3 34 54 14 165 15 1 86');
    end;

    [Test]
    procedure p_RC_30_Bet_PPFN()
    begin
        RunRC(30, 'Bet', 'PPFN', '3 34 54 14 80 9 12 1 86');
    end;

    [Test]
    procedure p_RC_30_Bet_PFN()
    begin
        RunRC(30, 'Bet', 'PFN', '3 34 54 14 9 12 1 86');
    end;

    [Test]
    procedure p_RC_30_Bet_PLP()
    begin
        RunRC(30, 'Bet', 'PLP', '3 34 54 14 166 14 1 86');
    end;

    [Test]
    procedure p_RC_30_Aft_P()
    begin
        RunRC(30, 'Aft', 'P', '3 34 55 14 1 87');
    end;

    [Test]
    procedure p_RC_30_Aft_PNN()
    begin
        RunRC(30, 'Aft', 'PNN', '3 34 55 14 167 15 1 87');
    end;

    [Test]
    procedure p_RC_30_Aft_PPFN()
    begin
        RunRC(30, 'Aft', 'PPFN', '3 34 55 14 80 9 12 1 87');
    end;

    [Test]
    procedure p_RC_30_Aft_PFN()
    begin
        RunRC(30, 'Aft', 'PFN', '3 34 55 14 9 12 1 87');
    end;

    [Test]
    procedure p_RC_30_Aft_PLP()
    begin
        RunRC(30, 'Aft', 'PLP', '3 34 55 14 168 14 1 87');
    end;

    [Test]
    procedure p_NRC_30_Bef_P()
    begin
        RunNRC(30, 'Bef', 'P', '2 16 35 14 1 88');
    end;

    [Test]
    procedure p_NRC_30_Bef_PNN()
    begin
        RunNRC(30, 'Bef', 'PNN', '2 16 35 14 111 136 1 88');
    end;

    [Test]
    procedure p_NRC_30_Bef_PPFN()
    begin
        RunNRC(30, 'Bef', 'PPFN', '2 16 35 14 80 9 12 1 88');
    end;

    [Test]
    procedure p_NRC_30_Bef_PFN()
    begin
        RunNRC(30, 'Bef', 'PFN', '2 16 35 14 9 12 1 88');
    end;

    [Test]
    procedure p_NRC_30_Bef_PLP()
    begin
        RunNRC(30, 'Bef', 'PLP', '2 16 35 14 169 14 1 88');
    end;

    [Test]
    procedure p_NRC_30_Bet_P()
    begin
        RunNRC(30, 'Bet', 'P', '2 16 10 14 1 56');
    end;

    [Test]
    procedure p_NRC_30_Bet_PNN()
    begin
        RunNRC(30, 'Bet', 'PNN', '2 16 10 14 49 136 1 56');
    end;

    [Test]
    procedure p_NRC_30_Bet_PPFN()
    begin
        RunNRC(30, 'Bet', 'PPFN', '2 16 10 14 80 9 12 1 56');
    end;

    [Test]
    procedure p_NRC_30_Bet_PFN()
    begin
        RunNRC(30, 'Bet', 'PFN', '2 16 10 14 9 12 1 56');
    end;

    [Test]
    procedure p_NRC_30_Bet_PLP()
    begin
        RunNRC(30, 'Bet', 'PLP', '2 16 10 14 170 14 1 56');
    end;

    [Test]
    procedure p_NRC_30_Aft_P()
    begin
        RunNRC(30, 'Aft', 'P', '2 16 36 14 1 89');
    end;

    [Test]
    procedure p_NRC_30_Aft_PNN()
    begin
        RunNRC(30, 'Aft', 'PNN', '2 16 36 14 112 171 1 89');
    end;

    [Test]
    procedure p_NRC_30_Aft_PPFN()
    begin
        RunNRC(30, 'Aft', 'PPFN', '2 16 36 14 80 9 12 1 89');
    end;

    [Test]
    procedure p_NRC_30_Aft_PFN()
    begin
        RunNRC(30, 'Aft', 'PFN', '2 16 36 14 9 12 1 89');
    end;

    [Test]
    procedure p_NRC_30_Aft_PLP()
    begin
        RunNRC(30, 'Aft', 'PLP', '2 16 36 14 172 14 1 89');
    end;

    [Test]
    procedure p_NRC_45_Bef_P()
    begin
        RunNRC(45, 'Bef', 'P', '2 17 18 35 9 1 90');
    end;

    [Test]
    procedure p_NRC_45_Bef_PNN()
    begin
        RunNRC(45, 'Bef', 'PNN', '2 17 18 35 9 111 12 1 90');
    end;

    [Test]
    procedure p_NRC_45_Bef_PPFN()
    begin
        RunNRC(45, 'Bef', 'PPFN', '2 17 18 35 9 125 24 111 1 90');
    end;

    [Test]
    procedure p_NRC_45_Bef_PFN()
    begin
        RunNRC(45, 'Bef', 'PFN', '2 17 18 35 9 24 111 1 90');
    end;

    [Test]
    procedure p_NRC_45_Bef_PLP()
    begin
        RunNRC(45, 'Bef', 'PLP', '2 17 18 35 9 137 138 1 90');
    end;

    [Test]
    procedure p_NRC_45_Bet_P()
    begin
        RunNRC(45, 'Bet', 'P', '2 17 18 10 9 1 57');
    end;

    [Test]
    procedure p_NRC_45_Bet_PNN()
    begin
        RunNRC(45, 'Bet', 'PNN', '2 17 18 10 9 49 12 1 57');
    end;

    [Test]
    procedure p_NRC_45_Bet_PPFN()
    begin
        RunNRC(45, 'Bet', 'PPFN', '2 17 18 10 9 125 24 49 1 57');
    end;

    [Test]
    procedure p_NRC_45_Bet_PFN()
    begin
        RunNRC(45, 'Bet', 'PFN', '2 17 18 10 9 24 49 1 57');
    end;

    [Test]
    procedure p_NRC_45_Bet_PLP()
    begin
        RunNRC(45, 'Bet', 'PLP', '2 17 18 10 9 137 138 1 57');
    end;

    [Test]
    procedure p_NRC_45_Aft_P()
    begin
        RunNRC(45, 'Aft', 'P', '2 17 18 36 9 1 91');
    end;

    [Test]
    procedure p_NRC_45_Aft_PNN()
    begin
        RunNRC(45, 'Aft', 'PNN', '2 17 18 36 9 112 12 1 91');
    end;

    [Test]
    procedure p_NRC_45_Aft_PPFN()
    begin
        RunNRC(45, 'Aft', 'PPFN', '2 17 18 36 9 125 24 112 1 91');
    end;

    [Test]
    procedure p_NRC_45_Aft_PFN()
    begin
        RunNRC(45, 'Aft', 'PFN', '2 17 18 36 9 24 112 1 91');
    end;

    [Test]
    procedure p_NRC_45_Aft_PLP()
    begin
        RunNRC(45, 'Aft', 'PLP', '2 17 18 36 9 173 174 1 91');
    end;
}
