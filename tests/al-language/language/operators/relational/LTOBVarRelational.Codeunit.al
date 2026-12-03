// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: blank option members as an Option variable: " ", "" and an unquoted empty member at the first, middle and last position and combinations of two blanks.
//        Evaluate (boolean and statement form, format 0, 2 and 9), Format of every ordinal, the member name forms O::" " and O::"", comparisons and StrSubstNo.
//        Observed on a real BC; each cell is an observation name and the text BC produced.
// BC versions: 27, 28, 29

codeunit 56326 "LT OB Var Relational"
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
    procedure OptionBlank_FS_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option " ",A,B;
        T1: Text[1];
    begin
        O := 3;
        O := O::" ";
        Observer.Observe('name_o0', Format(O, 0, 2));
        O := 0;
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := 1;
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := 2;
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o0', '0');
        Observer.Expect('cmp_S_o0', 'Yes');
        Observer.Expect('cmp_S_o1', 'No');
        Observer.Expect('cmp_S_o2', 'No');
        Observer.Expect('blank_o0', 'NoYes');
        Observer.Expect('subst_o0', '[ ]1:32');
        Observer.Expect('t1_o0', '[ ]1:32');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_MS_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A," ",B;
        T1: Text[1];
    begin
        O := 3;
        O := O::" ";
        Observer.Observe('name_o1', Format(O, 0, 2));
        O := 0;
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := 1;
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := 2;
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o1', '1');
        Observer.Expect('cmp_S_o0', 'No');
        Observer.Expect('cmp_S_o1', 'Yes');
        Observer.Expect('cmp_S_o2', 'No');
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[A]1:65');
        Observer.Expect('t1_o0', '[A]1:65');
        Observer.Expect('blank_o1', 'NoYes');
        Observer.Expect('subst_o1', '[ ]1:32');
        Observer.Expect('t1_o1', '[ ]1:32');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_LS_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B," ";
        T1: Text[1];
    begin
        O := 3;
        O := O::" ";
        Observer.Observe('name_o2', Format(O, 0, 2));
        O := 0;
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := 1;
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := 2;
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o2', '2');
        Observer.Expect('cmp_S_o0', 'No');
        Observer.Expect('cmp_S_o1', 'No');
        Observer.Expect('cmp_S_o2', 'Yes');
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[A]1:65');
        Observer.Expect('t1_o0', '[A]1:65');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[B]1:66');
        Observer.Expect('t1_o1', '[B]1:66');
        Observer.Expect('blank_o2', 'NoYes');
        Observer.Expect('subst_o2', '[ ]1:32');
        Observer.Expect('t1_o2', '[ ]1:32');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_FQ_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option "",A,B;
        T1: Text[1];
    begin
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[0]1:48');
        Observer.Expect('t1_o0', '[0]1:48');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_MQ_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,"",B;
        T1: Text[1];
    begin
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[A]1:65');
        Observer.Expect('t1_o0', '[A]1:65');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[1]1:49');
        Observer.Expect('t1_o1', '[1]1:49');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_LQ_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,"";
        T1: Text[1];
    begin
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[A]1:65');
        Observer.Expect('t1_o0', '[A]1:65');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[B]1:66');
        Observer.Expect('t1_o1', '[B]1:66');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[2]1:50');
        Observer.Expect('t1_o2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_FU_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option ,A,B;
        T1: Text[1];
    begin
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[0]1:48');
        Observer.Expect('t1_o0', '[0]1:48');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_MU_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,,B;
        T1: Text[1];
    begin
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[A]1:65');
        Observer.Expect('t1_o0', '[A]1:65');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[1]1:49');
        Observer.Expect('t1_o1', '[1]1:49');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_LU_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,;
        T1: Text[1];
    begin
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[A]1:65');
        Observer.Expect('t1_o0', '[A]1:65');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[B]1:66');
        Observer.Expect('t1_o1', '[B]1:66');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[2]1:50');
        Observer.Expect('t1_o2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_QS1_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option " ",A,"";
        T1: Text[1];
    begin
        O := 3;
        O := O::" ";
        Observer.Observe('name_o0', Format(O, 0, 2));
        O := 0;
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := 1;
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := 2;
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o0', '0');
        Observer.Expect('cmp_S_o0', 'Yes');
        Observer.Expect('cmp_S_o1', 'No');
        Observer.Expect('cmp_S_o2', 'No');
        Observer.Expect('blank_o0', 'NoYes');
        Observer.Expect('subst_o0', '[ ]1:32');
        Observer.Expect('t1_o0', '[ ]1:32');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[2]1:50');
        Observer.Expect('t1_o2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure OptionBlank_QS2_Var_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Option "",A," ";
        T1: Text[1];
    begin
        O := 3;
        O := O::" ";
        Observer.Observe('name_o2', Format(O, 0, 2));
        O := 0;
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := 1;
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := 2;
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := 0;
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := 1;
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := 2;
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o2', '2');
        Observer.Expect('cmp_S_o0', 'No');
        Observer.Expect('cmp_S_o1', 'No');
        Observer.Expect('cmp_S_o2', 'Yes');
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[0]1:48');
        Observer.Expect('t1_o0', '[0]1:48');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoYes');
        Observer.Expect('subst_o2', '[ ]1:32');
        Observer.Expect('t1_o2', '[ ]1:32');
        Observer.Verify();
    end;
}
