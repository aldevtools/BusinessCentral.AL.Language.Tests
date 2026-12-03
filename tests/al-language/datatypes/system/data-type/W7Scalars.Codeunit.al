// Batch 7 probes: Power, Text to Guid, Decimal multiplication, text order, DateTime + Decimal, RoundDateTime origin. Observe only.
codeunit 68271 "W7 Scalars"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Ch(Code: Integer): Text
    var
        T: Text[1];
    begin
        T[1] := Code;
        exit(T);
    end;

    [TryFunction]
    local procedure TryPower(Base: Decimal; Exponent: Decimal; var Result: Decimal)
    begin
        Result := Power(Base, Exponent);
    end;

    local procedure PowerText(Base: Decimal; Exponent: Decimal): Text
    var
        Result: Decimal;
    begin
        if TryPower(Base, Exponent, Result) then
            exit(Format(Result, 0, 9));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryTextToGuid(Value: Text; var Result: Guid)
    begin
        Result := Value;
    end;

    local procedure GuidText(Value: Text): Text
    var
        Result: Guid;
    begin
        if TryTextToGuid(Value, Result) then
            exit(Format(Result, 0, 9));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure TextToGuid_AssignmentForms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('braces_lower', GuidText('{0a1b2c3d-4e5f-6a7b-8c9d-0e1f2a3b4c5d}'));
        Observer.Observe('no_braces_lower', GuidText('0a1b2c3d-4e5f-6a7b-8c9d-0e1f2a3b4c5d'));
        Observer.Observe('braces_upper', GuidText('{0A1B2C3D-4E5F-6A7B-8C9D-0E1F2A3B4C5D}'));
        Observer.Observe('no_hyphens', GuidText('0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d'));
        Observer.Observe('only_open_brace', GuidText('{0a1b2c3d-4e5f-6a7b-8c9d-0e1f2a3b4c5d'));
        Observer.Observe('empty', GuidText(''));
        Observer.Observe('blank', GuidText('   '));
        Observer.Observe('too_short', GuidText('0a1b2c3d-4e5f-6a7b-8c9d-0e1f2a3b4c5'));
        Observer.Observe('too_long', GuidText('0a1b2c3d-4e5f-6a7b-8c9d-0e1f2a3b4c5d0'));
        Observer.Observe('not_hex', GuidText('0a1b2c3d-4e5f-6a7b-8c9d-0e1f2a3b4c5g'));
        Observer.Observe('padded', GuidText(' 0a1b2c3d-4e5f-6a7b-8c9d-0e1f2a3b4c5d '));
        Observer.Observe('null_guid_text', GuidText('00000000-0000-0000-0000-000000000000'));
        Observer.Observe('text', GuidText('hello'));
        Observer.Expect('braces_lower', '{0A1B2C3D-4E5F-6A7B-8C9D-0E1F2A3B4C5D}');
        Observer.Expect('no_braces_lower', '{0A1B2C3D-4E5F-6A7B-8C9D-0E1F2A3B4C5D}');
        Observer.Expect('braces_upper', '{0A1B2C3D-4E5F-6A7B-8C9D-0E1F2A3B4C5D}');
        Observer.Expect('no_hyphens', '{0A1B2C3D-4E5F-6A7B-8C9D-0E1F2A3B4C5D}');
        Observer.Expect('only_open_brace', 'error:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Observer.Expect('empty', 'error:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Observer.Expect('blank', 'error:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Observer.Expect('too_short', 'error:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Observer.Expect('too_long', 'error:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Observer.Expect('not_hex', 'error:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Observer.Expect('padded', '{0A1B2C3D-4E5F-6A7B-8C9D-0E1F2A3B4C5D}');
        Observer.Expect('null_guid_text', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('text', 'error:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryMultiply(Left: Decimal; Right: Decimal; var Product: Decimal)
    begin
        Product := Left * Right;
    end;

    local procedure SortedCodes(Codes: List of [Integer]): Text
    var
        Items: List of [Text];
        Code: Integer;
        Item: Text;
        Current: Text;
        i: Integer;
        j: Integer;
        Result: Text;
    begin
        foreach Code in Codes do
            Items.Add(Ch(Code));
        for i := 2 to Items.Count() do begin
            Current := Items.Get(i);
            j := i - 1;
            while (j >= 1) and (Items.Get(j) > Current) do begin
                Items.Set(j + 1, Items.Get(j));
                j -= 1;
            end;
            Items.Set(j + 1, Current);
        end;
        foreach Item in Items do begin
            Code := Item[1];
            Result += Format(Code) + ' ';
        end;
        exit(Result);
    end;

    local procedure Range(From: Integer; UpTo: Integer; var Codes: List of [Integer])
    var
        n: Integer;
    begin
        for n := From to UpTo do
            Codes.Add(n);
    end;

    local procedure CompareText(Left: Text; Right: Text): Text
    begin
        if Left < Right then
            exit('<');
        if Left > Right then
            exit('>');
        if Left = Right then
            exit('=');
        exit('?');
    end;

    [Test]
    procedure TextOrder_PairsOfDifferentAccentsAndOtherLetters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('a-grave vs a-acute', CompareText(Ch(224), Ch(225)));
        Observer.Observe('a-acute vs a-circumflex', CompareText(Ch(225), Ch(226)));
        Observer.Observe('a-diaeresis vs a-ring', CompareText(Ch(228), Ch(229)));
        Observer.Observe('a-ring vs b', CompareText(Ch(229), 'b'));
        Observer.Observe('e-acute vs e-grave', CompareText(Ch(233), Ch(232)));
        Observer.Observe('o-diaeresis vs o-stroke', CompareText(Ch(246), Ch(248)));
        Observer.Observe('o-stroke vs p', CompareText(Ch(248), 'p'));
        Observer.Observe('sharp s vs ss', CompareText(Ch(223), 'ss'));
        Observer.Observe('sharp s vs s', CompareText(Ch(223), 's'));
        Observer.Observe('sharp s vs t', CompareText(Ch(223), 't'));
        Observer.Observe('ae ligature vs ae', CompareText(Ch(230), 'ae'));
        Observer.Observe('ae ligature vs af', CompareText(Ch(230), 'af'));
        Observer.Observe('l-stroke vs l', CompareText(Ch(322), 'l'));
        Observer.Observe('l-stroke vs m', CompareText(Ch(322), 'm'));
        Observer.Observe('s-caron vs s', CompareText(Ch(353), 's'));
        Observer.Observe('s-caron vs t', CompareText(Ch(353), 't'));
        Observer.Observe('a-macron vs a', CompareText(Ch(257), 'a'));
        Observer.Observe('a-macron vs a-acute', CompareText(Ch(257), Ch(225)));
        Observer.Observe('alpha vs z', CompareText(Ch(945), 'z'));
        Observer.Observe('cyrillic ya vs z', CompareText(Ch(1103), 'z'));
        Observer.Observe('euro vs 9', CompareText(Ch(8364), '9'));
        Observer.Observe('euro vs a', CompareText(Ch(8364), 'a'));
        Observer.Expect('a-grave vs a-acute', '>');
        Observer.Expect('a-acute vs a-circumflex', '<');
        Observer.Expect('a-diaeresis vs a-ring', '>');
        Observer.Expect('a-ring vs b', '<');
        Observer.Expect('e-acute vs e-grave', '<');
        Observer.Expect('o-diaeresis vs o-stroke', '<');
        Observer.Expect('o-stroke vs p', '<');
        Observer.Expect('sharp s vs ss', '>');
        Observer.Expect('sharp s vs s', '>');
        Observer.Expect('sharp s vs t', '<');
        Observer.Expect('ae ligature vs ae', '>');
        Observer.Expect('ae ligature vs af', '<');
        Observer.Expect('l-stroke vs l', '>');
        Observer.Expect('l-stroke vs m', '<');
        Observer.Expect('s-caron vs s', '>');
        Observer.Expect('s-caron vs t', '<');
        Observer.Expect('a-macron vs a', '>');
        Observer.Expect('a-macron vs a-acute', '>');
        Observer.Expect('alpha vs z', '>');
        Observer.Expect('cyrillic ya vs z', '>');
        Observer.Expect('euro vs 9', '<');
        Observer.Expect('euro vs a', '<');
        Observer.Verify();
    end;

    [Test]
    procedure Encryption_NoKeyCreatedByTheTest()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('enabled', Format(EncryptionEnabled()));
        Observer.Observe('key exists', Format(EncryptionKeyExists()));
        Observer.Expect('enabled', 'Yes');
        Observer.Expect('key exists', 'Yes');
        Observer.Verify();
    end;
}
