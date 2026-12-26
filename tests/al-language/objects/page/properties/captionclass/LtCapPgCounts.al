// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own tables and pages of LtCapPgCountObjects.al, log 97721
// How often the CaptionClass expression of a field runs at a page open, by the controls of the page
// Each assert names its cell: Cnt_<page>_<way>. A, B, D = expression fields; e = runs with a blank record, r = with the row.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// The *_EmptyTable tests are the same cells over a source table with no row.
// BC versions: 27.0+

codeunit 97806 "LT CapPg Run Counts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CapPg Log";
        Out: Text;
        EmptyTable: Boolean;

    [Test]
    [HandlerFunctions('RdC1H,RdC3H,RdC8H')]
    procedure CardPage_Open_RunsByFieldControls()
    begin
        OpenC0('V');
        Check('OBS|A e=6 B e=6', 'Cnt_C0_V');
        OpenC0('E');
        Check('OBS|A e=6 B e=6', 'Cnt_C0_E');
        OpenC1('V');
        Check('OBS|A e=7 B e=7 A r=1', 'Cnt_C1_V');
        OpenC1('E');
        Check('OBS|A e=7 B e=7 A r=1', 'Cnt_C1_E');
        OpenC1('N');
        Check('OBS|A e=8 B e=7', 'Cnt_C1_N');
        OpenC1('T');
        Check('OBS|A e=8 B e=7 A r=1', 'Cnt_C1_T');
        OpenC1('M');
        Check('OBS|A e=9 B e=7 A r=1', 'Cnt_C1_M');
        OpenC3('V');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3_V');
        OpenC3('E');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3_E');
        OpenC3('N');
        Check('OBS|A e=10 B e=10', 'Cnt_C3_N');
        OpenC3('T');
        Check('OBS|A e=10 B e=10 A r=1 B r=1', 'Cnt_C3_T');
        OpenC3('M');
        Check('OBS|A e=11 B e=11 A r=1 B r=1', 'Cnt_C3_M');
        OpenC8('V');
        Check('OBS|A e=14 B e=14 A r=1 B r=1', 'Cnt_C8_V');
        OpenC8('E');
        Check('OBS|A e=14 B e=14 A r=1 B r=1', 'Cnt_C8_E');
        OpenC8('N');
        Check('OBS|A e=15 B e=15', 'Cnt_C8_N');
        OpenC8('T');
        Check('OBS|A e=15 B e=15 A r=1 B r=1', 'Cnt_C8_T');
        OpenC8('M');
        Check('OBS|A e=16 B e=16 A r=1 B r=1', 'Cnt_C8_M');
        OpenC3None('V');
        Check('OBS|A e=9 B e=9', 'Cnt_C3None_V');
        OpenC3None('E');
        Check('OBS|A e=9 B e=9', 'Cnt_C3None_E');
    end;

    [Test]
    [HandlerFunctions('RdC3ActH')]
    procedure CardPage_Open_RunsWithAction()
    begin
        OpenC1Act('V');
        Check('OBS|A e=7 B e=7 A r=1', 'Cnt_C1Act_V');
        OpenC1Act('E');
        Check('OBS|A e=7 B e=7 A r=1', 'Cnt_C1Act_E');
        OpenC3Act('V');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3Act_V');
        OpenC3Act('E');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3Act_E');
        OpenC3Act('N');
        Check('OBS|A e=10 B e=10', 'Cnt_C3Act_N');
        OpenC3Act('T');
        Check('OBS|A e=10 B e=10 A r=1 B r=1', 'Cnt_C3Act_T');
        OpenC3Act('M');
        Check('OBS|A e=11 B e=11 A r=1 B r=1', 'Cnt_C3Act_M');
        OpenC8Act('V');
        Check('OBS|A e=14 B e=14 A r=1 B r=1', 'Cnt_C8Act_V');
        OpenC8Act('E');
        Check('OBS|A e=14 B e=14 A r=1 B r=1', 'Cnt_C8Act_E');
    end;

    [Test]
    [HandlerFunctions('RdC1H,RdC3H,RdC8H')]
    procedure CardPage_Open_RunsByFieldControls_EmptyTable()
    begin
        EmptyTable := true;
        OpenC0('V');
        Check('OBS|A e=6 B e=6', 'Cnt_C0_V_Empty');
        OpenC0('E');
        Check('OBS|A e=6 B e=6', 'Cnt_C0_E_Empty');
        OpenC1('V');
        Check('OBS|A e=8 B e=7', 'Cnt_C1_V_Empty');
        OpenC1('E');
        Check('OBS|A e=9 B e=7', 'Cnt_C1_E_Empty');
        OpenC1('N');
        Check('OBS|A e=8 B e=7', 'Cnt_C1_N_Empty');
        OpenC1('T');
        Check('OBS|A e=10 B e=7', 'Cnt_C1_T_Empty');
        OpenC1('M');
        Check('OBS|A e=11 B e=7', 'Cnt_C1_M_Empty');
        OpenC3('V');
        Check('OBS|A e=10 B e=10', 'Cnt_C3_V_Empty');
        OpenC3('E');
        Check('OBS|A e=11 B e=11', 'Cnt_C3_E_Empty');
        OpenC3('N');
        Check('OBS|A e=10 B e=10', 'Cnt_C3_N_Empty');
        OpenC3('T');
        Check('OBS|A e=12 B e=12', 'Cnt_C3_T_Empty');
        OpenC3('M');
        Check('OBS|A e=13 B e=13', 'Cnt_C3_M_Empty');
        OpenC8('V');
        Check('OBS|A e=15 B e=15', 'Cnt_C8_V_Empty');
        OpenC8('E');
        Check('OBS|A e=16 B e=16', 'Cnt_C8_E_Empty');
        OpenC8('N');
        Check('OBS|A e=15 B e=15', 'Cnt_C8_N_Empty');
        OpenC8('T');
        Check('OBS|A e=17 B e=17', 'Cnt_C8_T_Empty');
        OpenC8('M');
        Check('OBS|A e=18 B e=18', 'Cnt_C8_M_Empty');
        OpenC3None('V');
        Check('OBS|A e=9 B e=9', 'Cnt_C3None_V_Empty');
        OpenC3None('E');
        Check('OBS|A e=9 B e=9', 'Cnt_C3None_E_Empty');
    end;

    [Test]
    [HandlerFunctions('RdC3ActH')]
    procedure CardPage_Open_RunsWithAction_EmptyTable()
    begin
        EmptyTable := true;
        OpenC1Act('V');
        Check('OBS|A e=8 B e=7', 'Cnt_C1Act_V_Empty');
        OpenC1Act('E');
        Check('OBS|A e=9 B e=7', 'Cnt_C1Act_E_Empty');
        OpenC3Act('V');
        Check('OBS|A e=10 B e=10', 'Cnt_C3Act_V_Empty');
        OpenC3Act('E');
        Check('OBS|A e=11 B e=11', 'Cnt_C3Act_E_Empty');
        OpenC3Act('N');
        Check('OBS|A e=10 B e=10', 'Cnt_C3Act_N_Empty');
        OpenC3Act('T');
        Check('OBS|A e=12 B e=12', 'Cnt_C3Act_T_Empty');
        OpenC3Act('M');
        Check('OBS|A e=13 B e=13', 'Cnt_C3Act_M_Empty');
        OpenC8Act('V');
        Check('OBS|A e=15 B e=15', 'Cnt_C8Act_V_Empty');
        OpenC8Act('E');
        Check('OBS|A e=16 B e=16', 'Cnt_C8Act_E_Empty');
    end;

    local procedure OpenC0(Way: Text)
    var
        P: TestPage "LT CapPg C0";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC0(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC0(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC0(var P: TestPage "LT CapPg C0")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC1(Way: Text)
    var
        P: TestPage "LT CapPg C1";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC1(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC1(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdC1(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg C1");
                    RdC1(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg C1");
                end;
        end;
    end;

    [ModalPageHandler]
    procedure RdC1H(var P: TestPage "LT CapPg C1")
    begin
        RdC1(P);
    end;

    local procedure RdC1(var P: TestPage "LT CapPg C1")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3(Way: Text)
    var
        P: TestPage "LT CapPg C3";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdC3(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg C3");
                    RdC3(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg C3");
                end;
        end;
    end;

    [ModalPageHandler]
    procedure RdC3H(var P: TestPage "LT CapPg C3")
    begin
        RdC3(P);
    end;

    local procedure RdC3(var P: TestPage "LT CapPg C3")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC8(Way: Text)
    var
        P: TestPage "LT CapPg C8";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC8(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC8(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdC8(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg C8");
                    RdC8(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg C8");
                end;
        end;
    end;

    [ModalPageHandler]
    procedure RdC8H(var P: TestPage "LT CapPg C8")
    begin
        RdC8(P);
    end;

    local procedure RdC8(var P: TestPage "LT CapPg C8")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3None(Way: Text)
    var
        P: TestPage "LT CapPg C3None";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3None(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3None(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC3None(var P: TestPage "LT CapPg C3None")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC1Act(Way: Text)
    var
        P: TestPage "LT CapPg C1Act";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC1Act(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC1Act(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC1Act(var P: TestPage "LT CapPg C1Act")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3Act(Way: Text)
    var
        P: TestPage "LT CapPg C3Act";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3Act(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3Act(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdC3Act(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg C3Act");
                    RdC3Act(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg C3Act");
                end;
        end;
    end;

    [ModalPageHandler]
    procedure RdC3ActH(var P: TestPage "LT CapPg C3Act")
    begin
        RdC3Act(P);
    end;

    local procedure RdC3Act(var P: TestPage "LT CapPg C3Act")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC8Act(Way: Text)
    var
        P: TestPage "LT CapPg C8Act";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC8Act(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC8Act(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC8Act(var P: TestPage "LT CapPg C8Act")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure Init()
    var
        R: Record "LT CapPg Row";
        L: Record "LT CapPg Line";
        C1: Record "LT CapPg Cnt 1";
        C2: Record "LT CapPg Cnt 2";
        C3: Record "LT CapPg Cnt 3";
    begin
        GlobalLanguage(1033);
        R.DeleteAll();
        R."No." := 'A';
        if not EmptyTable then
            R.Insert();
        L.DeleteAll();
        L."No." := 'A';
        if not EmptyTable then
            L.Insert();
        C1.DeleteAll();
        C1."No." := 'A';
        if not EmptyTable then
            C1.Insert();
        C2.DeleteAll();
        C2."No." := 'A';
        if not EmptyTable then
            C2.Insert();
        C3.DeleteAll();
        C3."No." := 'A';
        if not EmptyTable then
            C3.Insert();
        Commit();
        SelectLatestVersion();
        Log.Take();
        Log.TakeRuns();
        Out := 'OBS';
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, DelChr(Out, '>', ' '), Cell);
    end;
}
