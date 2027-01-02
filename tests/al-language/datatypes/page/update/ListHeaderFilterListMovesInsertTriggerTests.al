// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope
// The view filter cells with a table whose OnInsert trigger modifies another row while the action stores the new line.
// t_<page>_3_<filter><change>_<moves>: RC = page "NLM TRC", NRC = page "NLM TNRC" (OnNewRecord). Filter: R2 = Rank 2,
// R12 = 1..2. Change: S = the trigger modifies a row that stays in the filter, D = a row the filter takes out afterwards.
// Moves: Read = no move, the controls are read again; P, N, F, L = Previous, Next, First, Last.
// The expected texts are numbered in "NLM Expected"; a test lists one number per step, "a / b" = BC 28 / BC 29.
// Fixtures: ListHeaderFilterListMovesFixtures.al, ...Pages.al and ...Expected.al.
// Measured on BC 28.5 and 29.0.
// BC versions: 27-29

codeunit 53095 "NLM Insert Trigger Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLM Log";
        Expected: Codeunit "NLM Expected";

    local procedure Start(Modified: Code[20])
    var
        Cfg: Record "NLM Cfg";
    begin
        Observer.Discard();
        Log.SeedTrg(3);
        Cfg."Entry No." := -1;
        Cfg."No." := Modified;
        Cfg.Insert();
    end;

    local procedure Finish(Seen: List of [Text]; Ids: Text)
    begin
        Seen.Add(Log.Take());
        Seen.Add(Log.StoredTrg());
        Expected.Verify(Observer, Seen, Ids);
    end;

    local procedure Shown(No: Text; Note: Text; Kind: Text): Text
    begin
        exit(No + '/' + Note + '/' + Kind + ':' + Log.Take());
    end;

    local procedure RC(Filter: Text; Modified: Code[20]; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM TRC";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Start(Modified);
        P.OpenEdit();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        if Filter = 'R2' then
            P.AR2.Invoke()
        else
            P.AR12.Invoke();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        if Moves = 'Read' then
            Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()))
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
                Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
            end;
        P.Close();
        Finish(Seen, Ids);
    end;

    local procedure NRC(Filter: Text; Modified: Code[20]; Moves: Text; Ids: Text)
    var
        P: TestPage "NLM TNRC";
        Seen: List of [Text];
        Moved: Boolean;
        I: Integer;
    begin
        Start(Modified);
        P.OpenEdit();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        P.BatchCtl.SetValue(1);
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        if Filter = 'R2' then
            P.AR2.Invoke()
        else
            P.AR12.Invoke();
        Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
        if Moves = 'Read' then
            Seen.Add(Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()))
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
                Seen.Add(Format(Moved, 0, 9) + ',' + Shown(P.NoCtl.Value(), P.NoteCtl.Value(), P.KindCtl.Value()));
            end;
        P.Close();
        Finish(Seen, Ids);
    end;

    [Test] procedure t_RC_3_R2S_Read() begin RC('R2', 'K002', 'Read', '3 5 67 31 1 20'); end;
    [Test] procedure t_RC_3_R2S_FNN() begin RC('R2', 'K002', 'FNN', '3 5 67 78 32 15 1 20 / 3 5 67 78 15 11 1 20'); end;
    [Test] procedure t_RC_3_R2S_NP() begin RC('R2', 'K002', 'NP', '3 5 67 11 32 1 20'); end;
    [Test] procedure t_RC_3_R2S_PN() begin RC('R2', 'K002', 'PN', '3 5 67 32 15 1 20'); end;
    [Test] procedure t_RC_3_R2S_LP() begin RC('R2', 'K002', 'LP', '3 5 67 123 78 1 20 / 3 5 67 123 151 1 20'); end;
    [Test] procedure t_RC_3_R2D_Read() begin RC('R2', 'K001', 'Read', '3 5 128 31 1 45 / 3 5 132 152 1 45'); end;
    [Test] procedure t_RC_3_R2D_FNN() begin RC('R2', 'K001', 'FNN', '3 5 128 12 29 15 1 45 / 3 5 132 13 15 11 1 45'); end;
    [Test] procedure t_RC_3_R2D_NP() begin RC('R2', 'K001', 'NP', '3 5 128 11 29 1 45 / 3 5 132 15 12 1 45'); end;
    [Test] procedure t_RC_3_R2D_PN() begin RC('R2', 'K001', 'PN', '3 5 128 29 15 1 45 / 3 5 132 97 15 1 45'); end;
    [Test] procedure t_RC_3_R2D_LP() begin RC('R2', 'K001', 'LP', '3 5 128 117 97 1 45 / 3 5 132 196 97 1 45'); end;
    [Test] procedure t_RC_3_R12S_Read() begin RC('R12', 'K002', 'Read', '3 5 67 31 1 20'); end;
    [Test] procedure t_RC_3_R12S_FNN() begin RC('R12', 'K002', 'FNN', '3 5 67 9 75 32 1 20 / 3 5 67 9 75 79 1 20'); end;
    [Test] procedure t_RC_3_R12S_NP() begin RC('R12', 'K002', 'NP', '3 5 67 11 32 1 20 / 3 5 67 11 79 1 20'); end;
    [Test] procedure t_RC_3_R12S_PN() begin RC('R12', 'K002', 'PN', '3 5 67 32 15 1 20 / 3 5 67 79 15 1 20'); end;
    [Test] procedure t_RC_3_R12S_LP() begin RC('R12', 'K002', 'LP', '3 5 67 123 9 1 20 / 3 5 67 159 9 1 20'); end;
    [Test] procedure t_RC_3_R12D_Read() begin RC('R12', 'K003', 'Read', '3 5 129 31 1 46 / 3 5 133 152 1 46'); end;
    [Test] procedure t_RC_3_R12D_FNN() begin RC('R12', 'K003', 'FNN', '3 5 129 9 12 15 1 46 / 3 5 133 9 12 15 1 46'); end;
    [Test] procedure t_RC_3_R12D_NP() begin RC('R12', 'K003', 'NP', '3 5 129 11 12 1 46 / 3 5 133 15 12 1 46'); end;
    [Test] procedure t_RC_3_R12D_PN() begin RC('R12', 'K003', 'PN', '3 5 129 12 15 1 46 / 3 5 133 9 12 1 46'); end;
    [Test] procedure t_RC_3_R12D_LP() begin RC('R12', 'K003', 'LP', '3 5 129 206 9 1 46 / 3 5 133 196 9 1 46'); end;
    [Test] procedure t_NRC_3_R2S_Read() begin NRC('R2', 'K002', 'Read', '2 4 70 28 1 21'); end;
    [Test] procedure t_NRC_3_R2S_FNN() begin NRC('R2', 'K002', 'FNN', '2 4 70 78 32 27 1 21 / 2 4 70 78 27 22 1 21'); end;
    [Test] procedure t_NRC_3_R2S_NP() begin NRC('R2', 'K002', 'NP', '2 4 70 22 32 1 21'); end;
    [Test] procedure t_NRC_3_R2S_PN() begin NRC('R2', 'K002', 'PN', '2 4 70 32 27 1 21'); end;
    [Test] procedure t_NRC_3_R2S_LP() begin NRC('R2', 'K002', 'LP', '2 4 70 126 78 1 21 / 2 4 70 126 151 1 21'); end;
    [Test] procedure t_NRC_3_R2D_Read() begin NRC('R2', 'K001', 'Read', '2 4 130 28 1 47 / 2 4 134 152 1 47'); end;
    [Test] procedure t_NRC_3_R2D_FNN() begin NRC('R2', 'K001', 'FNN', '2 4 130 12 29 27 1 47 / 2 4 134 13 27 22 1 47'); end;
    [Test] procedure t_NRC_3_R2D_NP() begin NRC('R2', 'K001', 'NP', '2 4 130 22 29 1 47 / 2 4 134 27 12 1 47'); end;
    [Test] procedure t_NRC_3_R2D_PN() begin NRC('R2', 'K001', 'PN', '2 4 130 29 27 1 47 / 2 4 134 97 27 1 47'); end;
    [Test] procedure t_NRC_3_R2D_LP() begin NRC('R2', 'K001', 'LP', '2 4 130 124 97 1 47 / 2 4 134 205 97 1 47'); end;
    [Test] procedure t_NRC_3_R12S_Read() begin NRC('R12', 'K002', 'Read', '2 4 70 28 1 21'); end;
    [Test] procedure t_NRC_3_R12S_FNN() begin NRC('R12', 'K002', 'FNN', '2 4 70 9 75 32 1 21 / 2 4 70 9 75 79 1 21'); end;
    [Test] procedure t_NRC_3_R12S_NP() begin NRC('R12', 'K002', 'NP', '2 4 70 22 32 1 21 / 2 4 70 22 79 1 21'); end;
    [Test] procedure t_NRC_3_R12S_PN() begin NRC('R12', 'K002', 'PN', '2 4 70 32 27 1 21 / 2 4 70 79 27 1 21'); end;
    [Test] procedure t_NRC_3_R12S_LP() begin NRC('R12', 'K002', 'LP', '2 4 70 126 9 1 21 / 2 4 70 197 9 1 21'); end;
    [Test] procedure t_NRC_3_R12D_Read() begin NRC('R12', 'K003', 'Read', '2 4 131 28 1 48 / 2 4 135 152 1 48'); end;
    [Test] procedure t_NRC_3_R12D_FNN() begin NRC('R12', 'K003', 'FNN', '2 4 131 9 12 27 1 48 / 2 4 135 9 12 27 1 48'); end;
    [Test] procedure t_NRC_3_R12D_NP() begin NRC('R12', 'K003', 'NP', '2 4 131 22 12 1 48 / 2 4 135 27 12 1 48'); end;
    [Test] procedure t_NRC_3_R12D_PN() begin NRC('R12', 'K003', 'PN', '2 4 131 12 27 1 48 / 2 4 135 9 12 1 48'); end;
    [Test] procedure t_NRC_3_R12D_LP() begin NRC('R12', 'K003', 'LP', '2 4 131 213 9 1 48 / 2 4 135 205 9 1 48'); end;
}
