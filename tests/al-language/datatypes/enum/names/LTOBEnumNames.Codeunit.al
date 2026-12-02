// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: blank enum values (" " and "" names, with and without a Caption) at the first, middle and last position: Names(), Ordinals(), FromInteger, Format with every format number,
//        Evaluate (boolean and statement form, format 0, 2 and 9) and the error text of a rejected name.
// BC versions: 27, 28, 29

codeunit 56323 "LT OB Enum Names"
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
    procedure EnumBlank_FS_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum FS".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FS".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FS".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[ ][A][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FS_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS";
        T1: Text[1];
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o0', Format(O.AsInteger()));
        O := Enum::"LT OB Enum FS".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum FS".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum FS".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum FS".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum FS".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum FS".FromInteger(2);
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
    procedure EnumBlank_FSCap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum FS Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FS Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[ ][A][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FSCap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FS Cap";
        T1: Text;
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o0', Format(O.AsInteger()));
        O := Enum::"LT OB Enum FS Cap".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum FS Cap".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum FS Cap".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum FS Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum FS Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum FS Cap".FromInteger(2);
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o0', '0');
        Observer.Expect('cmp_S_o0', 'Yes');
        Observer.Expect('cmp_S_o1', 'No');
        Observer.Expect('cmp_S_o2', 'No');
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('t1_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MS_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum MS".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MS".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MS".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][ ][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MS_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS";
        T1: Text[1];
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o1', Format(O.AsInteger()));
        O := Enum::"LT OB Enum MS".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum MS".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum MS".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum MS".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum MS".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum MS".FromInteger(2);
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
    procedure EnumBlank_MSCap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum MS Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MS Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][ ][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MSCap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MS Cap";
        T1: Text;
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o1', Format(O.AsInteger()));
        O := Enum::"LT OB Enum MS Cap".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum MS Cap".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum MS Cap".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum MS Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum MS Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum MS Cap".FromInteger(2);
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
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[Cap1]4:67,97,112,49');
        Observer.Expect('t1_o1', '[Cap1]4:67,97,112,49');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LS_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum LS".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LS".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LS".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][B][ ]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LS_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS";
        T1: Text[1];
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o2', Format(O.AsInteger()));
        O := Enum::"LT OB Enum LS".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum LS".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum LS".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum LS".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum LS".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum LS".FromInteger(2);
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
    procedure EnumBlank_LSCap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum LS Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LS Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][B][ ]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LSCap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LS Cap";
        T1: Text;
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o2', Format(O.AsInteger()));
        O := Enum::"LT OB Enum LS Cap".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum LS Cap".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum LS Cap".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum LS Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum LS Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum LS Cap".FromInteger(2);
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
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[Cap2]4:67,97,112,50');
        Observer.Expect('t1_o2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FQ_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum FQ".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FQ".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FQ".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[][A][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FQ_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ";
        T1: Text[1];
    begin
        O := Enum::"LT OB Enum FQ".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum FQ".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum FQ".FromInteger(2);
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
    procedure EnumBlank_FQCap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum FQ Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[][A][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_FQCap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum FQ Cap";
        T1: Text;
    begin
        O := Enum::"LT OB Enum FQ Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum FQ Cap".FromInteger(2);
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('t1_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MQ_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum MQ".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MQ".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MQ".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MQ_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ";
        T1: Text[1];
    begin
        O := Enum::"LT OB Enum MQ".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum MQ".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum MQ".FromInteger(2);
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
    procedure EnumBlank_MQCap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum MQ Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][][B]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_MQCap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum MQ Cap";
        T1: Text;
    begin
        O := Enum::"LT OB Enum MQ Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum MQ Cap".FromInteger(2);
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[A]1:65');
        Observer.Expect('t1_o0', '[A]1:65');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[Cap1]4:67,97,112,49');
        Observer.Expect('t1_o1', '[Cap1]4:67,97,112,49');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[B]1:66');
        Observer.Expect('t1_o2', '[B]1:66');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LQ_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum LQ".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LQ".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LQ".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][B][]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LQ_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ";
        T1: Text[1];
    begin
        O := Enum::"LT OB Enum LQ".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum LQ".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum LQ".FromInteger(2);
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
    procedure EnumBlank_LQCap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum LQ Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[A][B][]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_LQCap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum LQ Cap";
        T1: Text;
    begin
        O := Enum::"LT OB Enum LQ Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum LQ Cap".FromInteger(2);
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
        Observer.Expect('subst_o2', '[Cap2]4:67,97,112,50');
        Observer.Expect('t1_o2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS1_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum QS1".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS1".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS1".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[ ][A][]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS1_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1";
        T1: Text[1];
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o0', Format(O.AsInteger()));
        O := Enum::"LT OB Enum QS1".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum QS1".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum QS1".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum QS1".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum QS1".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum QS1".FromInteger(2);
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
    procedure EnumBlank_QS1Cap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1 Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[ ][A][]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS1Cap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS1 Cap";
        T1: Text;
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o0', Format(O.AsInteger()));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum QS1 Cap".FromInteger(2);
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o0', '0');
        Observer.Expect('cmp_S_o0', 'Yes');
        Observer.Expect('cmp_S_o1', 'No');
        Observer.Expect('cmp_S_o2', 'No');
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('t1_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[Cap2]4:67,97,112,50');
        Observer.Expect('t1_o2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS2_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum QS2".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS2".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS2".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[][A][ ]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS2_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2";
        T1: Text[1];
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o2', Format(O.AsInteger()));
        O := Enum::"LT OB Enum QS2".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum QS2".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum QS2".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum QS2".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum QS2".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum QS2".FromInteger(2);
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

    [Test]
    procedure EnumBlank_QS2Cap_Names()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2 Cap";
        k: Text;
        Ord: Integer;
        NamesText: Text;
        OrdText: Text;
    begin
        foreach k in O.Names() do
            NamesText += '[' + k + ']';
        Observer.Observe('names', NamesText);
        Observer.Observe('names_count', Format(O.Names().Count()));
        foreach Ord in O.Ordinals() do
            OrdText += Format(Ord) + ',';
        Observer.Observe('ordinals', OrdText);
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(0);
        Observer.Observe('as_int_0', Format(O.AsInteger()));
        Observer.Observe('fmt9_0', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(1);
        Observer.Observe('as_int_1', Format(O.AsInteger()));
        Observer.Observe('fmt9_1', Desc(Format(O, 0, 9)));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(2);
        Observer.Observe('as_int_2', Format(O.AsInteger()));
        Observer.Observe('fmt9_2', Desc(Format(O, 0, 9)));
        Observer.Expect('names', '[][A][ ]');
        Observer.Expect('names_count', '3');
        Observer.Expect('ordinals', '0,1,2,');
        Observer.Expect('as_int_0', '0');
        Observer.Expect('fmt9_0', '[0]1:48');
        Observer.Expect('as_int_1', '1');
        Observer.Expect('fmt9_1', '[1]1:49');
        Observer.Expect('as_int_2', '2');
        Observer.Expect('fmt9_2', '[2]1:50');
        Observer.Verify();
    end;

    [Test]
    procedure EnumBlank_QS2Cap_NamesCompare()
    var
        Observer: Codeunit "Probe Observer";
        O: Enum "LT OB Enum QS2 Cap";
        T1: Text;
    begin
        O := O::A;
        O := O::" ";
        Observer.Observe('name_o2', Format(O.AsInteger()));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(0);
        Observer.Observe('cmp_S_o0', Format(O = O::" "));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(1);
        Observer.Observe('cmp_S_o1', Format(O = O::" "));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(2);
        Observer.Observe('cmp_S_o2', Format(O = O::" "));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(0);
        Observer.Observe('blank_o0', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o0', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o0', Desc(T1));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(1);
        Observer.Observe('blank_o1', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o1', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o1', Desc(T1));
        O := Enum::"LT OB Enum QS2 Cap".FromInteger(2);
        Observer.Observe('blank_o2', Format(Format(O) = '') + Format(Format(O) = ' '));
        Observer.Observe('subst_o2', Desc(StrSubstNo('%1', O)));
        T1 := Format(O);
        Observer.Observe('t1_o2', Desc(T1));
        Observer.Expect('name_o2', '2');
        Observer.Expect('cmp_S_o0', 'No');
        Observer.Expect('cmp_S_o1', 'No');
        Observer.Expect('cmp_S_o2', 'Yes');
        Observer.Expect('blank_o0', 'NoNo');
        Observer.Expect('subst_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('t1_o0', '[Cap0]4:67,97,112,48');
        Observer.Expect('blank_o1', 'NoNo');
        Observer.Expect('subst_o1', '[A]1:65');
        Observer.Expect('t1_o1', '[A]1:65');
        Observer.Expect('blank_o2', 'NoNo');
        Observer.Expect('subst_o2', '[Cap2]4:67,97,112,50');
        Observer.Expect('t1_o2', '[Cap2]4:67,97,112,50');
        Observer.Verify();
    end;
}
