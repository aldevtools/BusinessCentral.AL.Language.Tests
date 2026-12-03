// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70020
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.ToLower, ToUpper, Trim, TrimStart, TrimEnd with and without a character set; culture and unicode behaviour.
// BC versions: 29 (27 and 28 by CI)

codeunit 56957 "LT TxA Case Trim 1 Trim"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Trim_NoArgs()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
        Tab: Text[1];
        Cr: Text[1];
        Lf: Text[1];
        Nbsp: Text[1];
    begin
        Tab[1] := 9;
        Cr[1] := 13;
        Lf[1] := 10;
        Nbsp[1] := 160;
        T := '  abc  ';
        Observer.Observe('trim', '[' + T.Trim() + ']');
        Observer.Observe('trimstart', '[' + T.TrimStart(' ') + ']');
        Observer.Observe('trimend', '[' + T.TrimEnd(' ') + ']');
        Observer.Observe('trim_empty', '[' + E.Trim() + ']');
        Observer.Observe('trim_blank', '[' + '    '.Trim() + ']');
        Observer.Observe('trim_inner', '[' + ' a b '.Trim() + ']');
        Observer.Observe('trim_tab', Format(StrLen((Tab + 'a' + Tab).Trim())));
        Observer.Observe('trim_crlf', Format(StrLen((Cr + Lf + 'a' + Cr + Lf).Trim())));
        Observer.Observe('trim_nbsp', Format(StrLen((Nbsp + 'a' + Nbsp).Trim())));
        Observer.Observe('trim_lit', '[' + '  x '.Trim() + ']');
        Observer.Observe('trim_no_ws', '[' + 'abc'.Trim() + ']');
        Observer.Observe('trim_only_tab', Format(StrLen(Tab.Trim())));
        Observer.Observe('trim_only_nbsp', Format(StrLen(Nbsp.Trim())));
        Observer.Expect('trim', '[abc]');
        Observer.Expect('trimstart', '[abc  ]');
        Observer.Expect('trimend', '[  abc]');
        Observer.Expect('trim_empty', '[]');
        Observer.Expect('trim_blank', '[]');
        Observer.Expect('trim_inner', '[a b]');
        Observer.Expect('trim_tab', '1');
        Observer.Expect('trim_crlf', '1');
        Observer.Expect('trim_nbsp', '1');
        Observer.Expect('trim_lit', '[x]');
        Observer.Expect('trim_no_ws', '[abc]');
        Observer.Expect('trim_only_tab', '0');
        Observer.Expect('trim_only_nbsp', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Trim_Whitespace_Kinds()
    var
        Observer: Codeunit "Probe Observer";
        Ch: Text[1];
        Code: Integer;
        Codes: List of [Integer];
    begin
        Codes.AddRange(9, 10, 11, 12, 13, 28, 29, 30, 31, 32);
        Codes.AddRange(133, 160, 5760, 8192, 8203, 8232, 8233, 8239, 12288, 65279);
        foreach Code in Codes do begin
            Ch[1] := Code;
            Observer.Observe('trim_code_' + Format(Code), Format(StrLen((Ch + 'a' + Ch).Trim())));
        end;
        Observer.Expect('trim_code_9', '1');
        Observer.Expect('trim_code_10', '1');
        Observer.Expect('trim_code_11', '1');
        Observer.Expect('trim_code_12', '1');
        Observer.Expect('trim_code_13', '1');
        Observer.Expect('trim_code_28', '3');
        Observer.Expect('trim_code_29', '3');
        Observer.Expect('trim_code_30', '3');
        Observer.Expect('trim_code_31', '3');
        Observer.Expect('trim_code_32', '1');
        Observer.Expect('trim_code_133', '1');
        Observer.Expect('trim_code_160', '1');
        Observer.Expect('trim_code_5760', '1');
        Observer.Expect('trim_code_8192', '1');
        Observer.Expect('trim_code_8203', '3');
        Observer.Expect('trim_code_8232', '1');
        Observer.Expect('trim_code_8233', '1');
        Observer.Expect('trim_code_8239', '1');
        Observer.Expect('trim_code_12288', '1');
        Observer.Expect('trim_code_65279', '3');
        Observer.Verify();
    end;
}
