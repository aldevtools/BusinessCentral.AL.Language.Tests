// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope
// Moves of a List page after an action stored the new line. The list is opened, a header field filters its rows, the action
// writes a key into Rec and calls SaveRecord, then the test moves.
// p_<page>_<rows>_<place>_<moves>: RC = page "NLA Mv RC", NRC = page "NLA Mv NRC" (OnNewRecord); rows = seeded rows in the
//   view (at 45 rows the test calls New() before the action); place of the stored key = Bef (before the rows), Bet (between
//   the first two), M30 (in the middle of 30), Mid (in the middle of 45), Aft (after the rows); moves = one letter per call,
//   P = Previous, N = Next, F = First, L = Last.
// q_RC_3_<filter>_Read: page "NLA Mv QRC"; the action also sets SetRange(Rank) to 2, 2..3 or 1..2 after the store, and the
//   test only reads the controls again.
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C =
//   OnAfterGetRecord/CurrRecord, W = OnNewRecord, A/a = start/end of the action, R1-3 = rows 1 to 3 in turn); db = row
//   count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineMovesObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 92343 "NLA Moves Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        Row: Record "NLA Row";
    begin
        Row.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    local procedure Check(Name: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, Expected);
    end;

    local procedure ShownRC(var P: TestPage "NLA Mv RC"): Text
    begin
        exit(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
    end;

    local procedure ShownNRC(var P: TestPage "NLA Mv NRC"): Text
    begin
        exit(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
    end;

    local procedure ShownQRC(var P: TestPage "NLA Mv QRC"): Text
    begin
        exit(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
    end;

    local procedure RunRC(Rows: Integer; Place: Text; Moves: Text; AfterAction: Text; AfterMoves: Text; Db: Text)
    var
        P: TestPage "NLA Mv RC";
        Expected: List of [Text];
        FilterResult: Text;
        MoveName: Text;
        Moved: Boolean;
        Step: Integer;
        I: Integer;
    begin
        Initialize();
        Log.Rows(1, 1, Rows);
        case Rows of
            1:
                FilterResult := '//0:V;v;R1;R1;C1;C_;';
            3:
                FilterResult := '//0:V;v;R1-3;R1;R1;C1;C_;';
            30:
                FilterResult := '//0:V;v;R1-20;R1;R20-30;R1;R1;C1;C_;';
            45:
                FilterResult := 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;';
        end;
        P.OpenEdit();
        Check('open', ShownRC(P), '//0:O;C_;C_;');
        P.BatchCtl.SetValue(1);
        Check('1f1', ShownRC(P), FilterResult);
        Step := 2;
        if Rows = 45 then begin
            P.New();
            Check('2New', ShownRC(P), '//0:C_;');
            Step := 3;
        end;
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'M30':
                P.AM30.Invoke();
            'Mid':
                P.AMid.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Check(Format(Step) + 'A' + Place, ShownRC(P), AfterAction);
        Expected := AfterMoves.Split('|');
        for I := 1 to StrLen(Moves) do begin
            case Moves[I] of
                'P':
                    begin
                        Moved := P.Previous();
                        MoveName := 'Previous';
                    end;
                'N':
                    begin
                        Moved := P.Next();
                        MoveName := 'Next';
                    end;
                'F':
                    begin
                        Moved := P.First();
                        MoveName := 'First';
                    end;
                'L':
                    begin
                        Moved := P.Last();
                        MoveName := 'Last';
                    end;
            end;
            Check(Format(Step + I) + MoveName, Format(Moved, 0, 9) + ',' + ShownRC(P), Expected.Get(I));
        end;
        P.Close();
        Check('end', Log.Take(), '');
        Check('db', Log.Stored(), Db);
        Observer.Verify();
    end;

    local procedure RunNRC(Rows: Integer; Place: Text; Moves: Text; AfterAction: Text; AfterMoves: Text; Db: Text)
    var
        P: TestPage "NLA Mv NRC";
        Expected: List of [Text];
        FilterResult: Text;
        MoveName: Text;
        Moved: Boolean;
        Step: Integer;
        I: Integer;
    begin
        Initialize();
        Log.Rows(1, 1, Rows);
        case Rows of
            1:
                FilterResult := '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;';
            3:
                FilterResult := '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;';
            30:
                FilterResult := '/new/4:V;v;R1-20;R1;R20-30;R1;R1;C1;W1_K030;C_/new;';
            45:
                FilterResult := 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;';
        end;
        P.OpenEdit();
        Check('open', ShownNRC(P), '/new/4:O;W1_;C_/new;W1_;C_/new;');
        P.BatchCtl.SetValue(1);
        Check('1f1', ShownNRC(P), FilterResult);
        Step := 2;
        if Rows = 45 then begin
            P.New();
            Check('2New', ShownNRC(P), '/new/4:W1_K045;C_/new;');
            Step := 3;
        end;
        case Place of
            'Bef':
                P.ABef.Invoke();
            'Bet':
                P.ABet.Invoke();
            'M30':
                P.AM30.Invoke();
            'Mid':
                P.AMid.Invoke();
            'Aft':
                P.AAft.Invoke();
        end;
        Check(Format(Step) + 'A' + Place, ShownNRC(P), AfterAction);
        Expected := AfterMoves.Split('|');
        for I := 1 to StrLen(Moves) do begin
            case Moves[I] of
                'P':
                    begin
                        Moved := P.Previous();
                        MoveName := 'Previous';
                    end;
                'N':
                    begin
                        Moved := P.Next();
                        MoveName := 'Next';
                    end;
                'F':
                    begin
                        Moved := P.First();
                        MoveName := 'First';
                    end;
                'L':
                    begin
                        Moved := P.Last();
                        MoveName := 'Last';
                    end;
            end;
            Check(Format(Step + I) + MoveName, Format(Moved, 0, 9) + ',' + ShownNRC(P), Expected.Get(I));
        end;
        P.Close();
        Check('end', Log.Take(), '');
        Check('db', Log.Stored(), Db);
        Observer.Verify();
    end;

    [Test]
    procedure q_RC_3_R2N_Read()
    var
        P: TestPage "NLA Mv QRC";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Check('open', ShownQRC(P), '//0:O;C_;C_;');
        P.BatchCtl.SetValue(1);
        Check('1f1', ShownQRC(P), '//0:V;v;R1-3;R1;R1;C1;C_;');
        P.AR2.Invoke();
        Check('2AR2', ShownQRC(P), '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Check('3Read', ShownQRC(P), '//0:');
        P.Close();
        Check('end', Log.Take(), '');
        Check('db', Log.Stored(), '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure q_RC_3_R23N_Read()
    var
        P: TestPage "NLA Mv QRC";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Check('open', ShownQRC(P), '//0:O;C_;C_;');
        P.BatchCtl.SetValue(1);
        Check('1f1', ShownQRC(P), '//0:V;v;R1-3;R1;R1;C1;C_;');
        P.AR23.Invoke();
        Check('2AR23', ShownQRC(P), '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Check('3Read', ShownQRC(P), '//0:');
        P.Close();
        Check('end', Log.Take(), '');
        Check('db', Log.Stored(), '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure q_RC_3_R12N_Read()
    var
        P: TestPage "NLA Mv QRC";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Check('open', ShownQRC(P), '//0:O;C_;C_;');
        P.BatchCtl.SetValue(1);
        Check('1f1', ShownQRC(P), '//0:V;v;R1-3;R1;R1;C1;C_;');
        P.AR12.Invoke();
        Check('2AR12', ShownQRC(P), '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Check('3Read', ShownQRC(P), '//0:');
        P.Close();
        Check('end', Log.Take(), '');
        Check('db', Log.Stored(), '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure p_RC_1_Bef_P()
    begin
        RunRC(1, 'Bef', 'P',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;', '2;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Bef_PNN()
    begin
        RunRC(1, 'Bef', 'PNN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,A1/x/0:R_A1/x;R_A1/x;C_A1/x;|true,//0:C_;', '2;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Bef_PPFN()
    begin
        RunRC(1, 'Bef', 'PPFN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,A1/x/0:R_A1/x;R_A1/x;C_A1/x;', '2;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Bef_PFN()
    begin
        RunRC(1, 'Bef', 'PFN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,A1/x/0:R_A1/x;R_A1/x;C_A1/x;', '2;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Bef_PLP()
    begin
        RunRC(1, 'Bef', 'PLP',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,A1/x/0:C_;R_A1/x;R_A1/x;C_A1/x;|true,K001//0:R1;R1;C1;', '2;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Aft_P()
    begin
        RunRC(1, 'Aft', 'P',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;', '2;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Aft_PNN()
    begin
        RunRC(1, 'Aft', 'PNN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,Z9/x/0:R_Z9/x;R_Z9/x;C_Z9/x;|true,//0:C_;', '2;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Aft_PPFN()
    begin
        RunRC(1, 'Aft', 'PPFN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,Z9/x/0:R_Z9/x;R_Z9/x;C_Z9/x;', '2;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Aft_PFN()
    begin
        RunRC(1, 'Aft', 'PFN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,Z9/x/0:R_Z9/x;R_Z9/x;C_Z9/x;', '2;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_1_Aft_PLP()
    begin
        RunRC(1, 'Aft', 'PLP',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,Z9/x/0:C_;R_Z9/x;R_Z9/x;C_Z9/x;|true,K001//0:R1;R1;C1;', '2;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bef_P()
    begin
        RunRC(3, 'Bef', 'P',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;', '4;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bef_PNN()
    begin
        RunRC(3, 'Bef', 'PNN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,A1/x/0:R_A1/x;R_A1/x;C_A1/x;|true,//0:C_;', '4;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bef_PPFN()
    begin
        RunRC(3, 'Bef', 'PPFN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,K002//0:R2;R2;C2;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bef_PFN()
    begin
        RunRC(3, 'Bef', 'PFN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bef_PLP()
    begin
        RunRC(3, 'Bef', 'PLP',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,A1/x/0:C_;R_A1/x;R_A1/x;C_A1/x;|true,K003//0:R3;R3;C3;', '4;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bet_P()
    begin
        RunRC(3, 'Bet', 'P',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;', '4;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bet_PNN()
    begin
        RunRC(3, 'Bet', 'PNN',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K001A/x/0:R_K001A/x;R_K001A/x;C_K001A/x;|true,//0:C_;', '4;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bet_PPFN()
    begin
        RunRC(3, 'Bet', 'PPFN',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K002//0:R2;R2;C2;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bet_PFN()
    begin
        RunRC(3, 'Bet', 'PFN',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Bet_PLP()
    begin
        RunRC(3, 'Bet', 'PLP',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K001A/x/0:C_;R_K001A/x;R_K001A/x;C_K001A/x;|true,K003//0:R3;R3;C3;', '4;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Aft_P()
    begin
        RunRC(3, 'Aft', 'P',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;', '4;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Aft_PNN()
    begin
        RunRC(3, 'Aft', 'PNN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,Z9/x/0:R_Z9/x;R_Z9/x;C_Z9/x;|true,//0:C_;', '4;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Aft_PPFN()
    begin
        RunRC(3, 'Aft', 'PPFN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,K002//0:R2;R2;C2;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Aft_PFN()
    begin
        RunRC(3, 'Aft', 'PFN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_3_Aft_PLP()
    begin
        RunRC(3, 'Aft', 'PLP',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,Z9/x/0:C_;R_Z9/x;R_Z9/x;C_Z9/x;|true,K003//0:R3;R3;C3;', '4;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_30_M30_P()
    begin
        RunRC(30, 'M30', 'P',
            'K015A/x/0:R_;A_;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;', '31;K015A/1/x/0');
    end;

    [Test]
    procedure p_RC_30_M30_PNN()
    begin
        RunRC(30, 'M30', 'PNN',
            'K015A/x/0:R_;A_;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K015A/x/0:R_K015A/x;R_K015A/x;C_K015A/x;|true,//0:C_;', '31;K015A/1/x/0');
    end;

    [Test]
    procedure p_RC_30_M30_PPFN()
    begin
        RunRC(30, 'M30', 'PPFN',
            'K015A/x/0:R_;A_;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K029//0:R29;R29;C29;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '31;K015A/1/x/0');
    end;

    [Test]
    procedure p_RC_30_M30_PFN()
    begin
        RunRC(30, 'M30', 'PFN',
            'K015A/x/0:R_;A_;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '31;K015A/1/x/0');
    end;

    [Test]
    procedure p_RC_30_M30_PLP()
    begin
        RunRC(30, 'M30', 'PLP',
            'K015A/x/0:R_;A_;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K015A/x/0:C_;R_K015A/x;R_K015A/x;C_K015A/x;|true,K030//0:R30;R30;C30;', '31;K015A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bef_P()
    begin
        RunRC(45, 'Bef', 'P',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;', '46;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bef_PNN()
    begin
        RunRC(45, 'Bef', 'PNN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,A1/x/0:R_A1/x;R_A1/x;C_A1/x;|true,K002//0:R2;R2;C2;', '46;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bef_PPFN()
    begin
        RunRC(45, 'Bef', 'PPFN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,A1/x/0:R_A1/x;R_A1/x;C_A1/x;', '46;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bef_PFN()
    begin
        RunRC(45, 'Bef', 'PFN',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,A1/x/0:R_A1/x;R_A1/x;C_A1/x;', '46;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bef_PLP()
    begin
        RunRC(45, 'Bef', 'PLP',
            'A1/x/0:R_;A_;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,K045//0:R40-45;C_;R45;R45;C45;|true,K044//0:R44;R44;C44;', '46;A1/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bet_P()
    begin
        RunRC(45, 'Bet', 'P',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K001//0:R1;R1;C1;', '46;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bet_PNN()
    begin
        RunRC(45, 'Bet', 'PNN',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K001//0:R1;R1;C1;|true,K001A/x/0:R_K001A/x;R_K001A/x;C_K001A/x;|true,K002//0:R2;R2;C2;', '46;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bet_PPFN()
    begin
        RunRC(45, 'Bet', 'PPFN',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,K001A/x/0:R_K001A/x;R_K001A/x;C_K001A/x;', '46;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bet_PFN()
    begin
        RunRC(45, 'Bet', 'PFN',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,K001A/x/0:R_K001A/x;R_K001A/x;C_K001A/x;', '46;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Bet_PLP()
    begin
        RunRC(45, 'Bet', 'PLP',
            'K001A/x/0:R_;A_;a_K001A/x;R_K001A/x;',
            'true,K001//0:R1;R1;C1;|true,K045//0:R40-45;C_;R45;R45;C45;|true,K044//0:R44;R44;C44;', '46;K001A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Mid_P()
    begin
        RunRC(45, 'Mid', 'P',
            'K023A/x/0:R_;A_;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;', '46;K023A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Mid_PNN()
    begin
        RunRC(45, 'Mid', 'PNN',
            'K023A/x/0:R_;A_;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|true,K023A/x/0:R_K023A/x;R_K023A/x;C_K023A/x;|true,K002//0:R2;R2;C2;', '46;K023A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Mid_PPFN()
    begin
        RunRC(45, 'Mid', 'PPFN',
            'K023A/x/0:R_;A_;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,K023A/x/0:R_K023A/x;R_K023A/x;C_K023A/x;', '46;K023A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Mid_PFN()
    begin
        RunRC(45, 'Mid', 'PFN',
            'K023A/x/0:R_;A_;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,K023A/x/0:R_K023A/x;R_K023A/x;C_K023A/x;', '46;K023A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Mid_PLP()
    begin
        RunRC(45, 'Mid', 'PLP',
            'K023A/x/0:R_;A_;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|true,K045//0:R40-45;C_;R45;R45;C45;|true,K044//0:R44;R44;C44;', '46;K023A/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Aft_P()
    begin
        RunRC(45, 'Aft', 'P',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;', '46;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Aft_PNN()
    begin
        RunRC(45, 'Aft', 'PNN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,Z9/x/0:R_Z9/x;R_Z9/x;C_Z9/x;|true,K002//0:R2;R2;C2;', '46;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Aft_PPFN()
    begin
        RunRC(45, 'Aft', 'PPFN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,Z9/x/0:R_Z9/x;R_Z9/x;C_Z9/x;', '46;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Aft_PFN()
    begin
        RunRC(45, 'Aft', 'PFN',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,Z9/x/0:R_Z9/x;R_Z9/x;C_Z9/x;', '46;Z9/1/x/0');
    end;

    [Test]
    procedure p_RC_45_Aft_PLP()
    begin
        RunRC(45, 'Aft', 'PLP',
            'Z9/x/0:R_;A_;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,Z9/x/0:R40-45;R_Z9/x;C_;R_Z9/x;R_Z9/x;C_Z9/x;|true,K045//0:R45;R45;C45;', '46;Z9/1/x/0');
    end;

    [Test]
    procedure p_NRC_1_Bef_P()
    begin
        RunNRC(1, 'Bef', 'P',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;', '2;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Bef_PNN()
    begin
        RunNRC(1, 'Bef', 'PNN',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,A1/x/4:R_A1/x;R_A1/x;C_A1/x;|true,/new/4:W1_K001;C_/new;', '2;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Bef_PPFN()
    begin
        RunNRC(1, 'Bef', 'PPFN',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,A1/x/4:R_A1/x;R_A1/x;C_A1/x;', '2;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Bef_PFN()
    begin
        RunNRC(1, 'Bef', 'PFN',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,A1/x/4:R_A1/x;R_A1/x;C_A1/x;', '2;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Bef_PLP()
    begin
        RunNRC(1, 'Bef', 'PLP',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K001//0:R1;R1;C1;|true,A1/x/4:W1_K001;C_/new;R_A1/x;R_A1/x;C_A1/x;|true,K001//0:R1;R1;C1;', '2;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Aft_P()
    begin
        RunNRC(1, 'Aft', 'P',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;', '2;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Aft_PNN()
    begin
        RunNRC(1, 'Aft', 'PNN',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;|true,/new/4:W1_Z9;C_/new;', '2;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Aft_PPFN()
    begin
        RunNRC(1, 'Aft', 'PPFN',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;', '2;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Aft_PFN()
    begin
        RunNRC(1, 'Aft', 'PFN',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;', '2;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_1_Aft_PLP()
    begin
        RunNRC(1, 'Aft', 'PLP',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K001//0:R1;R1;C1;|true,Z9/x/4:W1_Z9;C_/new;R_Z9/x;R_Z9/x;C_Z9/x;|true,K001//0:R1;R1;C1;', '2;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bef_P()
    begin
        RunNRC(3, 'Bef', 'P',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;', '4;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bef_PNN()
    begin
        RunNRC(3, 'Bef', 'PNN',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,A1/x/4:R_A1/x;R_A1/x;C_A1/x;|true,/new/4:W1_K003;C_/new;', '4;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bef_PPFN()
    begin
        RunNRC(3, 'Bef', 'PPFN',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,K002//0:R2;R2;C2;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bef_PFN()
    begin
        RunNRC(3, 'Bef', 'PFN',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bef_PLP()
    begin
        RunNRC(3, 'Bef', 'PLP',
            'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;',
            'true,K003//0:R3;R3;C3;|true,A1/x/4:W1_K003;C_/new;R_A1/x;R_A1/x;C_A1/x;|true,K003//0:R3;R3;C3;', '4;A1/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bet_P()
    begin
        RunNRC(3, 'Bet', 'P',
            'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;', '4;K001A/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bet_PNN()
    begin
        RunNRC(3, 'Bet', 'PNN',
            'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;|true,/new/4:W1_K003;C_/new;', '4;K001A/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bet_PPFN()
    begin
        RunNRC(3, 'Bet', 'PPFN',
            'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K002//0:R2;R2;C2;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;K001A/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bet_PFN()
    begin
        RunNRC(3, 'Bet', 'PFN',
            'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;K001A/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Bet_PLP()
    begin
        RunNRC(3, 'Bet', 'PLP',
            'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;',
            'true,K003//0:R3;R3;C3;|true,K001A/x/4:W1_K003;C_/new;R_K001A/x;R_K001A/x;C_K001A/x;|true,K003//0:R3;R3;C3;', '4;K001A/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Aft_P()
    begin
        RunNRC(3, 'Aft', 'P',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;', '4;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Aft_PNN()
    begin
        RunNRC(3, 'Aft', 'PNN',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;|true,/new/4:W1_Z9;C_/new;', '4;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Aft_PPFN()
    begin
        RunNRC(3, 'Aft', 'PPFN',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,K002//0:R2;R2;C2;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Aft_PFN()
    begin
        RunNRC(3, 'Aft', 'PFN',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '4;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_3_Aft_PLP()
    begin
        RunNRC(3, 'Aft', 'PLP',
            'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;',
            'true,K003//0:R3;R3;C3;|true,Z9/x/4:W1_Z9;C_/new;R_Z9/x;R_Z9/x;C_Z9/x;|true,K003//0:R3;R3;C3;', '4;Z9/1/x/4');
    end;

    [Test]
    procedure p_NRC_30_M30_P()
    begin
        RunNRC(30, 'M30', 'P',
            'K015A/x/4:R_/new;A_/new;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;', '31;K015A/1/x/4');
    end;

    [Test]
    procedure p_NRC_30_M30_PNN()
    begin
        RunNRC(30, 'M30', 'PNN',
            'K015A/x/4:R_/new;A_/new;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K015A/x/4:R_K015A/x;R_K015A/x;C_K015A/x;|true,/new/4:W1_K030;C_/new;', '31;K015A/1/x/4');
    end;

    [Test]
    procedure p_NRC_30_M30_PPFN()
    begin
        RunNRC(30, 'M30', 'PPFN',
            'K015A/x/4:R_/new;A_/new;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K029//0:R29;R29;C29;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '31;K015A/1/x/4');
    end;

    [Test]
    procedure p_NRC_30_M30_PFN()
    begin
        RunNRC(30, 'M30', 'PFN',
            'K015A/x/4:R_/new;A_/new;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K001//0:R1;R1;C1;|true,K002//0:R2;R2;C2;', '31;K015A/1/x/4');
    end;

    [Test]
    procedure p_NRC_30_M30_PLP()
    begin
        RunNRC(30, 'M30', 'PLP',
            'K015A/x/4:R_/new;A_/new;a_K015A/x;R_K015A/x;',
            'true,K030//0:R30;R30;C30;|true,K015A/x/4:W1_K030;C_/new;R_K015A/x;R_K015A/x;C_K015A/x;|true,K030//0:R30;R30;C30;', '31;K015A/1/x/4');
    end;

    [Test]
    procedure p_NRC_45_Mid_P()
    begin
        RunNRC(45, 'Mid', 'P',
            'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;', '46;K023A/1/x/4');
    end;

    [Test]
    procedure p_NRC_45_Mid_PNN()
    begin
        RunNRC(45, 'Mid', 'PNN',
            'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|true,K023A/x/4:R_K023A/x;R_K023A/x;C_K023A/x;|true,K002//0:R2;R2;C2;', '46;K023A/1/x/4');
    end;

    [Test]
    procedure p_NRC_45_Mid_PPFN()
    begin
        RunNRC(45, 'Mid', 'PPFN',
            'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|false,K001//0:|true,K001//0:|true,K023A/x/4:R_K023A/x;R_K023A/x;C_K023A/x;', '46;K023A/1/x/4');
    end;

    [Test]
    procedure p_NRC_45_Mid_PFN()
    begin
        RunNRC(45, 'Mid', 'PFN',
            'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|true,K001//0:|true,K023A/x/4:R_K023A/x;R_K023A/x;C_K023A/x;', '46;K023A/1/x/4');
    end;

    [Test]
    procedure p_NRC_45_Mid_PLP()
    begin
        RunNRC(45, 'Mid', 'PLP',
            'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;',
            'true,K001//0:R1;R1;C1;|true,K045//0:R40-45;W1_K045;C_/new;R45;R45;C45;|true,K044//0:R44;R44;C44;', '46;K023A/1/x/4');
    end;
}
