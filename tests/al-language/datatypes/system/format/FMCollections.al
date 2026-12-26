// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: Format of a List, of the Keys() and Values() lists of a Dictionary, of a Dictionary, and of a Variant holding a List or a
//   Dictionary is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives
//   that many spaces. With a format string, a List, a Dictionary and a Variant holding one give the literal text 'abc' for 'abc'
//   and the empty text for '<Standard Format,2>', and '<Text>' raises InvalidFormatString. Each text result is written in brackets.
//   Only the '<Text>' cells raise an error.

codeunit 68781 "LT FM Collections"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure List_Format_TextElements_IsEmptyAndLengthPads()
    // CLAIM: Format of a List of [Text] holding 'a' and 'b' is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Text];
    begin
        L.Add('a');
        L.Add('b');
        Observer.Observe('count', Format(L.Count()));
        Observer.Observe('no number', '[' + Format(L) + ']');
        Observer.Observe('0', '[' + Format(L, 0, 0) + ']');
        Observer.Observe('1', '[' + Format(L, 0, 1) + ']');
        Observer.Observe('2', '[' + Format(L, 0, 2) + ']');
        Observer.Observe('9', '[' + Format(L, 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(L, 4) + ']');
        Observer.Observe('length 40', '[' + Format(L, 40) + ']');
        Observer.Expect('count', '2');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure List_Format_IntegerElements_IsEmptyAndLengthPads()
    // CLAIM: Format of a List of [Integer] holding 1, 2 and 3 is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
    begin
        L.Add(1);
        L.Add(2);
        L.Add(3);
        Observer.Observe('count', Format(L.Count()));
        Observer.Observe('no number', '[' + Format(L) + ']');
        Observer.Observe('0', '[' + Format(L, 0, 0) + ']');
        Observer.Observe('1', '[' + Format(L, 0, 1) + ']');
        Observer.Observe('2', '[' + Format(L, 0, 2) + ']');
        Observer.Observe('9', '[' + Format(L, 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(L, 4) + ']');
        Observer.Observe('length 40', '[' + Format(L, 40) + ']');
        Observer.Expect('count', '3');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure List_Format_NoElements_IsEmptyAndLengthPads()
    // CLAIM: Format of a List of [Text] with no elements is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Text];
    begin
        Observer.Observe('count', Format(L.Count()));
        Observer.Observe('no number', '[' + Format(L) + ']');
        Observer.Observe('0', '[' + Format(L, 0, 0) + ']');
        Observer.Observe('1', '[' + Format(L, 0, 1) + ']');
        Observer.Observe('2', '[' + Format(L, 0, 2) + ']');
        Observer.Observe('9', '[' + Format(L, 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(L, 4) + ']');
        Observer.Observe('length 40', '[' + Format(L, 40) + ']');
        Observer.Expect('count', '0');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure Dictionary_Format_Keys_IsEmptyAndLengthPads()
    // CLAIM: Format of Keys() of a Dictionary of [Text, Integer] with two entries is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        D.Add('k1', 1);
        D.Add('k2', 2);
        Observer.Observe('count', Format(D.Keys().Count()));
        Observer.Observe('no number', '[' + Format(D.Keys()) + ']');
        Observer.Observe('0', '[' + Format(D.Keys(), 0, 0) + ']');
        Observer.Observe('1', '[' + Format(D.Keys(), 0, 1) + ']');
        Observer.Observe('2', '[' + Format(D.Keys(), 0, 2) + ']');
        Observer.Observe('9', '[' + Format(D.Keys(), 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(D.Keys(), 4) + ']');
        Observer.Observe('length 40', '[' + Format(D.Keys(), 40) + ']');
        Observer.Expect('count', '2');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure Dictionary_Format_Values_IsEmptyAndLengthPads()
    // CLAIM: Format of Values() of a Dictionary of [Text, Integer] with two entries is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        D.Add('k1', 1);
        D.Add('k2', 2);
        Observer.Observe('count', Format(D.Values().Count()));
        Observer.Observe('no number', '[' + Format(D.Values()) + ']');
        Observer.Observe('0', '[' + Format(D.Values(), 0, 0) + ']');
        Observer.Observe('1', '[' + Format(D.Values(), 0, 1) + ']');
        Observer.Observe('2', '[' + Format(D.Values(), 0, 2) + ']');
        Observer.Observe('9', '[' + Format(D.Values(), 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(D.Values(), 4) + ']');
        Observer.Observe('length 40', '[' + Format(D.Values(), 40) + ']');
        Observer.Expect('count', '2');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure Dictionary_Format_KeysOfNoEntries_IsEmptyAndLengthPads()
    // CLAIM: Format of Keys() of a Dictionary of [Text, Integer] with no entries is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        Observer.Observe('count', Format(D.Keys().Count()));
        Observer.Observe('no number', '[' + Format(D.Keys()) + ']');
        Observer.Observe('0', '[' + Format(D.Keys(), 0, 0) + ']');
        Observer.Observe('1', '[' + Format(D.Keys(), 0, 1) + ']');
        Observer.Observe('2', '[' + Format(D.Keys(), 0, 2) + ']');
        Observer.Observe('9', '[' + Format(D.Keys(), 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(D.Keys(), 4) + ']');
        Observer.Observe('length 40', '[' + Format(D.Keys(), 40) + ']');
        Observer.Expect('count', '0');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure Dictionary_Format_Itself_IsEmptyAndLengthPads()
    // CLAIM: Format of a Dictionary of [Text, Integer] with two entries is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        D.Add('k1', 1);
        D.Add('k2', 2);
        Observer.Observe('count', Format(D.Count()));
        Observer.Observe('no number', '[' + Format(D) + ']');
        Observer.Observe('0', '[' + Format(D, 0, 0) + ']');
        Observer.Observe('1', '[' + Format(D, 0, 1) + ']');
        Observer.Observe('2', '[' + Format(D, 0, 2) + ']');
        Observer.Observe('9', '[' + Format(D, 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(D, 4) + ']');
        Observer.Observe('length 40', '[' + Format(D, 40) + ']');
        Observer.Expect('count', '2');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Format_HoldingList_IsEmptyAndLengthPads()
    // CLAIM: Format of a Variant that holds a List of [Text] with 'a' and 'b' is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Text];
        ReadBack: List of [Text];
        V: Variant;
    begin
        L.Add('a');
        L.Add('b');
        V := L;
        ReadBack := V;
        Observer.Observe('count read back', Format(ReadBack.Count()));
        Observer.Observe('no number', '[' + Format(V) + ']');
        Observer.Observe('0', '[' + Format(V, 0, 0) + ']');
        Observer.Observe('1', '[' + Format(V, 0, 1) + ']');
        Observer.Observe('2', '[' + Format(V, 0, 2) + ']');
        Observer.Observe('9', '[' + Format(V, 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(V, 4) + ']');
        Observer.Observe('length 40', '[' + Format(V, 40) + ']');
        Observer.Expect('count read back', '2');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Format_HoldingDictionary_IsEmptyAndLengthPads()
    // CLAIM: Format of a Variant that holds a Dictionary of [Text, Integer] with two entries is the empty text with no format number and with standard formats 0, 1, 2 and 9, and a length of 4 or 40 gives that many spaces.
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
        ReadBack: Dictionary of [Text, Integer];
        V: Variant;
    begin
        D.Add('k1', 1);
        D.Add('k2', 2);
        V := D;
        ReadBack := V;
        Observer.Observe('count read back', Format(ReadBack.Count()));
        Observer.Observe('no number', '[' + Format(V) + ']');
        Observer.Observe('0', '[' + Format(V, 0, 0) + ']');
        Observer.Observe('1', '[' + Format(V, 0, 1) + ']');
        Observer.Observe('2', '[' + Format(V, 0, 2) + ']');
        Observer.Observe('9', '[' + Format(V, 0, 9) + ']');
        Observer.Observe('length 4', '[' + Format(V, 4) + ']');
        Observer.Observe('length 40', '[' + Format(V, 40) + ']');
        Observer.Expect('count read back', '2');
        Observer.Expect('no number', '[]');
        Observer.Expect('0', '[]');
        Observer.Expect('1', '[]');
        Observer.Expect('2', '[]');
        Observer.Expect('9', '[]');
        Observer.Expect('length 4', '[' + PadStr('', 4) + ']');
        Observer.Expect('length 40', '[' + PadStr('', 40) + ']');
        Observer.Verify();
    end;

    [Test]
    procedure List_Format_FormatString_KeepsLiteralAndRejectsTextAttribute()
    // CLAIM: Format of a List of [Text] holding 'a' and 'b' with format string 'abc' is 'abc', with '<Standard Format,2>' is the empty text, and with '<Text>' raises error InvalidFormatString.
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Text];
        Result: Text;
    begin
        L.Add('a');
        L.Add('b');
        Observer.Observe('count', Format(L.Count()));
        Observer.Observe('literal', '[' + Format(L, 0, 'abc') + ']');
        Observer.Observe('standard format 2', '[' + Format(L, 0, '<Standard Format,2>') + ']');
        asserterror Result := Format(L, 0, '<Text>');
        Observer.Observe('text attribute', GetLastErrorCode());
        Observer.Expect('count', '2');
        Observer.Expect('literal', '[abc]');
        Observer.Expect('standard format 2', '[]');
        Observer.Expect('text attribute', 'InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Dictionary_Format_FormatString_KeepsLiteralAndRejectsTextAttribute()
    // CLAIM: Format of a Dictionary of [Text, Integer] with two entries with format string 'abc' is 'abc', with '<Standard Format,2>' is the empty text, and with '<Text>' raises error InvalidFormatString.
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
        Result: Text;
    begin
        D.Add('k1', 1);
        D.Add('k2', 2);
        Observer.Observe('count', Format(D.Count()));
        Observer.Observe('literal', '[' + Format(D, 0, 'abc') + ']');
        Observer.Observe('standard format 2', '[' + Format(D, 0, '<Standard Format,2>') + ']');
        asserterror Result := Format(D, 0, '<Text>');
        Observer.Observe('text attribute', GetLastErrorCode());
        Observer.Expect('count', '2');
        Observer.Expect('literal', '[abc]');
        Observer.Expect('standard format 2', '[]');
        Observer.Expect('text attribute', 'InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Format_FormatStringHoldingList_KeepsLiteralAndRejectsTextAttribute()
    // CLAIM: Format of a Variant that holds a List of [Text] with 'a' and 'b' with format string 'abc' is 'abc', with '<Standard Format,2>' is the empty text, and with '<Text>' raises error InvalidFormatString.
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Text];
        ReadBack: List of [Text];
        V: Variant;
        Result: Text;
    begin
        L.Add('a');
        L.Add('b');
        V := L;
        ReadBack := V;
        Observer.Observe('count read back', Format(ReadBack.Count()));
        Observer.Observe('literal', '[' + Format(V, 0, 'abc') + ']');
        Observer.Observe('standard format 2', '[' + Format(V, 0, '<Standard Format,2>') + ']');
        asserterror Result := Format(V, 0, '<Text>');
        Observer.Observe('text attribute', GetLastErrorCode());
        Observer.Expect('count read back', '2');
        Observer.Expect('literal', '[abc]');
        Observer.Expect('standard format 2', '[]');
        Observer.Expect('text attribute', 'InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Format_FormatStringHoldingDictionary_KeepsLiteralAndRejectsTextAttribute()
    // CLAIM: Format of a Variant that holds a Dictionary of [Text, Integer] with two entries with format string 'abc' is 'abc', with '<Standard Format,2>' is the empty text, and with '<Text>' raises error InvalidFormatString.
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
        ReadBack: Dictionary of [Text, Integer];
        V: Variant;
        Result: Text;
    begin
        D.Add('k1', 1);
        D.Add('k2', 2);
        V := D;
        ReadBack := V;
        Observer.Observe('count read back', Format(ReadBack.Count()));
        Observer.Observe('literal', '[' + Format(V, 0, 'abc') + ']');
        Observer.Observe('standard format 2', '[' + Format(V, 0, '<Standard Format,2>') + ']');
        asserterror Result := Format(V, 0, '<Text>');
        Observer.Observe('text attribute', GetLastErrorCode());
        Observer.Expect('count read back', '2');
        Observer.Expect('literal', '[abc]');
        Observer.Expect('standard format 2', '[]');
        Observer.Expect('text attribute', 'InvalidFormatString');
        Observer.Verify();
    end;
}
