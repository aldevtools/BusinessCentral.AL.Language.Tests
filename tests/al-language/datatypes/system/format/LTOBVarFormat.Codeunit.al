// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: blank option members as an Option variable: " ", "" and an unquoted empty member at the first, middle and last position and combinations of two blanks.
//        Evaluate (boolean and statement form, format 0, 2 and 9), Format of every ordinal, the member name forms O::" " and O::"", comparisons and StrSubstNo.
//        Observed on a real BC; each cell is an observation name and the text BC produced.
// BC versions: 27, 28, 29

codeunit 56325 "LT OB Var Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Desc(T: Text): Text
    var
        i: Integer;
        Code: Integer;
        R: Text;
    begin
        R := '[' + T + ']' + Format(StrLen(T));
        if StrLen(T) > 0 then begin
            R += ':';
            for i := 1 to StrLen(T) do begin
                if i > 4 then
                    break;
                Code := T[i];
                if i > 1 then
                    R += ',';
                R += Format(Code);
            end;
        end;
        exit(R);
    end;

    [Test]
    procedure OptionBlank_FS_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option " ",A,B;
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[ ]1:32');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[ ][ ][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[ ]1:32');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_MS_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A," ",B;
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[ ]1:32');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[ ][ ][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[ ]1:32');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_LS_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B," ";
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[B]1:66');
        Observer.Expect('f2', '[ ]1:32');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[B][B][1][1]');
        Observer.Expect('f2_n', '[ ][ ][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[B]1:66');
        Observer.Expect('de2', '[ ]1:32');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_FQ_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option "",A,B;
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[0]1:48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[0][0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[0]1:48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_MQ_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,"",B;
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[1]1:49');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[1][1][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[1]1:49');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_LQ_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,"";
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[B]1:66');
        Observer.Expect('f2', '[2]1:50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[B][B][1][1]');
        Observer.Expect('f2_n', '[2][2][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[B]1:66');
        Observer.Expect('de2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_FU_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option ,A,B;
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[0]1:48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[0][0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[0]1:48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_MU_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,,B;
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[1]1:49');
        Observer.Expect('f2', '[B]1:66');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[1][1][1][1]');
        Observer.Expect('f2_n', '[B][B][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[1]1:49');
        Observer.Expect('de2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_LU_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,;
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[A]1:65');
        Observer.Expect('f1', '[B]1:66');
        Observer.Expect('f2', '[2]1:50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[A][A][0][0]');
        Observer.Expect('f1_n', '[B][B][1][1]');
        Observer.Expect('f2_n', '[2][2][2][2]');
        Observer.Expect('de0', '[A]1:65');
        Observer.Expect('de1', '[B]1:66');
        Observer.Expect('de2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_QS1_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option " ",A,"";
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[ ]1:32');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[2]1:50');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[ ][ ][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[2][2][2][2]');
        Observer.Expect('de0', '[ ]1:32');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_QS2_Var_Format()
    var
        Observer: Codeunit "Probe Observer";
        O: Option "",A," ";
        Saved: Integer;
    begin
        O := 0;
        Observer.Observe('f0', Desc(Format(O)));
        O := 1;
        Observer.Observe('f1', Desc(Format(O)));
        O := 2;
        Observer.Observe('f2', Desc(Format(O)));
        O := 3;
        Observer.Observe('f3', Desc(Format(O)));
        O := 0;
        Observer.Observe('f0_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 1;
        Observer.Observe('f1_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        O := 2;
        Observer.Observe('f2_n', '[' + Format(O, 0, 0) + '][' + Format(O, 0, 1) + '][' + Format(O, 0, 2) + '][' + Format(O, 0, 9) + ']');
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        O := 0;
        Observer.Observe('de0', Desc(Format(O)));
        O := 1;
        Observer.Observe('de1', Desc(Format(O)));
        O := 2;
        Observer.Observe('de2', Desc(Format(O)));
        GlobalLanguage(Saved);
        Observer.Expect('f0', '[0]1:48');
        Observer.Expect('f1', '[A]1:65');
        Observer.Expect('f2', '[ ]1:32');
        Observer.Expect('f3', '[3]1:51');
        Observer.Expect('f0_n', '[0][0][0][0]');
        Observer.Expect('f1_n', '[A][A][1][1]');
        Observer.Expect('f2_n', '[ ][ ][2][2]');
        Observer.Expect('de0', '[0]1:48');
        Observer.Expect('de1', '[A]1:65');
        Observer.Expect('de2', '[ ]1:32');
        Observer.Verify();
    end;
}
