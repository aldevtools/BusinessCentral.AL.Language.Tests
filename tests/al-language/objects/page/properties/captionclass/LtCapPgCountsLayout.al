// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own tables and pages of LtCapPgCountObjects.al, log 97721
// How often the CaptionClass expression of a field runs at a page open, by the controls of the page
// Each assert names its cell: Cnt_<page>_<way>. A, B, D = expression fields; e = runs with a blank record, r = with the row.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97728 "LT CapPg Layout Run Counts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CapPg Log";
        Out: Text;

    [Test]
    procedure CardPage_Open_RunsByLayout()
    begin
        OpenC3Grp('V');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3Grp_V');
        OpenC3Grp('E');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3Grp_E');
        OpenC3Var('V');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3Var_V');
        OpenC3Var('E');
        Check('OBS|A e=9 B e=9 A r=1 B r=1', 'Cnt_C3Var_E');
        OpenC3Hid('V');
        Check('OBS|A e=8 B e=8 A r=1 B r=1', 'Cnt_C3Hid_V');
        OpenC3Hid('E');
        Check('OBS|A e=8 B e=8 A r=1 B r=1', 'Cnt_C3Hid_E');
        OpenC3Lines('V');
        Check('OBS|A e=9 B e=9 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 A r=1 B r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1', 'Cnt_C3Lines_V');
        OpenC3Lines('E');
        Check('OBS|A e=9 B e=9 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 A r=1 B r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1', 'Cnt_C3Lines_E');
    end;

    [Test]
    procedure CardPage_Open_RunsByExpressionFields()
    begin
        OpenC3x3('V');
        Check('OBS|A e=9 B e=9 D e=9 A r=1 B r=1 D r=1', 'Cnt_C3x3_V');
        OpenC3x3('E');
        Check('OBS|A e=9 B e=9 D e=9 A r=1 B r=1 D r=1', 'Cnt_C3x3_E');
        OpenC8x3('V');
        Check('OBS|A e=14 B e=14 D e=14 A r=1 B r=1 D r=1', 'Cnt_C8x3_V');
        OpenC8x3('E');
        Check('OBS|A e=14 B e=14 D e=14 A r=1 B r=1 D r=1', 'Cnt_C8x3_E');
        OpenC1x1('V');
        Check('OBS|A e=7 A r=1', 'Cnt_C1x1_V');
        OpenC1x1('E');
        Check('OBS|A e=7 A r=1', 'Cnt_C1x1_E');
        OpenC3x1('V');
        Check('OBS|A e=9 A r=1', 'Cnt_C3x1_V');
        OpenC3x1('E');
        Check('OBS|A e=9 A r=1', 'Cnt_C3x1_E');
        OpenC8x1('V');
        Check('OBS|A e=14 A r=1', 'Cnt_C8x1_V');
        OpenC8x1('E');
        Check('OBS|A e=14 A r=1', 'Cnt_C8x1_E');
    end;

    [Test]
    procedure ListPage_Open_RunsByFieldControls()
    begin
        OpenL1('V');
        Check('OBS|A e=6 B e=6 A r=1', 'Cnt_L1_V');
        OpenL1('E');
        Check('OBS|A e=6 B e=6 A r=1', 'Cnt_L1_E');
        OpenL3('V');
        Check('OBS|A e=8 B e=8 A r=1 B r=1', 'Cnt_L3_V');
        OpenL3('E');
        Check('OBS|A e=8 B e=8 A r=1 B r=1', 'Cnt_L3_E');
        OpenL8('V');
        Check('OBS|A e=13 B e=13 A r=1 B r=1', 'Cnt_L8_V');
        OpenL8('E');
        Check('OBS|A e=13 B e=13 A r=1 B r=1', 'Cnt_L8_E');
    end;

    local procedure OpenC3Grp(Way: Text)
    var
        P: TestPage "LT CapPg C3Grp";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3Grp(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3Grp(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC3Grp(var P: TestPage "LT CapPg C3Grp")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3Var(Way: Text)
    var
        P: TestPage "LT CapPg C3Var";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3Var(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3Var(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC3Var(var P: TestPage "LT CapPg C3Var")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3Hid(Way: Text)
    var
        P: TestPage "LT CapPg C3Hid";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3Hid(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3Hid(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC3Hid(var P: TestPage "LT CapPg C3Hid")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3Lines(Way: Text)
    var
        P: TestPage "LT CapPg C3Lines";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3Lines(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3Lines(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC3Lines(var P: TestPage "LT CapPg C3Lines")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3x3(Way: Text)
    var
        P: TestPage "LT CapPg C3x3";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3x3(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3x3(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC3x3(var P: TestPage "LT CapPg C3x3")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC8x3(Way: Text)
    var
        P: TestPage "LT CapPg C8x3";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC8x3(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC8x3(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC8x3(var P: TestPage "LT CapPg C8x3")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC1x1(Way: Text)
    var
        P: TestPage "LT CapPg C1x1";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC1x1(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC1x1(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC1x1(var P: TestPage "LT CapPg C1x1")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC3x1(Way: Text)
    var
        P: TestPage "LT CapPg C3x1";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC3x1(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC3x1(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC3x1(var P: TestPage "LT CapPg C3x1")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenC8x1(Way: Text)
    var
        P: TestPage "LT CapPg C8x1";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdC8x1(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdC8x1(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdC8x1(var P: TestPage "LT CapPg C8x1")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenL1(Way: Text)
    var
        P: TestPage "LT CapPg L1";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdL1(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdL1(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdL1(var P: TestPage "LT CapPg L1")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenL3(Way: Text)
    var
        P: TestPage "LT CapPg L3";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdL3(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdL3(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdL3(var P: TestPage "LT CapPg L3")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure OpenL8(Way: Text)
    var
        P: TestPage "LT CapPg L8";
    begin
        Init();
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdL8(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdL8(P);
                    P.Close();
                end;
        end;
    end;

    local procedure RdL8(var P: TestPage "LT CapPg L8")
    begin
        Out += '|' + Log.TakeRuns();
    end;

    local procedure Init()
    var
        C1: Record "LT CapPg Cnt 1";
        C2: Record "LT CapPg Cnt 2";
        C3: Record "LT CapPg Cnt 3";
    begin
        GlobalLanguage(1033);
        C1.DeleteAll();
        C1."No." := 'A';
        C1.Insert();
        C2.DeleteAll();
        C2."No." := 'A';
        C2.Insert();
        C3.DeleteAll();
        C3."No." := 'A';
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
