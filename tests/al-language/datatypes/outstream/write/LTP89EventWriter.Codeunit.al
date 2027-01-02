// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/eventsubscriber
// Scope: in-scope
// Fixtures used: none
// Probe (aldevtools/BusinessCentral.AL.Runner#11695): writes to the stream a report event hands to its subscriber. Only the test codeunit
//   "LT P89 Stream Events" binds it.
// local object: the stream under test exists only inside a subscriber of its own.

codeunit 74322 "LT P89 Event Writer"
{
    EventSubscriberInstance = Manual;

    var
        Which: Text;
        Returned: Text;

    procedure Choose(NewWhich: Text)
    begin
        Which := NewWhich;
        Returned := 'not raised';
    end;

    procedure Result(): Text
    begin
        exit(Returned);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, OnCustomDocumentMergerEx, '', true, true)]
    local procedure OnMerge(ObjectID: Integer; ReportAction: Option SaveAsPdf,SaveAsWord,SaveAsExcel,Preview,Print,SaveAsHtml; ObjectPayload: JsonObject; var XmlData: InStream; LayoutData: InStream; var DocumentStream: OutStream; var IsHandled: Boolean)
    begin
        WriteOne(DocumentStream);
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    begin
        WriteOne(TargetStream);
        Success := true;
    end;

    // 'length <n>', 'latin <n>' and 'pair <n>' are Write(Text, n); the others name their statement.
    local procedure WriteOne(var Out: OutStream)
    var
        Big: BigText;
        Ch: Char;
        Kind: Text;
        V: Text;
        N: Integer;
        Len: Integer;
        ShortCode: Code[10];
    begin
        Kind := Which.Split(' ').Get(1);
        if Which.Contains(' ') then
            Evaluate(Len, Which.Split(' ').Get(2));
        case Kind of
            'length':
                N := Out.Write('abcde', Len);
            'latin':
                N := Out.Write('aéüb', Len);
            'pair':
                begin
                    V := 'a--b';
                    V[2] := 55357;
                    V[3] := 56832;
                    N := Out.Write(V, Len);
                end;
            'write':
                N := Out.Write('aéЖ€');
            'writetext':
                N := Out.WriteText('aéЖ€');
            'char':
                begin
                    Ch := 233;
                    N := Out.Write(Ch, 1);
                end;
            'bigtext':
                begin
                    Big.AddText('aéЖ€');
                    Big.Write(Out);
                end;
            'codepage':
                begin
                    WriteCodePage(Out, Len);
                    Returned := 'written';
                    exit;
                end;
            'code':
                begin
                    ShortCode := 'ABÄ';
                    N := Out.Write(ShortCode, Len);
                end;
            'integer':
                if TryWriteInteger(Out, Len) then
                    N := Len
                else begin
                    Returned := GetLastErrorCode();
                    exit;
                end;
            'writetextlength':
                N := Out.WriteText('abécde', Len);
            'variantchar':
                if TryWriteVariantChar(Out) then
                    N := 1
                else begin
                    Returned := GetLastErrorCode();
                    exit;
                end;
        end;
        Returned := Format(N);
    end;

    [TryFunction]
    local procedure TryWriteInteger(var Out: OutStream; Len: Integer)
    begin
        Out.Write(258, Len);
    end;

    [TryFunction]
    local procedure TryWriteVariantChar(var Out: OutStream)
    var
        Ch: Char;
        Value: Variant;
    begin
        Ch := 'a';
        Value := Ch;
        Out.Write(Value);
    end;

    // Writer 1 is Write, 2 WriteText, 3 BigText.Write, 4 Write of each Char.
    procedure WriteCodePage(var Out: OutStream; Writer: Integer)
    var
        Big: BigText;
        Ch: Char;
        I: Integer;
        V: Text;
    begin
        V := CodePageText();
        case Writer of
            1:
                Out.Write(V);
            2:
                Out.WriteText(V);
            3:
                begin
                    Big.AddText(V);
                    Big.Write(Out);
                end;
            4:
                for I := 1 to StrLen(V) do begin
                    Ch := V[I];
                    Out.Write(Ch);
                end;
        end;
    end;

    // Every character of the Basic Multilingual Plane that no code page 1252 byte stands for and that is not written as '?', then one of each
    // kind that is: accented Latin, Greek, Cyrillic, Hebrew, Arabic, Thai, Georgian, Hangul, Japanese, Chinese, a private use and a control character.
    procedure CodePageText() Result: Text
    var
        I: Integer;
        Number: Integer;
        NumberText: Text;
    begin
        Result += 'ǃ٪⌠⌡∗┌┐└┘├┼╒╓╔╕╖╗╘╙╚╛╜╝╪╫╬−─┬┴═╤╥╦╧╨╩∕₀₁₂₃⁴₄⁵₅⁶₆⁷₇⁸₈∞₉։∶;〈〈≡';
        Result += '≤≥〉〉ĀĂĄǍǞℬĆĈĊČℂℭĎĒĔĖĘĚℇℰΦℱĜĞĠĢǤǦΓĤĦℋℌℍĨĪĬĮİƗǏℐℑĴĶǨKĹĻĽŁℒℳŃŅŇ';
        Result += 'ℕŌŎŐƟƠǑǪǬΩ₧℘ℙℚŔŖŘℛℜℝŚŜŞΣŢŤŦƮΘŨŪŬŮŰŲƯǓǕǗǙǛŴŶŹŻℤℨ〚∖〛⌃▄āăąǎǟαƀć';
        Result += 'ĉċčďđδēĕėęěε℮ℯφĝğġģǥǧɡℊĥħһℎĩīĭįıǐĵǰķǩĺļľłƚℓńņňⁿ∩ōŏőơǒǫǭℴŕŗřś';
        Result += 'ŝşσţťŧƫτũūŭůűųưǔǖǘǚǜ√ŵŷźżƶǀ∣❘∼₡₤☼⌂│┤║╞╟╠╡╢╣█▌▐░▒▓■≪《⌐▀⁰∘∓μ∙⋅';
        Result += '・≫》ÅĐƉ∅βƑ≈';
        for I := 65281 to 65374 do
            AddCharacter(Result, I);
        foreach NumberText in '8192 8193 8194 8195 8196 8197 8198 12288 698 782 697 700 712 8242 8208 8209 8260 8215 708 770 717 817 818 715 768'.Split(' ') do begin
            Evaluate(Number, NumberText);
            AddCharacter(Result, Number);
        end;
        foreach NumberText in '8245 771 776 713 772 773 730 778 714 769 8228 807'.Split(' ') do begin
            Evaluate(Number, NumberText);
            AddCharacter(Result, Number);
        end;
        foreach NumberText in '15 20 21 164 167 182 233 8364 1278 947 960 1025 1488 1576 3585 4304 44032 12354 20013 57344 128 133 153'.Split(' ') do begin
            Evaluate(Number, NumberText);
            AddCharacter(Result, Number);
        end;
    end;

    local procedure AddCharacter(var Value: Text; Number: Integer)
    begin
        Value += ' ';
        Value[StrLen(Value)] := Number;
    end;
}
