// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); TV Rec, TV Cfg, TV Card, TV List of TvFixtures.al
// Probe: TestPage control Value() of a Text with line breaks and markup. Written for the runner pin of reports/layouts-html-text/
//   HtRenderedTextTests.al FieldValue_LongTextWithBreaksAndMarkup, which only asserted "plain Value <> text".
// Facts asked: for each text, the character codes (and the length) that Value() returns on a Card page and a List page, for a table field
//   (Text[100], Text[2048]), a Text variable (plain, MultiLine, MultiLine with ExtendedDatatype = RichContent) and a Text[30] variable;
//   the texts reach the page as the stored field value or as the variable set in OnOpenPage. The round trip with SetValue (what the OnValidate
//   trigger of the variable receives, what is stored in the record, what Value() returns afterwards).
// Facts found (identical on 27.5, 28.5, 29.0, measured on local BC containers by the observe tool):
//   - a plain (single line) control returns every run of consecutive CR and LF characters as ONE space (CRLF, LF, CR, LFCR, CRCR, LFLF, two or
//     three CRLF in a row alike; a leading or trailing break gives a leading or trailing space; spaces and a Tab around it stay);
//     other characters (Tab, spaces, VT, FF, U+0085, U+2028, markup, entities) come back unchanged; no length cut for 5000 characters;
//   - a MultiLine control and a MultiLine control with ExtendedDatatype = RichContent return the text unchanged;
//   - the same on a Card and a List page, for a table field (Text[100], Text[2048]) and a Text, Text[30] variable;
//   - SetValue hands the text unchanged to the OnValidate trigger and to the record; Value() afterwards is the collapsed form again.
// BC versions: 27 - 29

