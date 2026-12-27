// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/interface/system.text.barcode-font-provider
// Scope: in-scope
// Fixtures used: Probe Observer (69160); System Application interface "Barcode Font Provider" (IDAutomation1D, Code128).
// Probe: al-runner issue 10541 (outside reporter); measured with a standalone app, same results on BC 27.5, 28.5 and 29.0.
// Facts: the encoded text, asserted as its character codes. "Code Set" None picks the code set from the input; A, B and C call the
//   encoder of that set. An empty input raises an error with "Code Set" None and encodes to start, check and stop with A, B and C.
// BC versions: 27+

codeunit 54506 "LT IDA Code128"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Chr(Code: Integer): Text
    var
        C: Char;
    begin
        C := Code;
        exit(Format(C));
    end;

    local procedure Encode(Input: Text; CodeSet: Option None,A,B,C): Text
    var
        Settings: Record "Barcode Encode Settings" temporary;
        Provider: Interface "Barcode Font Provider";
    begin
        Settings."Code Set" := CodeSet;
        Provider := Enum::"Barcode Font Provider"::IDAutomation1D;
        exit(Provider.EncodeFont(Input, Enum::"Barcode Symbology"::Code128, Settings));
    end;

    [TryFunction]
    local procedure TryEncode(Input: Text; CodeSet: Option None,A,B,C; var Result: Text)
    begin
        Result := Encode(Input, CodeSet);
    end;

    local procedure Cell(CellName: Text; Input: Text; CodeSet: Option None,A,B,C)
    var
        Result: Text;
        Codes: Text;
        i: Integer;
        Code: Integer;
    begin
        if not TryEncode(Input, CodeSet, Result) then begin
            Observer.Observe(CellName, 'error: ' + GetLastErrorText());
            ClearLastError();
            exit;
        end;
        for i := 1 to StrLen(Result) do begin
            Code := Result[i];
            if i > 1 then
                Codes += ' ';
            Codes += Format(Code, 0, 9);
        end;
        Observer.Observe(CellName, Codes);
    end;

    [Test]
    procedure Auto_Digits()
    begin
        Cell('digits1', '1', 0);
        Cell('digits2', '12', 0);
        Cell('digits3', '123', 0);
        Cell('digits4', '1234', 0);
        Cell('digits5', '12345', 0);
        Cell('digits6', '123456', 0);
        Cell('digits7', '1234567', 0);
        Cell('digits10', '0000000000', 0);
        Observer.Expect('digits1', '204 49 50 206');
        Observer.Expect('digits2', '204 49 50 86 206');
        Observer.Expect('digits3', '204 49 50 51 40 206');
        Observer.Expect('digits4', '205 44 66 114 206');
        Observer.Expect('digits5', '205 44 66 200 53 86 206');
        Observer.Expect('digits6', '205 44 66 88 76 206');
        Observer.Expect('digits7', '205 44 66 88 200 55 76 206');
        Observer.Expect('digits10', '205 194 194 194 194 194 34 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_Letters()
    begin
        Cell('upper', 'ABC', 0);
        Cell('lower', 'abc', 0);
        Cell('words', 'Hello World', 0);
        Observer.Expect('upper', '204 65 66 67 33 206');
        Observer.Expect('lower', '204 97 98 99 122 206');
        Observer.Expect('words', '204 72 101 108 108 111 194 87 111 114 108 100 75 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_DigitRunsInside()
    begin
        Cell('mix_run2', 'AB12CD', 0);
        Cell('mix_run4', 'AB1234CD', 0);
        Cell('mix_run5', 'AB12345CD', 0);
        Cell('mix_run6', 'AB123456CD', 0);
        Observer.Expect('mix_run2', '204 65 66 49 50 67 68 201 206');
        Observer.Expect('mix_run4', '204 65 66 199 44 66 200 67 68 202 206');
        Observer.Expect('mix_run5', '204 65 66 49 199 55 77 200 67 68 107 206');
        Observer.Expect('mix_run6', '204 65 66 199 44 66 88 200 67 68 126 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_DigitRunsAtStart()
    begin
        Cell('start_run2', '12AB', 0);
        Cell('start_run3', '123AB', 0);
        Cell('start_run4', '1234AB', 0);
        Cell('start_run5', '12345AB', 0);
        Cell('start_run6', '123456AB', 0);
        Observer.Expect('start_run2', '204 49 50 65 66 115 206');
        Observer.Expect('start_run3', '204 49 50 51 65 66 33 206');
        Observer.Expect('start_run4', '205 44 66 200 65 66 98 206');
        Observer.Expect('start_run5', '205 44 66 200 53 65 66 43 206');
        Observer.Expect('start_run6', '205 44 66 88 200 65 66 124 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_DigitRunsAtEnd()
    begin
        Cell('end_run2', 'AB12', 0);
        Cell('end_run3', 'AB123', 0);
        Cell('end_run4', 'AB1234', 0);
        Cell('end_run5', 'AB12345', 0);
        Cell('end_run6', 'AB123456', 0);
        Observer.Expect('end_run2', '204 65 66 49 50 51 206');
        Observer.Expect('end_run3', '204 65 66 49 50 51 43 206');
        Observer.Expect('end_run4', '204 65 66 199 44 66 202 206');
        Observer.Expect('end_run5', '204 65 66 49 199 55 77 39 206');
        Observer.Expect('end_run6', '204 65 66 199 44 66 88 58 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_Spaces()
    begin
        Cell('empty', '', 0);
        Cell('space', ' ', 0);
        Cell('spaces', 'A  B', 0);
        Cell('digit_space', '1234 5678', 0);
        Observer.Expect('empty', 'error: A call to IDAutomation.Linear.FontEncoder.Code128 failed with this message: Index and length must refer to a location within the string. (Parameter ''length'')');
        Observer.Expect('space', '204 194 33 206');
        Observer.Expect('spaces', '204 65 194 194 66 99 206');
        Observer.Expect('digit_space', '205 44 66 200 194 199 88 110 40 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_Punctuation()
    begin
        Cell('punct', ' !"#$%&''()*+,-./', 0);
        Cell('punct2', ':;<=>?@[\]^_`{|}~', 0);
        Cell('tilde', '~202123', 0);
        Cell('quote_long', 'The quick brown fox jumps over the lazy dog 0123456789 THE QUICK BROWN FOX', 0);
        Observer.Expect('punct', '204 194 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 54 206');
        Observer.Expect('punct2', '204 58 59 60 61 62 63 64 91 92 93 94 95 96 123 124 125 126 102 206');
        Observer.Expect('tilde', '204 126 199 52 53 55 69 206');
        Observer.Expect('quote_long', '204 84 104 101 194 113 117 105 99 107 194 98 114 111 119 110 194 102 111 120 194 106 117 109 112 115 194 111 118 101 114 194 116 104 101 194 108 97 122 121 194 100 111 103 194 199 33 55 77 99 121 200 194 84 72 69 194 81 85 73 67 75 194 66 82 79 87 78 194 70 79 88 74 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_Control()
    begin
        Cell('tab_alone', Chr(9), 0);
        Cell('tab_lower', 'abc' + Chr(9) + 'def', 0);
        Cell('tab_upper', 'ABC' + Chr(9), 0);
        Cell('lower_tab', Chr(9) + 'abc', 0);
        Cell('nul', Chr(0), 0);
        Cell('us', Chr(31), 0);
        Cell('del', Chr(127), 0);
        Observer.Expect('tab_alone', '203 105 105 206');
        Observer.Expect('tab_lower', '204 97 98 99 201 105 200 100 101 102 59 206');
        Observer.Expect('tab_upper', '204 65 66 67 201 105 81 206');
        Observer.Expect('lower_tab', '203 105 200 97 98 99 69 206');
        Observer.Expect('nul', '203 96 96 206');
        Observer.Expect('us', '203 194 206');
        Observer.Expect('del', '204 33 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_Extended()
    begin
        Cell('e_acute', Chr(233), 0);
        Cell('c128', Chr(128), 0);
        Cell('c255', Chr(255), 0);
        Cell('euro', Chr(8364), 0);
        Observer.Expect('e_acute', '205 202 33 206');
        Observer.Expect('c128', '204 33 206');
        Observer.Expect('c255', '205 202 33 206');
        Observer.Expect('euro', '205 202 33 206');
        Observer.Verify();
    end;

    [Test]
    procedure Auto_EveryPrintableChar()
    var
        i: Integer;
        Line: Text;
    begin
        for i := 32 to 126 do
            Cell('c' + Format(i), Chr(i), 0);
        Observer.Expect('c32', '204 194 33 206');
        Observer.Expect('c33', '204 33 34 206');
        Observer.Expect('c34', '204 34 35 206');
        Observer.Expect('c35', '204 35 36 206');
        Observer.Expect('c36', '204 36 37 206');
        Observer.Expect('c37', '204 37 38 206');
        Observer.Expect('c38', '204 38 39 206');
        Observer.Expect('c39', '204 39 40 206');
        Observer.Expect('c40', '204 40 41 206');
        Observer.Expect('c41', '204 41 42 206');
        Observer.Expect('c42', '204 42 43 206');
        Observer.Expect('c43', '204 43 44 206');
        Observer.Expect('c44', '204 44 45 206');
        Observer.Expect('c45', '204 45 46 206');
        Observer.Expect('c46', '204 46 47 206');
        Observer.Expect('c47', '204 47 48 206');
        Observer.Expect('c48', '204 48 49 206');
        Observer.Expect('c49', '204 49 50 206');
        Observer.Expect('c50', '204 50 51 206');
        Observer.Expect('c51', '204 51 52 206');
        Observer.Expect('c52', '204 52 53 206');
        Observer.Expect('c53', '204 53 54 206');
        Observer.Expect('c54', '204 54 55 206');
        Observer.Expect('c55', '204 55 56 206');
        Observer.Expect('c56', '204 56 57 206');
        Observer.Expect('c57', '204 57 58 206');
        Observer.Expect('c58', '204 58 59 206');
        Observer.Expect('c59', '204 59 60 206');
        Observer.Expect('c60', '204 60 61 206');
        Observer.Expect('c61', '204 61 62 206');
        Observer.Expect('c62', '204 62 63 206');
        Observer.Expect('c63', '204 63 64 206');
        Observer.Expect('c64', '204 64 65 206');
        Observer.Expect('c65', '204 65 66 206');
        Observer.Expect('c66', '204 66 67 206');
        Observer.Expect('c67', '204 67 68 206');
        Observer.Expect('c68', '204 68 69 206');
        Observer.Expect('c69', '204 69 70 206');
        Observer.Expect('c70', '204 70 71 206');
        Observer.Expect('c71', '204 71 72 206');
        Observer.Expect('c72', '204 72 73 206');
        Observer.Expect('c73', '204 73 74 206');
        Observer.Expect('c74', '204 74 75 206');
        Observer.Expect('c75', '204 75 76 206');
        Observer.Expect('c76', '204 76 77 206');
        Observer.Expect('c77', '204 77 78 206');
        Observer.Expect('c78', '204 78 79 206');
        Observer.Expect('c79', '204 79 80 206');
        Observer.Expect('c80', '204 80 81 206');
        Observer.Expect('c81', '204 81 82 206');
        Observer.Expect('c82', '204 82 83 206');
        Observer.Expect('c83', '204 83 84 206');
        Observer.Expect('c84', '204 84 85 206');
        Observer.Expect('c85', '204 85 86 206');
        Observer.Expect('c86', '204 86 87 206');
        Observer.Expect('c87', '204 87 88 206');
        Observer.Expect('c88', '204 88 89 206');
        Observer.Expect('c89', '204 89 90 206');
        Observer.Expect('c90', '204 90 91 206');
        Observer.Expect('c91', '204 91 92 206');
        Observer.Expect('c92', '204 92 93 206');
        Observer.Expect('c93', '204 93 94 206');
        Observer.Expect('c94', '204 94 95 206');
        Observer.Expect('c95', '204 95 96 206');
        Observer.Expect('c96', '204 96 97 206');
        Observer.Expect('c97', '204 97 98 206');
        Observer.Expect('c98', '204 98 99 206');
        Observer.Expect('c99', '204 99 100 206');
        Observer.Expect('c100', '204 100 101 206');
        Observer.Expect('c101', '204 101 102 206');
        Observer.Expect('c102', '204 102 103 206');
        Observer.Expect('c103', '204 103 104 206');
        Observer.Expect('c104', '204 104 105 206');
        Observer.Expect('c105', '204 105 106 206');
        Observer.Expect('c106', '204 106 107 206');
        Observer.Expect('c107', '204 107 108 206');
        Observer.Expect('c108', '204 108 109 206');
        Observer.Expect('c109', '204 109 110 206');
        Observer.Expect('c110', '204 110 111 206');
        Observer.Expect('c111', '204 111 112 206');
        Observer.Expect('c112', '204 112 113 206');
        Observer.Expect('c113', '204 113 114 206');
        Observer.Expect('c114', '204 114 115 206');
        Observer.Expect('c115', '204 115 116 206');
        Observer.Expect('c116', '204 116 117 206');
        Observer.Expect('c117', '204 117 118 206');
        Observer.Expect('c118', '204 118 119 206');
        Observer.Expect('c119', '204 119 120 206');
        Observer.Expect('c120', '204 120 121 206');
        Observer.Expect('c121', '204 121 122 206');
        Observer.Expect('c122', '204 122 123 206');
        Observer.Expect('c123', '204 123 124 206');
        Observer.Expect('c124', '204 124 125 206');
        Observer.Expect('c125', '204 125 126 206');
        Observer.Expect('c126', '204 126 195 206');
        Observer.Verify();
    end;

    [Test]
    procedure SetA()
    begin
        Cell('upper', 'ABC123', 1);
        Cell('lower', 'abc', 1);
        Cell('space', 'A B', 1);
        Cell('tab', 'AB' + Chr(9), 1);
        Cell('tilde', '~', 1);
        Cell('del', Chr(127), 1);
        Cell('e_acute', Chr(233), 1);
        Cell('digits_even', '123456', 1);
        Cell('digits_odd', '12345', 1);
        Cell('mixed', '12AB34', 1);
        Cell('empty', '', 1);
        Observer.Expect('upper', '203 65 66 67 49 50 51 98 206');
        Observer.Expect('lower', '203 97 98 99 121 206');
        Observer.Expect('space', '203 65 194 66 64 206');
        Observer.Expect('tab', '203 65 66 9 64 206');
        Observer.Expect('tilde', '203 126 126 206');
        Observer.Expect('del', '203 127 195 206');
        Observer.Expect('e_acute', '203 233 62 206');
        Observer.Expect('digits_even', '203 49 50 51 52 53 54 47 206');
        Observer.Expect('digits_odd', '203 49 50 51 52 53 121 206');
        Observer.Expect('mixed', '203 49 50 65 66 51 52 123 206');
        Observer.Expect('empty', '203 194 206');
        Observer.Verify();
    end;

    [Test]
    procedure SetB()
    begin
        Cell('upper', 'ABC123', 2);
        Cell('lower', 'abc', 2);
        Cell('space', 'A B', 2);
        Cell('tab', 'AB' + Chr(9), 2);
        Cell('tilde', '~', 2);
        Cell('del', Chr(127), 2);
        Cell('e_acute', Chr(233), 2);
        Cell('digits_even', '123456', 2);
        Cell('digits_odd', '12345', 2);
        Cell('mixed', '12AB34', 2);
        Cell('empty', '', 2);
        Observer.Expect('upper', '204 65 66 67 49 50 51 99 206');
        Observer.Expect('lower', '204 97 98 99 122 206');
        Observer.Expect('space', '204 65 194 66 65 206');
        Observer.Expect('tab', '204 65 66 9 65 206');
        Observer.Expect('tilde', '204 126 195 206');
        Observer.Expect('del', '204 127 196 206');
        Observer.Expect('e_acute', '204 233 63 206');
        Observer.Expect('digits_even', '204 49 50 51 52 53 54 48 206');
        Observer.Expect('digits_odd', '204 49 50 51 52 53 122 206');
        Observer.Expect('mixed', '204 49 50 65 66 51 52 124 206');
        Observer.Expect('empty', '204 33 206');
        Observer.Verify();
    end;

    [Test]
    procedure SetC()
    begin
        Cell('upper', 'ABC123', 3);
        Cell('lower', 'abc', 3);
        Cell('space', 'A B', 3);
        Cell('tab', 'AB' + Chr(9), 3);
        Cell('tilde', '~', 3);
        Cell('del', Chr(127), 3);
        Cell('e_acute', Chr(233), 3);
        Cell('digits_even', '123456', 3);
        Cell('digits_odd', '12345', 3);
        Cell('mixed', '12AB34', 3);
        Cell('empty', '', 3);
        Observer.Expect('upper', '205 33 55 81 206');
        Observer.Expect('lower', '205 34 206');
        Observer.Expect('space', '205 34 206');
        Observer.Expect('tab', '205 34 206');
        Observer.Expect('tilde', '205 34 206');
        Observer.Expect('del', '205 34 206');
        Observer.Expect('e_acute', '205 34 206');
        Observer.Expect('digits_even', '205 44 66 88 76 206');
        Observer.Expect('digits_odd', '205 33 55 77 113 206');
        Observer.Expect('mixed', '205 44 66 114 206');
        Observer.Expect('empty', '205 34 206');
        Observer.Verify();
    end;
}