codeunit 70290 "TV Value Line Breaks Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "TV Cfg";

    local procedure Mk(Kind: Text): Text
    var
        Cr: Text[1];
        Lf: Text[1];
        Tab: Text[1];
        Vt: Text[1];
        Ff: Text[1];
        Nel: Text[1];
        Ls: Text[1];
    begin
        Cr[1] := 13;
        Lf[1] := 10;
        Tab[1] := 9;
        Vt[1] := 11;
        Ff[1] := 12;
        Nel[1] := 133;
        Ls[1] := 8232;
        case Kind of
            'crlf':
                exit('a' + Cr + Lf + 'b');
            'lf':
                exit('a' + Lf + 'b');
            'cr':
                exit('a' + Cr + 'b');
            'lfcr':
                exit('a' + Lf + Cr + 'b');
            'tab':
                exit('a' + Tab + 'b');
            'spaces':
                exit('  a b  ');
            'bold':
                exit('<b>x</b>');
            'amp':
                exit('&amp;');
            'lead':
                exit(Cr + Lf + 'ab');
            'trail':
                exit('ab' + Cr + Lf);
            'dbl':
                exit('a' + Cr + Lf + Cr + Lf + 'b');
            'crlf3':
                exit('a' + Cr + Lf + Cr + Lf + Cr + Lf + 'b');
            'crcr':
                exit('a' + Cr + Cr + 'b');
            'lflf':
                exit('a' + Lf + Lf + 'b');
            'sp_crlf_sp':
                exit('a ' + Cr + Lf + ' b');
            'sp_crlf_crlf':
                exit('a ' + Cr + Lf + Cr + Lf + 'b');
            'crlf_tab':
                exit('a' + Cr + Lf + Tab + 'b');
            'only_crlf':
                exit(Cr + Lf);
            'sep_chars':
                exit('a' + Cr + 'b' + Lf + 'c');
            'vt':
                exit('a' + Vt + 'b');
            'ff':
                exit('a' + Ff + 'b');
            'nel':
                exit('a' + Nel + 'b');
            'ls':
                exit('a' + Ls + 'b');
            'mixed':
                exit('<p>a' + Cr + Lf + '<b>x</b> &amp;' + Cr + Lf + 'b</p>');
        end;
    end;

    // The text of HtRenderedTextTests.LongText: chunks of ten characters, a CRLF after every tenth chunk, inside <p>...</p> when WithBreaks.
    local procedure Long(Count: Integer; WithBreaks: Boolean): Text
    var
        TB: TextBuilder;
        CrLf: Text[2];
        Chunks: Integer;
    begin
        CrLf := '..';
        CrLf[1] := 13;
        CrLf[2] := 10;
        if WithBreaks then
            TB.Append('<p>');
        while TB.Length() < Count do begin
            TB.Append('abcdefghij');
            Chunks += 1;
            if WithBreaks and (Chunks mod 10 = 0) then
                TB.Append(CrLf);
        end;
        if WithBreaks then
            TB.Append('</p>');
        exit(TB.ToText());
    end;

    local procedure Codes(Value: Text): Text
    var
        I: Integer;
        C: Integer;
        Result: Text;
    begin
        for I := 1 to StrLen(Value) do begin
            if I > 1 then
                Result += ',';
            C := Value[I];
            Result += Format(C);
        end;
        exit(Result);
    end;

    local procedure CountOf(Value: Text; Code: Integer): Integer
    var
        I: Integer;
        N: Integer;
    begin
        for I := 1 to StrLen(Value) do
            if Value[I] = Code then
                N += 1;
        exit(N);
    end;

    // Every run of CR and LF characters replaced by one space: the form a plain control returns.
    local procedure Collapsed(Value: Text): Text
    var
        I: Integer;
        InBreak: Boolean;
        Result: Text;
    begin
        for I := 1 to StrLen(Value) do
            if (Value[I] = 13) or (Value[I] = 10) then begin
                if not InBreak then
                    Result += ' ';
                InBreak := true;
            end else begin
                InBreak := false;
                Result += CopyStr(Value, I, 1);
            end;
        exit(Result);
    end;

    local procedure Seed(var Row: Record "TV Rec"; Value: Text)
    begin
        Cfg.SetTxt(Value);
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Short := CopyStr(Value, 1, 100);
        Row.Mid := CopyStr(Value, 1, 2048);
        Row.Insert();
    end;

    // Short texts: the exact codes and the length of every control.
    local procedure ShortFacts(var Observer: Codeunit "Probe Observer"; Value: Text)
    var
        Row: Record "TV Rec";
        CardPage: TestPage "TV Card";
        ListPage: TestPage "TV List";
    begin
        Seed(Row, Value);
        CardPage.OpenEdit();
        CardPage.GoToRecord(Row);
        Observer.Observe('card field Text[100] codes', Codes(CardPage.ShortF.Value()));
        Observer.Observe('card field Text[2048] codes', Codes(CardPage.MidF.Value()));
        Observer.Observe('card var Text codes', Codes(CardPage.VarF.Value()));
        Observer.Observe('card var Text MultiLine codes', Codes(CardPage.VarMultiF.Value()));
        Observer.Observe('card var Text RichContent codes', Codes(CardPage.VarRichF.Value()));
        Observer.Observe('card var Text[30] codes', Codes(CardPage.Var30F.Value()));
        Observer.Observe('card var Text StrLen', Format(StrLen(CardPage.VarF.Value())));
        Observer.Observe('card var Text MultiLine StrLen', Format(StrLen(CardPage.VarMultiF.Value())));
        CardPage.Close();
        ListPage.OpenView();
        ListPage.First();
        Observer.Observe('list field Text[100] codes', Codes(ListPage.ShortF.Value()));
        Observer.Observe('list field Text[2048] codes', Codes(ListPage.MidF.Value()));
        Observer.Observe('list var Text codes', Codes(ListPage.VarF.Value()));
        Observer.Observe('list var Text StrLen', Format(StrLen(ListPage.VarF.Value())));
        ListPage.Close();
    end;

    // Long texts: the length, the number of CR and LF characters left, and whether the value is the text with every break run replaced by one space.
    local procedure LongFacts(var Observer: Codeunit "Probe Observer"; Value: Text; WithList: Boolean)
    var
        Row: Record "TV Rec";
        CardPage: TestPage "TV Card";
        ListPage: TestPage "TV List";
    begin
        Seed(Row, Value);
        CardPage.OpenEdit();
        CardPage.GoToRecord(Row);
        if StrLen(Value) <= 2048 then
            Observer.Observe('card field Text[2048] facts', Facts(CardPage.MidF.Value(), Value));
        Observer.Observe('card var Text facts', Facts(CardPage.VarF.Value(), Value));
        Observer.Observe('card var Text MultiLine facts', Facts(CardPage.VarMultiF.Value(), Value));
        Observer.Observe('card var Text RichContent facts', Facts(CardPage.VarRichF.Value(), Value));
        CardPage.Close();
        if WithList then begin
            ListPage.OpenView();
            ListPage.First();
            Observer.Observe('list field Text[2048] facts', Facts(ListPage.MidF.Value(), Value));
            Observer.Observe('list var Text facts', Facts(ListPage.VarF.Value(), Value));
            ListPage.Close();
        end;
    end;

    local procedure Facts(Got: Text; Source: Text): Text
    begin
        exit(StrSubstNo('len %1; equal %2; equal collapsed %3; cr %4; lf %5; starts <p> %6; ends </p> %7',
            StrLen(Got), Got = Source, Got = Collapsed(Source), CountOf(Got, 13), CountOf(Got, 10), Got.StartsWith('<p>'), Got.EndsWith('</p>')));
    end;

    [Test]
    procedure Value_Crlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('crlf'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,13,10,98');
        Observer.Expect('card var Text RichContent codes', '97,13,10,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '4');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LfOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('lf'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,10,98');
        Observer.Expect('card var Text RichContent codes', '97,10,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '3');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_CrOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('cr'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,13,98');
        Observer.Expect('card var Text RichContent codes', '97,13,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '3');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LfCr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('lfcr'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,10,13,98');
        Observer.Expect('card var Text RichContent codes', '97,10,13,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '4');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Tab()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('tab'));
        Observer.Expect('card field Text[100] codes', '97,9,98');
        Observer.Expect('card field Text[2048] codes', '97,9,98');
        Observer.Expect('card var Text codes', '97,9,98');
        Observer.Expect('card var Text MultiLine codes', '97,9,98');
        Observer.Expect('card var Text RichContent codes', '97,9,98');
        Observer.Expect('card var Text[30] codes', '97,9,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '3');
        Observer.Expect('list field Text[100] codes', '97,9,98');
        Observer.Expect('list field Text[2048] codes', '97,9,98');
        Observer.Expect('list var Text codes', '97,9,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Spaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('spaces'));
        Observer.Expect('card field Text[100] codes', '32,32,97,32,98,32,32');
        Observer.Expect('card field Text[2048] codes', '32,32,97,32,98,32,32');
        Observer.Expect('card var Text codes', '32,32,97,32,98,32,32');
        Observer.Expect('card var Text MultiLine codes', '32,32,97,32,98,32,32');
        Observer.Expect('card var Text RichContent codes', '32,32,97,32,98,32,32');
        Observer.Expect('card var Text[30] codes', '32,32,97,32,98,32,32');
        Observer.Expect('card var Text StrLen', '7');
        Observer.Expect('card var Text MultiLine StrLen', '7');
        Observer.Expect('list field Text[100] codes', '32,32,97,32,98,32,32');
        Observer.Expect('list field Text[2048] codes', '32,32,97,32,98,32,32');
        Observer.Expect('list var Text codes', '32,32,97,32,98,32,32');
        Observer.Expect('list var Text StrLen', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Bold()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('bold'));
        Observer.Expect('card field Text[100] codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('card field Text[2048] codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('card var Text codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('card var Text MultiLine codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('card var Text RichContent codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('card var Text[30] codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('card var Text StrLen', '8');
        Observer.Expect('card var Text MultiLine StrLen', '8');
        Observer.Expect('list field Text[100] codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('list field Text[2048] codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('list var Text codes', '60,98,62,120,60,47,98,62');
        Observer.Expect('list var Text StrLen', '8');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Amp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('amp'));
        Observer.Expect('card field Text[100] codes', '38,97,109,112,59');
        Observer.Expect('card field Text[2048] codes', '38,97,109,112,59');
        Observer.Expect('card var Text codes', '38,97,109,112,59');
        Observer.Expect('card var Text MultiLine codes', '38,97,109,112,59');
        Observer.Expect('card var Text RichContent codes', '38,97,109,112,59');
        Observer.Expect('card var Text[30] codes', '38,97,109,112,59');
        Observer.Expect('card var Text StrLen', '5');
        Observer.Expect('card var Text MultiLine StrLen', '5');
        Observer.Expect('list field Text[100] codes', '38,97,109,112,59');
        Observer.Expect('list field Text[2048] codes', '38,97,109,112,59');
        Observer.Expect('list var Text codes', '38,97,109,112,59');
        Observer.Expect('list var Text StrLen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LeadingCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('lead'));
        Observer.Expect('card field Text[100] codes', '32,97,98');
        Observer.Expect('card field Text[2048] codes', '32,97,98');
        Observer.Expect('card var Text codes', '32,97,98');
        Observer.Expect('card var Text MultiLine codes', '13,10,97,98');
        Observer.Expect('card var Text RichContent codes', '13,10,97,98');
        Observer.Expect('card var Text[30] codes', '32,97,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '4');
        Observer.Expect('list field Text[100] codes', '32,97,98');
        Observer.Expect('list field Text[2048] codes', '32,97,98');
        Observer.Expect('list var Text codes', '32,97,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_TrailingCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('trail'));
        Observer.Expect('card field Text[100] codes', '97,98,32');
        Observer.Expect('card field Text[2048] codes', '97,98,32');
        Observer.Expect('card var Text codes', '97,98,32');
        Observer.Expect('card var Text MultiLine codes', '97,98,13,10');
        Observer.Expect('card var Text RichContent codes', '97,98,13,10');
        Observer.Expect('card var Text[30] codes', '97,98,32');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '4');
        Observer.Expect('list field Text[100] codes', '97,98,32');
        Observer.Expect('list field Text[2048] codes', '97,98,32');
        Observer.Expect('list var Text codes', '97,98,32');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DoubleCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('dbl'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,13,10,13,10,98');
        Observer.Expect('card var Text RichContent codes', '97,13,10,13,10,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '6');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_TripleCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('crlf3'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,13,10,13,10,13,10,98');
        Observer.Expect('card var Text RichContent codes', '97,13,10,13,10,13,10,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '8');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_CrCr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('crcr'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,13,13,98');
        Observer.Expect('card var Text RichContent codes', '97,13,13,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '4');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LfLf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('lflf'));
        Observer.Expect('card field Text[100] codes', '97,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,98');
        Observer.Expect('card var Text codes', '97,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,10,10,98');
        Observer.Expect('card var Text RichContent codes', '97,10,10,98');
        Observer.Expect('card var Text[30] codes', '97,32,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '4');
        Observer.Expect('list field Text[100] codes', '97,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,98');
        Observer.Expect('list var Text codes', '97,32,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_SpacesAroundCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('sp_crlf_sp'));
        Observer.Expect('card field Text[100] codes', '97,32,32,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,32,32,98');
        Observer.Expect('card var Text codes', '97,32,32,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,32,13,10,32,98');
        Observer.Expect('card var Text RichContent codes', '97,32,13,10,32,98');
        Observer.Expect('card var Text[30] codes', '97,32,32,32,98');
        Observer.Expect('card var Text StrLen', '5');
        Observer.Expect('card var Text MultiLine StrLen', '6');
        Observer.Expect('list field Text[100] codes', '97,32,32,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,32,32,98');
        Observer.Expect('list var Text codes', '97,32,32,32,98');
        Observer.Expect('list var Text StrLen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Value_SpaceBeforeDoubleCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('sp_crlf_crlf'));
        Observer.Expect('card field Text[100] codes', '97,32,32,98');
        Observer.Expect('card field Text[2048] codes', '97,32,32,98');
        Observer.Expect('card var Text codes', '97,32,32,98');
        Observer.Expect('card var Text MultiLine codes', '97,32,13,10,13,10,98');
        Observer.Expect('card var Text RichContent codes', '97,32,13,10,13,10,98');
        Observer.Expect('card var Text[30] codes', '97,32,32,98');
        Observer.Expect('card var Text StrLen', '4');
        Observer.Expect('card var Text MultiLine StrLen', '7');
        Observer.Expect('list field Text[100] codes', '97,32,32,98');
        Observer.Expect('list field Text[2048] codes', '97,32,32,98');
        Observer.Expect('list var Text codes', '97,32,32,98');
        Observer.Expect('list var Text StrLen', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Value_CrlfThenTab()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('crlf_tab'));
        Observer.Expect('card field Text[100] codes', '97,32,9,98');
        Observer.Expect('card field Text[2048] codes', '97,32,9,98');
        Observer.Expect('card var Text codes', '97,32,9,98');
        Observer.Expect('card var Text MultiLine codes', '97,13,10,9,98');
        Observer.Expect('card var Text RichContent codes', '97,13,10,9,98');
        Observer.Expect('card var Text[30] codes', '97,32,9,98');
        Observer.Expect('card var Text StrLen', '4');
        Observer.Expect('card var Text MultiLine StrLen', '5');
        Observer.Expect('list field Text[100] codes', '97,32,9,98');
        Observer.Expect('list field Text[2048] codes', '97,32,9,98');
        Observer.Expect('list var Text codes', '97,32,9,98');
        Observer.Expect('list var Text StrLen', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Value_OnlyCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('only_crlf'));
        Observer.Expect('card field Text[100] codes', '32');
        Observer.Expect('card field Text[2048] codes', '32');
        Observer.Expect('card var Text codes', '32');
        Observer.Expect('card var Text MultiLine codes', '13,10');
        Observer.Expect('card var Text RichContent codes', '13,10');
        Observer.Expect('card var Text[30] codes', '32');
        Observer.Expect('card var Text StrLen', '1');
        Observer.Expect('card var Text MultiLine StrLen', '2');
        Observer.Expect('list field Text[100] codes', '32');
        Observer.Expect('list field Text[2048] codes', '32');
        Observer.Expect('list var Text codes', '32');
        Observer.Expect('list var Text StrLen', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Value_CrAndLfApart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('sep_chars'));
        Observer.Expect('card field Text[100] codes', '97,32,98,32,99');
        Observer.Expect('card field Text[2048] codes', '97,32,98,32,99');
        Observer.Expect('card var Text codes', '97,32,98,32,99');
        Observer.Expect('card var Text MultiLine codes', '97,13,98,10,99');
        Observer.Expect('card var Text RichContent codes', '97,13,98,10,99');
        Observer.Expect('card var Text[30] codes', '97,32,98,32,99');
        Observer.Expect('card var Text StrLen', '5');
        Observer.Expect('card var Text MultiLine StrLen', '5');
        Observer.Expect('list field Text[100] codes', '97,32,98,32,99');
        Observer.Expect('list field Text[2048] codes', '97,32,98,32,99');
        Observer.Expect('list var Text codes', '97,32,98,32,99');
        Observer.Expect('list var Text StrLen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Value_VerticalTab()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('vt'));
        Observer.Expect('card field Text[100] codes', '97,11,98');
        Observer.Expect('card field Text[2048] codes', '97,11,98');
        Observer.Expect('card var Text codes', '97,11,98');
        Observer.Expect('card var Text MultiLine codes', '97,11,98');
        Observer.Expect('card var Text RichContent codes', '97,11,98');
        Observer.Expect('card var Text[30] codes', '97,11,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '3');
        Observer.Expect('list field Text[100] codes', '97,11,98');
        Observer.Expect('list field Text[2048] codes', '97,11,98');
        Observer.Expect('list var Text codes', '97,11,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_FormFeed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('ff'));
        Observer.Expect('card field Text[100] codes', '97,12,98');
        Observer.Expect('card field Text[2048] codes', '97,12,98');
        Observer.Expect('card var Text codes', '97,12,98');
        Observer.Expect('card var Text MultiLine codes', '97,12,98');
        Observer.Expect('card var Text RichContent codes', '97,12,98');
        Observer.Expect('card var Text[30] codes', '97,12,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '3');
        Observer.Expect('list field Text[100] codes', '97,12,98');
        Observer.Expect('list field Text[2048] codes', '97,12,98');
        Observer.Expect('list var Text codes', '97,12,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_NextLine()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('nel'));
        Observer.Expect('card field Text[100] codes', '97,133,98');
        Observer.Expect('card field Text[2048] codes', '97,133,98');
        Observer.Expect('card var Text codes', '97,133,98');
        Observer.Expect('card var Text MultiLine codes', '97,133,98');
        Observer.Expect('card var Text RichContent codes', '97,133,98');
        Observer.Expect('card var Text[30] codes', '97,133,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '3');
        Observer.Expect('list field Text[100] codes', '97,133,98');
        Observer.Expect('list field Text[2048] codes', '97,133,98');
        Observer.Expect('list var Text codes', '97,133,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LineSeparator()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('ls'));
        Observer.Expect('card field Text[100] codes', '97,8232,98');
        Observer.Expect('card field Text[2048] codes', '97,8232,98');
        Observer.Expect('card var Text codes', '97,8232,98');
        Observer.Expect('card var Text MultiLine codes', '97,8232,98');
        Observer.Expect('card var Text RichContent codes', '97,8232,98');
        Observer.Expect('card var Text[30] codes', '97,8232,98');
        Observer.Expect('card var Text StrLen', '3');
        Observer.Expect('card var Text MultiLine StrLen', '3');
        Observer.Expect('list field Text[100] codes', '97,8232,98');
        Observer.Expect('list field Text[2048] codes', '97,8232,98');
        Observer.Expect('list var Text codes', '97,8232,98');
        Observer.Expect('list var Text StrLen', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Value_MarkupWithCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortFacts(Observer, Mk('mixed'));
        Observer.Expect('card field Text[100] codes', '60,112,62,97,32,60,98,62,120,60,47,98,62,32,38,97,109,112,59,32,98,60,47,112,62');
        Observer.Expect('card field Text[2048] codes', '60,112,62,97,32,60,98,62,120,60,47,98,62,32,38,97,109,112,59,32,98,60,47,112,62');
        Observer.Expect('card var Text codes', '60,112,62,97,32,60,98,62,120,60,47,98,62,32,38,97,109,112,59,32,98,60,47,112,62');
        Observer.Expect('card var Text MultiLine codes', '60,112,62,97,13,10,60,98,62,120,60,47,98,62,32,38,97,109,112,59,13,10,98,60,47,112,62');
        Observer.Expect('card var Text RichContent codes', '60,112,62,97,13,10,60,98,62,120,60,47,98,62,32,38,97,109,112,59,13,10,98,60,47,112,62');
        Observer.Expect('card var Text[30] codes', '60,112,62,97,32,60,98,62,120,60,47,98,62,32,38,97,109,112,59,32,98,60,47,112,62');
        Observer.Expect('card var Text StrLen', '25');
        Observer.Expect('card var Text MultiLine StrLen', '27');
        Observer.Expect('list field Text[100] codes', '60,112,62,97,32,60,98,62,120,60,47,98,62,32,38,97,109,112,59,32,98,60,47,112,62');
        Observer.Expect('list field Text[2048] codes', '60,112,62,97,32,60,98,62,120,60,47,98,62,32,38,97,109,112,59,32,98,60,47,112,62');
        Observer.Expect('list var Text codes', '60,112,62,97,32,60,98,62,120,60,47,98,62,32,38,97,109,112,59,32,98,60,47,112,62');
        Observer.Expect('list var Text StrLen', '25');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LongBreaksAndMarkup60()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LongFacts(Observer, Long(60, true), true);
        Observer.Expect('card field Text[2048] facts', 'len 67; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text facts', 'len 67; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text MultiLine facts', 'len 67; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text RichContent facts', 'len 67; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list field Text[2048] facts', 'len 67; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list var Text facts', 'len 67; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LongBreaksAndMarkup250()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LongFacts(Observer, Long(250, true), true);
        Observer.Expect('card field Text[2048] facts', 'len 259; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text facts', 'len 259; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text MultiLine facts', 'len 261; equal Yes; equal collapsed No; cr 2; lf 2; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text RichContent facts', 'len 261; equal Yes; equal collapsed No; cr 2; lf 2; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list field Text[2048] facts', 'len 259; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list var Text facts', 'len 259; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LongBreaksAndMarkup300()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LongFacts(Observer, Long(300, true), true);
        Observer.Expect('card field Text[2048] facts', 'len 310; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text facts', 'len 310; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text MultiLine facts', 'len 313; equal Yes; equal collapsed No; cr 3; lf 3; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text RichContent facts', 'len 313; equal Yes; equal collapsed No; cr 3; lf 3; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list field Text[2048] facts', 'len 310; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list var Text facts', 'len 310; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LongBreaksAndMarkup1000()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LongFacts(Observer, Long(1000, true), true);
        Observer.Expect('card field Text[2048] facts', 'len 996; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text facts', 'len 996; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text MultiLine facts', 'len 1005; equal Yes; equal collapsed No; cr 9; lf 9; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text RichContent facts', 'len 1005; equal Yes; equal collapsed No; cr 9; lf 9; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list field Text[2048] facts', 'len 996; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('list var Text facts', 'len 996; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LongBreaksAndMarkup5000()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LongFacts(Observer, Long(5000, true), false);
        Observer.Expect('card var Text facts', 'len 4956; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text MultiLine facts', 'len 5005; equal Yes; equal collapsed No; cr 49; lf 49; starts <p> Yes; ends </p> Yes');
        Observer.Expect('card var Text RichContent facts', 'len 5005; equal Yes; equal collapsed No; cr 49; lf 49; starts <p> Yes; ends </p> Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_LongNoBreaks5000()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LongFacts(Observer, Long(5000, false), false);
        Observer.Expect('card var Text facts', 'len 5000; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> No; ends </p> No');
        Observer.Expect('card var Text MultiLine facts', 'len 5000; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> No; ends </p> No');
        Observer.Expect('card var Text RichContent facts', 'len 5000; equal Yes; equal collapsed Yes; cr 0; lf 0; starts <p> No; ends </p> No');
        Observer.Verify();
    end;

    // The values of the existing FieldValue_LongTextWithBreaksAndMarkup (5000 characters with CRLF and markup), exactly: where it asserted
    // only "plain Value <> text" and "StrLen differs", this one pins the length and the content of what a plain control returns.
    [Test]
    procedure Value_Line676Shape_PlainControlExact()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TV Rec";
        CardPage: TestPage "TV Card";
        Value: Text;
    begin
        Value := Long(5000, true);
        Seed(Row, Value);
        CardPage.OpenEdit();
        Observer.Observe('source len', Format(StrLen(Value)));
        Observer.Observe('plain Value = text', Format(CardPage.VarF.Value() = Value));
        Observer.Observe('plain StrLen equal', Format(StrLen(CardPage.VarF.Value()) = StrLen(Value)));
        Observer.Observe('plain StrLen', Format(StrLen(CardPage.VarF.Value())));
        Observer.Observe('plain first 40 codes', Codes(CopyStr(CardPage.VarF.Value(), 1, 40)));
        Observer.Observe('plain around first break codes', Codes(CopyStr(CardPage.VarF.Value(), 100, 12)));
        Observer.Observe('plain last 8 codes', Codes(CopyStr(CardPage.VarF.Value(), StrLen(CardPage.VarF.Value()) - 7)));
        Observer.Observe('multiline Value = text', Format(CardPage.VarMultiF.Value() = Value));
        Observer.Observe('multiline StrLen equal', Format(StrLen(CardPage.VarMultiF.Value()) = StrLen(Value)));
        Observer.Observe('richcontent Value = text', Format(CardPage.VarRichF.Value() = Value));
        Observer.Observe('richcontent StrLen equal', Format(StrLen(CardPage.VarRichF.Value()) = StrLen(Value)));
        CardPage.Close();
        Observer.Expect('source len', '5005');
        Observer.Expect('plain Value = text', 'No');
        Observer.Expect('plain StrLen equal', 'No');
        Observer.Expect('plain StrLen', '4956');
        Observer.Expect('plain first 40 codes', '60,112,62,97,98,99,100,101,102,103,104,105,106,97,98,99,100,101,102,103,104,105,106,97,98,99,100,101,102,103,104,105,106,97,98,99,100,101,102,103');
        Observer.Expect('plain around first break codes', '103,104,105,106,32,97,98,99,100,101,102,103');
        Observer.Expect('plain last 8 codes', '104,105,106,32,60,47,112,62');
        Observer.Expect('multiline Value = text', 'Yes');
        Observer.Expect('multiline StrLen equal', 'Yes');
        Observer.Expect('richcontent Value = text', 'Yes');
        Observer.Expect('richcontent StrLen equal', 'Yes');
        Observer.Verify();
    end;

    local procedure RoundTrip(var Observer: Codeunit "Probe Observer"; Value: Text)
    var
        Row: Record "TV Rec";
        CardPage: TestPage "TV Card";
    begin
        Seed(Row, '');
        Cfg.SetGot('unset');
        CardPage.OpenEdit();
        CardPage.GoToRecord(Row);
        CardPage.VarF.SetValue(Value);
        Observer.Observe('var: trigger received', Facts(Cfg.GetGot(), Value));
        Observer.Observe('var: Value() after SetValue', Facts(CardPage.VarF.Value(), Value));
        Observer.Observe('var: MultiLine Value() after SetValue', Facts(CardPage.VarMultiF.Value(), Value));
        CardPage.MidF.SetValue(Value);
        Observer.Observe('field Text[2048]: Value() after SetValue', Facts(CardPage.MidF.Value(), Value));
        CardPage.Close();
        Row.Get(1);
        Observer.Observe('field Text[2048]: stored', Facts(Row.Mid, Value));
    end;

    [Test]
    procedure SetValue_RoundTrip_Crlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RoundTrip(Observer, Mk('crlf'));
        Observer.Expect('var: trigger received', 'len 4; equal Yes; equal collapsed No; cr 1; lf 1; starts <p> No; ends </p> No');
        Observer.Expect('var: Value() after SetValue', 'len 3; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> No; ends </p> No');
        Observer.Expect('var: MultiLine Value() after SetValue', 'len 4; equal Yes; equal collapsed No; cr 1; lf 1; starts <p> No; ends </p> No');
        Observer.Expect('field Text[2048]: Value() after SetValue', 'len 3; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> No; ends </p> No');
        Observer.Expect('field Text[2048]: stored', 'len 4; equal Yes; equal collapsed No; cr 1; lf 1; starts <p> No; ends </p> No');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_RoundTrip_MarkupWithCrlf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RoundTrip(Observer, Mk('mixed'));
        Observer.Expect('var: trigger received', 'len 27; equal Yes; equal collapsed No; cr 2; lf 2; starts <p> Yes; ends </p> Yes');
        Observer.Expect('var: Value() after SetValue', 'len 25; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('var: MultiLine Value() after SetValue', 'len 27; equal Yes; equal collapsed No; cr 2; lf 2; starts <p> Yes; ends </p> Yes');
        Observer.Expect('field Text[2048]: Value() after SetValue', 'len 25; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('field Text[2048]: stored', 'len 27; equal Yes; equal collapsed No; cr 2; lf 2; starts <p> Yes; ends </p> Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_RoundTrip_Long1000()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RoundTrip(Observer, Long(1000, true));
        Observer.Expect('var: trigger received', 'len 1005; equal Yes; equal collapsed No; cr 9; lf 9; starts <p> Yes; ends </p> Yes');
        Observer.Expect('var: Value() after SetValue', 'len 996; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('var: MultiLine Value() after SetValue', 'len 1005; equal Yes; equal collapsed No; cr 9; lf 9; starts <p> Yes; ends </p> Yes');
        Observer.Expect('field Text[2048]: Value() after SetValue', 'len 996; equal No; equal collapsed Yes; cr 0; lf 0; starts <p> Yes; ends </p> Yes');
        Observer.Expect('field Text[2048]: stored', 'len 1005; equal Yes; equal collapsed No; cr 9; lf 9; starts <p> Yes; ends </p> Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetValue_RoundTrip_ShortCodes()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TV Rec";
        CardPage: TestPage "TV Card";
    begin
        Seed(Row, '');
        CardPage.OpenEdit();
        CardPage.GoToRecord(Row);
        CardPage.VarF.SetValue(Mk('crlf'));
        Observer.Observe('var: trigger received codes', Codes(Cfg.GetGot()));
        Observer.Observe('var: Value() codes', Codes(CardPage.VarF.Value()));
        CardPage.ShortF.SetValue(Mk('crlf'));
        Observer.Observe('field Text[100]: Value() codes', Codes(CardPage.ShortF.Value()));
        CardPage.Close();
        Row.Get(1);
        Observer.Observe('field Text[100]: stored codes', Codes(Row.Short));
        Observer.Expect('var: trigger received codes', '97,13,10,98');
        Observer.Expect('var: Value() codes', '97,32,98');
        Observer.Expect('field Text[100]: Value() codes', '97,32,98');
        Observer.Expect('field Text[100]: stored codes', '97,13,10,98');
        Observer.Verify();
    end;
}
