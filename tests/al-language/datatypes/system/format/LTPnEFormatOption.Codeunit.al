// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 72581, table 72582
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed rows (NP Retail blockers): "`ReportLayoutType` - the members are RDLC, Word, Excel, Custom",
// "`Format(OptionField, 0, 9)` where `OptionCaption` differs from `OptionMembers`", "`foreach Token in JsonArray`"
// Facts: Format of ReportLayoutType members, Format of option fields with different caption and member names (formats 0, 1, 2, 9, also with GlobalLanguage 1031), foreach over a JsonArray
// BC versions: 29 (27 and 28 by CI)
// Area of the Format_OptionMember_* tests: Format(Rec.Field::Member, Length, FormatNumber or FormatString), written against a local BC 28.5.54976.60419 service tier.
// They settle the probes-needed row "Format of an Option member" (the forms with a length or a format number). Facts:
//  - format numbers 0 and 1, <Text>, <Standard Format,0> and <Standard Format,1> give the caption of the session language (OptionCaptionML);
//    without one the OptionCaption text, also in a German session; the member name only when the member has no caption at all, also when OptionCaption lists fewer captions than members;
//  - format numbers 2 and 9, <Number>, <Standard Format,2> and <Standard Format,9> give the ordinal;
//  - format numbers -1, 3 to 8 and 10 raise InvalidStandardFormat, <Integer> raises InvalidFormatString; '' gives an empty text and a text without a field gives itself;
//  - a positive length cuts on the right or fills with spaces on the right, a negative length only cuts; both also apply to the ordinal (cutting is measured with the two-digit ordinal 10).
// Also measured in record/table-properties/XTablePropsTests.al, PX_Format_OptionMember_LengthAndFormatNumber: format numbers 0, 1, 2 and 9 and some positive lengths, in English and German.

// local object: the option captions of its fields are what the tests check
table 72582 "LT PnE Option Rec"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Opt; Option)
        {
            OptionMembers = "A-B",C;
            OptionCaption = 'First,Second';
        }
        field(3; OptSame; Option)
        {
            OptionMembers = X,Y;
        }
        field(4; OptCaptionBlank; Option)
        {
            OptionMembers = "M 1","M 2";
            OptionCaption = ' ,Caption Two';
        }
        field(5; OptML; Option)
        {
            OptionMembers = "A-B",C;
            OptionCaptionML = ENU = 'English One,English Two', DEU = 'Deutsch Eins,Deutsch Zwei';
        }
        field(6; OptShortCaption; Option)
        {
            OptionMembers = A,B;
            OptionCaption = 'Only One';
        }
        field(7; OptEleven; Option)
        {
            OptionMembers = M0,M1,M2,M3,M4,M5,M6,M7,M8,M9,M10;
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 72581 "LT PnE Format Option"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure All(var R: Record "LT PnE Option Rec"; FieldNo: Integer): Text
    var
        RR: RecordRef;
        FR: FieldRef;
        S: Text;
        i: Integer;
    begin
        RR.GetTable(R);
        FR := RR.Field(FieldNo);
        for i := 0 to 2 do
            S += Format(FR.Value, 0, i) + '|';
        S += Format(FR.Value, 0, 9);
        exit(S);
    end;

    [Test]
    procedure ReportLayoutType_Members()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('RDLC0', Format(ReportLayoutType::RDLC, 0, 0));
        Observer.Observe('RDLC2', Format(ReportLayoutType::RDLC, 0, 2));
        Observer.Observe('RDLC9', Format(ReportLayoutType::RDLC, 0, 9));
        Observer.Observe('Word0', Format(ReportLayoutType::Word, 0, 0));
        Observer.Observe('Word2', Format(ReportLayoutType::Word, 0, 2));
        Observer.Observe('Word9', Format(ReportLayoutType::Word, 0, 9));
        Observer.Observe('Excel0', Format(ReportLayoutType::Excel, 0, 0));
        Observer.Observe('Excel2', Format(ReportLayoutType::Excel, 0, 2));
        Observer.Observe('Custom0', Format(ReportLayoutType::Custom, 0, 0));
        Observer.Observe('Custom2', Format(ReportLayoutType::Custom, 0, 2));
        Observer.Observe('Custom9', Format(ReportLayoutType::Custom, 0, 9));
        Observer.Expect('RDLC0', 'RDLC');
        Observer.Expect('RDLC2', '0');
        Observer.Expect('RDLC9', '0');
        Observer.Expect('Word0', 'Word');
        Observer.Expect('Word2', '1');
        Observer.Expect('Word9', '1');
        Observer.Expect('Excel0', 'Excel');
        Observer.Expect('Excel2', '2');
        Observer.Expect('Custom0', 'Custom');
        Observer.Expect('Custom2', '3');
        Observer.Expect('Custom9', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OptionField_CaptionDiffersFromMember()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        R.Opt := R.Opt::"A-B";
        Observer.Observe('firstAllFormats', All(R, 2));
        R.Opt := R.Opt::C;
        Observer.Observe('secondAllFormats', All(R, 2));
        Observer.Observe('firstDirect9', Format(R.Opt::"A-B", 0, 9));
        Observer.Observe('secondDirect9', Format(R.Opt::C, 0, 9));
        R.OptSame := R.OptSame::Y;
        Observer.Observe('sameAllFormats', All(R, 3));
        R.OptCaptionBlank := R.OptCaptionBlank::"M 1";
        Observer.Observe('blankCaptionFirst', All(R, 4));
        R.OptCaptionBlank := R.OptCaptionBlank::"M 2";
        Observer.Observe('blankCaptionSecond', All(R, 4));
        Observer.Expect('firstAllFormats', 'First|First|0|0');
        Observer.Expect('secondAllFormats', 'Second|Second|1|1');
        Observer.Expect('firstDirect9', '0');
        Observer.Expect('secondDirect9', '1');
        Observer.Expect('sameAllFormats', 'Y|Y|1|1');
        Observer.Expect('blankCaptionFirst', ' | |0|0');
        Observer.Expect('blankCaptionSecond', 'Caption Two|Caption Two|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionField_CaptionDiffersFromMember_German()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        R.Opt := R.Opt::"A-B";
        Observer.Observe('firstAllFormats', All(R, 2));
        R.Opt := R.Opt::C;
        Observer.Observe('secondAllFormats', All(R, 2));
        Observer.Observe('direct9', Format(R.Opt::C, 0, 9));
        GlobalLanguage(Saved);
        Observer.Expect('firstAllFormats', 'First|First|0|0');
        Observer.Expect('secondAllFormats', 'Second|Second|1|1');
        Observer.Expect('direct9', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Foreach_OverJsonArray()
    var
        Observer: Codeunit "Probe Observer";
        Arr: JsonArray;
        Obj: JsonObject;
        Tok: JsonToken;
        Back: JsonToken;
        Val: JsonToken;
        S: Text;
        R: Text;
        N: Integer;
    begin
        Obj.Add('a', 1);
        Arr.Add(Obj);
        Clear(Obj);
        Obj.Add('a', 2);
        Arr.Add(Obj);
        Arr.Add('text');
        Arr.Add(3);
        foreach Tok in Arr do begin
            N += 1;
            Tok.WriteTo(R);
            S += R + ';';
        end;
        Observer.Observe('count', Format(N));
        Observer.Observe('order', S);
        Observer.Observe('afterLoopIsAssigned', Format(Tok.IsValue()));
        Arr.WriteTo(R);
        Observer.Observe('arrayUnchanged', R);
        Observer.Expect('count', '4');
        Observer.Expect('order', '{"a":1};{"a":2};"text";3;');
        Observer.Expect('afterLoopIsAssigned', 'Yes');
        Observer.Expect('arrayUnchanged', '[{"a":1},{"a":2},"text",3]');
        Observer.Verify();
    end;

    [Test]
    procedure Foreach_ChangeTokenInBody()
    var
        Observer: Codeunit "Probe Observer";
        Arr: JsonArray;
        Obj: JsonObject;
        Tok: JsonToken;
        Prop: JsonToken;
        R: Text;
    begin
        Obj.Add('a', 1);
        Arr.Add(Obj);
        Clear(Obj);
        Obj.Add('a', 2);
        Arr.Add(Obj);
        foreach Tok in Arr do begin
            Tok.AsObject().Add('b', 'added');
            Tok.AsObject().Replace('a', 100);
        end;
        Arr.WriteTo(R);
        Observer.Observe('arrayAfterChange', R);
        Observer.Observe('objVariableUntouched', Format(Obj.Contains('b')));
        Observer.Expect('arrayAfterChange', '[{"b":"added","a":100},{"b":"added","a":100}]');
        Observer.Expect('objVariableUntouched', 'Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryAddWhileLooping(var Arr: JsonArray; var N: Integer)
    var
        Tok: JsonToken;
    begin
        foreach Tok in Arr do begin
            Arr.Add(9);
            N += 1;
            if N > 10 then
                break;
        end;
    end;

    [Test]
    procedure Foreach_EmptyAndBreak()
    var
        Observer: Codeunit "Probe Observer";
        Arr: JsonArray;
        Tok: JsonToken;
        N: Integer;
        R: Text;
    begin
        foreach Tok in Arr do
            N += 1;
        Observer.Observe('emptyPasses', Format(N));
        Arr.Add(1);
        Arr.Add(2);
        Arr.Add(3);
        foreach Tok in Arr do begin
            N += 1;
            if N = 2 then
                break;
        end;
        Tok.WriteTo(R);
        Observer.Observe('breakPasses', Format(N));
        Observer.Observe('tokenAtBreak', R);
        N := 0;
        Observer.Observe('tryAddWhileLooping', Format(TryAddWhileLooping(Arr, N)));
        Observer.Observe('addedWhileLooping', Format(N));
        Observer.Observe('tryError', GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('arrayCount', Format(Arr.Count()));
        Observer.Expect('emptyPasses', '0');
        Observer.Expect('breakPasses', '2');
        Observer.Expect('tokenAtBreak', '2');
        Observer.Expect('tryAddWhileLooping', 'Yes');
        Observer.Expect('addedWhileLooping', '3');
        Observer.Expect('tryError', '|');
        Observer.Expect('arrayCount', '6');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Row: Record "LT PnE Option Rec";
    begin
        FixtureCleanup.Initialize();
        Row.DeleteAll();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionField_FormatNumber_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, 0', Format(R.Opt::"A-B", 0, 0));
        Observer.Observe('second 0, 0', Format(R.Opt::C, 0, 0));
        Observer.Observe('first 0, 1', Format(R.Opt::"A-B", 0, 1));
        Observer.Observe('second 0, 1', Format(R.Opt::C, 0, 1));
        Observer.Observe('first 0, 2', Format(R.Opt::"A-B", 0, 2));
        Observer.Observe('second 0, 2', Format(R.Opt::C, 0, 2));
        Observer.Observe('first 0, 9', Format(R.Opt::"A-B", 0, 9));
        Observer.Observe('second 0, 9', Format(R.Opt::C, 0, 9));
        Observer.Expect('first 0, 0', 'First');
        Observer.Expect('second 0, 0', 'Second');
        Observer.Expect('first 0, 1', 'First');
        Observer.Expect('second 0, 1', 'Second');
        Observer.Expect('first 0, 2', '0');
        Observer.Expect('second 0, 2', '1');
        Observer.Expect('first 0, 9', '0');
        Observer.Expect('second 0, 9', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionField_Length_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 2', Format(R.Opt::"A-B", 2));
        Observer.Observe('second 2', Format(R.Opt::C, 2));
        Observer.Observe('first -2', Format(R.Opt::"A-B", -2));
        Observer.Observe('second -2', Format(R.Opt::C, -2));
        Observer.Observe('first 16', Format(R.Opt::"A-B", 16));
        Observer.Observe('second 16', Format(R.Opt::C, 16));
        Observer.Observe('first -16', Format(R.Opt::"A-B", -16));
        Observer.Observe('second -16', Format(R.Opt::C, -16));
        Observer.Expect('first 2', 'Fi');
        Observer.Expect('second 2', 'Se');
        Observer.Expect('first -2', 'Fi');
        Observer.Expect('second -2', 'Se');
        Observer.Expect('first 16', 'First           ');
        Observer.Expect('second 16', 'Second          ');
        Observer.Expect('first -16', 'First');
        Observer.Expect('second -16', 'Second');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionField_LengthAndFormatNumber_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 16, 1', Format(R.Opt::"A-B", 16, 1));
        Observer.Observe('second 16, 1', Format(R.Opt::C, 16, 1));
        Observer.Observe('first 4, 2', Format(R.Opt::"A-B", 4, 2));
        Observer.Observe('second 4, 2', Format(R.Opt::C, 4, 2));
        Observer.Observe('first -4, 2', Format(R.Opt::"A-B", -4, 2));
        Observer.Observe('second -4, 2', Format(R.Opt::C, -4, 2));
        Observer.Observe('first 4, 9', Format(R.Opt::"A-B", 4, 9));
        Observer.Observe('second 4, 9', Format(R.Opt::C, 4, 9));
        Observer.Expect('first 16, 1', 'First           ');
        Observer.Expect('second 16, 1', 'Second          ');
        Observer.Expect('first 4, 2', '0   ');
        Observer.Expect('second 4, 2', '1   ');
        Observer.Expect('first -4, 2', '0');
        Observer.Expect('second -4, 2', '1');
        Observer.Expect('first 4, 9', '0   ');
        Observer.Expect('second 4, 9', '1   ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionField_FormatString_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, <Text>', Format(R.Opt::"A-B", 0, '<Text>'));
        Observer.Observe('second 0, <Text>', Format(R.Opt::C, 0, '<Text>'));
        Observer.Observe('first 0, <Number>', Format(R.Opt::"A-B", 0, '<Number>'));
        Observer.Observe('second 0, <Number>', Format(R.Opt::C, 0, '<Number>'));
        Observer.Observe('first 0, <Standard Format,0>', Format(R.Opt::"A-B", 0, '<Standard Format,0>'));
        Observer.Observe('second 0, <Standard Format,0>', Format(R.Opt::C, 0, '<Standard Format,0>'));
        Observer.Observe('first 0, <Standard Format,1>', Format(R.Opt::"A-B", 0, '<Standard Format,1>'));
        Observer.Observe('second 0, <Standard Format,1>', Format(R.Opt::C, 0, '<Standard Format,1>'));
        Observer.Observe('first 0, <Standard Format,2>', Format(R.Opt::"A-B", 0, '<Standard Format,2>'));
        Observer.Observe('second 0, <Standard Format,2>', Format(R.Opt::C, 0, '<Standard Format,2>'));
        Observer.Observe('first 0, <Standard Format,9>', Format(R.Opt::"A-B", 0, '<Standard Format,9>'));
        Observer.Observe('second 0, <Standard Format,9>', Format(R.Opt::C, 0, '<Standard Format,9>'));
        Observer.Observe('first 16, <Text>', Format(R.Opt::"A-B", 16, '<Text>'));
        Observer.Observe('second 16, <Text>', Format(R.Opt::C, 16, '<Text>'));
        Observer.Expect('first 0, <Text>', 'First');
        Observer.Expect('second 0, <Text>', 'Second');
        Observer.Expect('first 0, <Number>', '0');
        Observer.Expect('second 0, <Number>', '1');
        Observer.Expect('first 0, <Standard Format,0>', 'First');
        Observer.Expect('second 0, <Standard Format,0>', 'Second');
        Observer.Expect('first 0, <Standard Format,1>', 'First');
        Observer.Expect('second 0, <Standard Format,1>', 'Second');
        Observer.Expect('first 0, <Standard Format,2>', '0');
        Observer.Expect('second 0, <Standard Format,2>', '1');
        Observer.Expect('first 0, <Standard Format,9>', '0');
        Observer.Expect('second 0, <Standard Format,9>', '1');
        Observer.Expect('first 16, <Text>', 'First           ');
        Observer.Expect('second 16, <Text>', 'Second          ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionMLField_FormatNumber_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, 0', Format(R.OptML::"A-B", 0, 0));
        Observer.Observe('second 0, 0', Format(R.OptML::C, 0, 0));
        Observer.Observe('first 0, 1', Format(R.OptML::"A-B", 0, 1));
        Observer.Observe('second 0, 1', Format(R.OptML::C, 0, 1));
        Observer.Observe('first 0, 2', Format(R.OptML::"A-B", 0, 2));
        Observer.Observe('second 0, 2', Format(R.OptML::C, 0, 2));
        Observer.Observe('first 0, 9', Format(R.OptML::"A-B", 0, 9));
        Observer.Observe('second 0, 9', Format(R.OptML::C, 0, 9));
        Observer.Expect('first 0, 0', 'English One');
        Observer.Expect('second 0, 0', 'English Two');
        Observer.Expect('first 0, 1', 'English One');
        Observer.Expect('second 0, 1', 'English Two');
        Observer.Expect('first 0, 2', '0');
        Observer.Expect('second 0, 2', '1');
        Observer.Expect('first 0, 9', '0');
        Observer.Expect('second 0, 9', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionMLField_Length_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 2', Format(R.OptML::"A-B", 2));
        Observer.Observe('second 2', Format(R.OptML::C, 2));
        Observer.Observe('first -2', Format(R.OptML::"A-B", -2));
        Observer.Observe('second -2', Format(R.OptML::C, -2));
        Observer.Observe('first 16', Format(R.OptML::"A-B", 16));
        Observer.Observe('second 16', Format(R.OptML::C, 16));
        Observer.Observe('first -16', Format(R.OptML::"A-B", -16));
        Observer.Observe('second -16', Format(R.OptML::C, -16));
        Observer.Expect('first 2', 'En');
        Observer.Expect('second 2', 'En');
        Observer.Expect('first -2', 'En');
        Observer.Expect('second -2', 'En');
        Observer.Expect('first 16', 'English One     ');
        Observer.Expect('second 16', 'English Two     ');
        Observer.Expect('first -16', 'English One');
        Observer.Expect('second -16', 'English Two');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionMLField_LengthAndFormatNumber_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 16, 1', Format(R.OptML::"A-B", 16, 1));
        Observer.Observe('second 16, 1', Format(R.OptML::C, 16, 1));
        Observer.Observe('first 4, 2', Format(R.OptML::"A-B", 4, 2));
        Observer.Observe('second 4, 2', Format(R.OptML::C, 4, 2));
        Observer.Observe('first -4, 2', Format(R.OptML::"A-B", -4, 2));
        Observer.Observe('second -4, 2', Format(R.OptML::C, -4, 2));
        Observer.Observe('first 4, 9', Format(R.OptML::"A-B", 4, 9));
        Observer.Observe('second 4, 9', Format(R.OptML::C, 4, 9));
        Observer.Expect('first 16, 1', 'English One     ');
        Observer.Expect('second 16, 1', 'English Two     ');
        Observer.Expect('first 4, 2', '0   ');
        Observer.Expect('second 4, 2', '1   ');
        Observer.Expect('first -4, 2', '0');
        Observer.Expect('second -4, 2', '1');
        Observer.Expect('first 4, 9', '0   ');
        Observer.Expect('second 4, 9', '1   ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionMLField_FormatString_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, <Text>', Format(R.OptML::"A-B", 0, '<Text>'));
        Observer.Observe('second 0, <Text>', Format(R.OptML::C, 0, '<Text>'));
        Observer.Observe('first 0, <Number>', Format(R.OptML::"A-B", 0, '<Number>'));
        Observer.Observe('second 0, <Number>', Format(R.OptML::C, 0, '<Number>'));
        Observer.Observe('first 0, <Standard Format,0>', Format(R.OptML::"A-B", 0, '<Standard Format,0>'));
        Observer.Observe('second 0, <Standard Format,0>', Format(R.OptML::C, 0, '<Standard Format,0>'));
        Observer.Observe('first 0, <Standard Format,1>', Format(R.OptML::"A-B", 0, '<Standard Format,1>'));
        Observer.Observe('second 0, <Standard Format,1>', Format(R.OptML::C, 0, '<Standard Format,1>'));
        Observer.Observe('first 0, <Standard Format,2>', Format(R.OptML::"A-B", 0, '<Standard Format,2>'));
        Observer.Observe('second 0, <Standard Format,2>', Format(R.OptML::C, 0, '<Standard Format,2>'));
        Observer.Observe('first 0, <Standard Format,9>', Format(R.OptML::"A-B", 0, '<Standard Format,9>'));
        Observer.Observe('second 0, <Standard Format,9>', Format(R.OptML::C, 0, '<Standard Format,9>'));
        Observer.Observe('first 16, <Text>', Format(R.OptML::"A-B", 16, '<Text>'));
        Observer.Observe('second 16, <Text>', Format(R.OptML::C, 16, '<Text>'));
        Observer.Expect('first 0, <Text>', 'English One');
        Observer.Expect('second 0, <Text>', 'English Two');
        Observer.Expect('first 0, <Number>', '0');
        Observer.Expect('second 0, <Number>', '1');
        Observer.Expect('first 0, <Standard Format,0>', 'English One');
        Observer.Expect('second 0, <Standard Format,0>', 'English Two');
        Observer.Expect('first 0, <Standard Format,1>', 'English One');
        Observer.Expect('second 0, <Standard Format,1>', 'English Two');
        Observer.Expect('first 0, <Standard Format,2>', '0');
        Observer.Expect('second 0, <Standard Format,2>', '1');
        Observer.Expect('first 0, <Standard Format,9>', '0');
        Observer.Expect('second 0, <Standard Format,9>', '1');
        Observer.Expect('first 16, <Text>', 'English One     ');
        Observer.Expect('second 16, <Text>', 'English Two     ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_NoCaptionField_FormatNumber_GivesMemberNameOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, 0', Format(R.OptSame::X, 0, 0));
        Observer.Observe('second 0, 0', Format(R.OptSame::Y, 0, 0));
        Observer.Observe('first 0, 1', Format(R.OptSame::X, 0, 1));
        Observer.Observe('second 0, 1', Format(R.OptSame::Y, 0, 1));
        Observer.Observe('first 0, 2', Format(R.OptSame::X, 0, 2));
        Observer.Observe('second 0, 2', Format(R.OptSame::Y, 0, 2));
        Observer.Observe('first 0, 9', Format(R.OptSame::X, 0, 9));
        Observer.Observe('second 0, 9', Format(R.OptSame::Y, 0, 9));
        Observer.Expect('first 0, 0', 'X');
        Observer.Expect('second 0, 0', 'Y');
        Observer.Expect('first 0, 1', 'X');
        Observer.Expect('second 0, 1', 'Y');
        Observer.Expect('first 0, 2', '0');
        Observer.Expect('second 0, 2', '1');
        Observer.Expect('first 0, 9', '0');
        Observer.Expect('second 0, 9', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_NoCaptionField_Length_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 2', Format(R.OptSame::X, 2));
        Observer.Observe('second 2', Format(R.OptSame::Y, 2));
        Observer.Observe('first -2', Format(R.OptSame::X, -2));
        Observer.Observe('second -2', Format(R.OptSame::Y, -2));
        Observer.Observe('first 16', Format(R.OptSame::X, 16));
        Observer.Observe('second 16', Format(R.OptSame::Y, 16));
        Observer.Observe('first -16', Format(R.OptSame::X, -16));
        Observer.Observe('second -16', Format(R.OptSame::Y, -16));
        Observer.Expect('first 2', 'X ');
        Observer.Expect('second 2', 'Y ');
        Observer.Expect('first -2', 'X');
        Observer.Expect('second -2', 'Y');
        Observer.Expect('first 16', 'X               ');
        Observer.Expect('second 16', 'Y               ');
        Observer.Expect('first -16', 'X');
        Observer.Expect('second -16', 'Y');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_NoCaptionField_LengthAndFormatNumber_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 16, 1', Format(R.OptSame::X, 16, 1));
        Observer.Observe('second 16, 1', Format(R.OptSame::Y, 16, 1));
        Observer.Observe('first 4, 2', Format(R.OptSame::X, 4, 2));
        Observer.Observe('second 4, 2', Format(R.OptSame::Y, 4, 2));
        Observer.Observe('first -4, 2', Format(R.OptSame::X, -4, 2));
        Observer.Observe('second -4, 2', Format(R.OptSame::Y, -4, 2));
        Observer.Observe('first 4, 9', Format(R.OptSame::X, 4, 9));
        Observer.Observe('second 4, 9', Format(R.OptSame::Y, 4, 9));
        Observer.Expect('first 16, 1', 'X               ');
        Observer.Expect('second 16, 1', 'Y               ');
        Observer.Expect('first 4, 2', '0   ');
        Observer.Expect('second 4, 2', '1   ');
        Observer.Expect('first -4, 2', '0');
        Observer.Expect('second -4, 2', '1');
        Observer.Expect('first 4, 9', '0   ');
        Observer.Expect('second 4, 9', '1   ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_NoCaptionField_FormatString_GivesMemberNameOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, <Text>', Format(R.OptSame::X, 0, '<Text>'));
        Observer.Observe('second 0, <Text>', Format(R.OptSame::Y, 0, '<Text>'));
        Observer.Observe('first 0, <Number>', Format(R.OptSame::X, 0, '<Number>'));
        Observer.Observe('second 0, <Number>', Format(R.OptSame::Y, 0, '<Number>'));
        Observer.Observe('first 0, <Standard Format,0>', Format(R.OptSame::X, 0, '<Standard Format,0>'));
        Observer.Observe('second 0, <Standard Format,0>', Format(R.OptSame::Y, 0, '<Standard Format,0>'));
        Observer.Observe('first 0, <Standard Format,1>', Format(R.OptSame::X, 0, '<Standard Format,1>'));
        Observer.Observe('second 0, <Standard Format,1>', Format(R.OptSame::Y, 0, '<Standard Format,1>'));
        Observer.Observe('first 0, <Standard Format,2>', Format(R.OptSame::X, 0, '<Standard Format,2>'));
        Observer.Observe('second 0, <Standard Format,2>', Format(R.OptSame::Y, 0, '<Standard Format,2>'));
        Observer.Observe('first 0, <Standard Format,9>', Format(R.OptSame::X, 0, '<Standard Format,9>'));
        Observer.Observe('second 0, <Standard Format,9>', Format(R.OptSame::Y, 0, '<Standard Format,9>'));
        Observer.Observe('first 16, <Text>', Format(R.OptSame::X, 16, '<Text>'));
        Observer.Observe('second 16, <Text>', Format(R.OptSame::Y, 16, '<Text>'));
        Observer.Expect('first 0, <Text>', 'X');
        Observer.Expect('second 0, <Text>', 'Y');
        Observer.Expect('first 0, <Number>', '0');
        Observer.Expect('second 0, <Number>', '1');
        Observer.Expect('first 0, <Standard Format,0>', 'X');
        Observer.Expect('second 0, <Standard Format,0>', 'Y');
        Observer.Expect('first 0, <Standard Format,1>', 'X');
        Observer.Expect('second 0, <Standard Format,1>', 'Y');
        Observer.Expect('first 0, <Standard Format,2>', '0');
        Observer.Expect('second 0, <Standard Format,2>', '1');
        Observer.Expect('first 0, <Standard Format,9>', '0');
        Observer.Expect('second 0, <Standard Format,9>', '1');
        Observer.Expect('first 16, <Text>', 'X               ');
        Observer.Expect('second 16, <Text>', 'Y               ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_BlankCaptionField_FormatNumber_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, 0', Format(R.OptCaptionBlank::"M 1", 0, 0));
        Observer.Observe('second 0, 0', Format(R.OptCaptionBlank::"M 2", 0, 0));
        Observer.Observe('first 0, 1', Format(R.OptCaptionBlank::"M 1", 0, 1));
        Observer.Observe('second 0, 1', Format(R.OptCaptionBlank::"M 2", 0, 1));
        Observer.Observe('first 0, 2', Format(R.OptCaptionBlank::"M 1", 0, 2));
        Observer.Observe('second 0, 2', Format(R.OptCaptionBlank::"M 2", 0, 2));
        Observer.Observe('first 0, 9', Format(R.OptCaptionBlank::"M 1", 0, 9));
        Observer.Observe('second 0, 9', Format(R.OptCaptionBlank::"M 2", 0, 9));
        Observer.Expect('first 0, 0', ' ');
        Observer.Expect('second 0, 0', 'Caption Two');
        Observer.Expect('first 0, 1', ' ');
        Observer.Expect('second 0, 1', 'Caption Two');
        Observer.Expect('first 0, 2', '0');
        Observer.Expect('second 0, 2', '1');
        Observer.Expect('first 0, 9', '0');
        Observer.Expect('second 0, 9', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_BlankCaptionField_Length_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 2', Format(R.OptCaptionBlank::"M 1", 2));
        Observer.Observe('second 2', Format(R.OptCaptionBlank::"M 2", 2));
        Observer.Observe('first -2', Format(R.OptCaptionBlank::"M 1", -2));
        Observer.Observe('second -2', Format(R.OptCaptionBlank::"M 2", -2));
        Observer.Observe('first 16', Format(R.OptCaptionBlank::"M 1", 16));
        Observer.Observe('second 16', Format(R.OptCaptionBlank::"M 2", 16));
        Observer.Observe('first -16', Format(R.OptCaptionBlank::"M 1", -16));
        Observer.Observe('second -16', Format(R.OptCaptionBlank::"M 2", -16));
        Observer.Expect('first 2', '  ');
        Observer.Expect('second 2', 'Ca');
        Observer.Expect('first -2', ' ');
        Observer.Expect('second -2', 'Ca');
        Observer.Expect('first 16', '                ');
        Observer.Expect('second 16', 'Caption Two     ');
        Observer.Expect('first -16', ' ');
        Observer.Expect('second -16', 'Caption Two');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_BlankCaptionField_LengthAndFormatNumber_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 16, 1', Format(R.OptCaptionBlank::"M 1", 16, 1));
        Observer.Observe('second 16, 1', Format(R.OptCaptionBlank::"M 2", 16, 1));
        Observer.Observe('first 4, 2', Format(R.OptCaptionBlank::"M 1", 4, 2));
        Observer.Observe('second 4, 2', Format(R.OptCaptionBlank::"M 2", 4, 2));
        Observer.Observe('first -4, 2', Format(R.OptCaptionBlank::"M 1", -4, 2));
        Observer.Observe('second -4, 2', Format(R.OptCaptionBlank::"M 2", -4, 2));
        Observer.Observe('first 4, 9', Format(R.OptCaptionBlank::"M 1", 4, 9));
        Observer.Observe('second 4, 9', Format(R.OptCaptionBlank::"M 2", 4, 9));
        Observer.Expect('first 16, 1', '                ');
        Observer.Expect('second 16, 1', 'Caption Two     ');
        Observer.Expect('first 4, 2', '0   ');
        Observer.Expect('second 4, 2', '1   ');
        Observer.Expect('first -4, 2', '0');
        Observer.Expect('second -4, 2', '1');
        Observer.Expect('first 4, 9', '0   ');
        Observer.Expect('second 4, 9', '1   ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_BlankCaptionField_FormatString_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, <Text>', Format(R.OptCaptionBlank::"M 1", 0, '<Text>'));
        Observer.Observe('second 0, <Text>', Format(R.OptCaptionBlank::"M 2", 0, '<Text>'));
        Observer.Observe('first 0, <Number>', Format(R.OptCaptionBlank::"M 1", 0, '<Number>'));
        Observer.Observe('second 0, <Number>', Format(R.OptCaptionBlank::"M 2", 0, '<Number>'));
        Observer.Observe('first 0, <Standard Format,0>', Format(R.OptCaptionBlank::"M 1", 0, '<Standard Format,0>'));
        Observer.Observe('second 0, <Standard Format,0>', Format(R.OptCaptionBlank::"M 2", 0, '<Standard Format,0>'));
        Observer.Observe('first 0, <Standard Format,1>', Format(R.OptCaptionBlank::"M 1", 0, '<Standard Format,1>'));
        Observer.Observe('second 0, <Standard Format,1>', Format(R.OptCaptionBlank::"M 2", 0, '<Standard Format,1>'));
        Observer.Observe('first 0, <Standard Format,2>', Format(R.OptCaptionBlank::"M 1", 0, '<Standard Format,2>'));
        Observer.Observe('second 0, <Standard Format,2>', Format(R.OptCaptionBlank::"M 2", 0, '<Standard Format,2>'));
        Observer.Observe('first 0, <Standard Format,9>', Format(R.OptCaptionBlank::"M 1", 0, '<Standard Format,9>'));
        Observer.Observe('second 0, <Standard Format,9>', Format(R.OptCaptionBlank::"M 2", 0, '<Standard Format,9>'));
        Observer.Observe('first 16, <Text>', Format(R.OptCaptionBlank::"M 1", 16, '<Text>'));
        Observer.Observe('second 16, <Text>', Format(R.OptCaptionBlank::"M 2", 16, '<Text>'));
        Observer.Expect('first 0, <Text>', ' ');
        Observer.Expect('second 0, <Text>', 'Caption Two');
        Observer.Expect('first 0, <Number>', '0');
        Observer.Expect('second 0, <Number>', '1');
        Observer.Expect('first 0, <Standard Format,0>', ' ');
        Observer.Expect('second 0, <Standard Format,0>', 'Caption Two');
        Observer.Expect('first 0, <Standard Format,1>', ' ');
        Observer.Expect('second 0, <Standard Format,1>', 'Caption Two');
        Observer.Expect('first 0, <Standard Format,2>', '0');
        Observer.Expect('second 0, <Standard Format,2>', '1');
        Observer.Expect('first 0, <Standard Format,9>', '0');
        Observer.Expect('second 0, <Standard Format,9>', '1');
        Observer.Expect('first 16, <Text>', '                ');
        Observer.Expect('second 16, <Text>', 'Caption Two     ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_MissingCaptionField_FormatNumber_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, 0', Format(R.OptShortCaption::A, 0, 0));
        Observer.Observe('second 0, 0', Format(R.OptShortCaption::B, 0, 0));
        Observer.Observe('first 0, 1', Format(R.OptShortCaption::A, 0, 1));
        Observer.Observe('second 0, 1', Format(R.OptShortCaption::B, 0, 1));
        Observer.Observe('first 0, 2', Format(R.OptShortCaption::A, 0, 2));
        Observer.Observe('second 0, 2', Format(R.OptShortCaption::B, 0, 2));
        Observer.Observe('first 0, 9', Format(R.OptShortCaption::A, 0, 9));
        Observer.Observe('second 0, 9', Format(R.OptShortCaption::B, 0, 9));
        Observer.Expect('first 0, 0', 'Only One');
        Observer.Expect('second 0, 0', 'B');
        Observer.Expect('first 0, 1', 'Only One');
        Observer.Expect('second 0, 1', 'B');
        Observer.Expect('first 0, 2', '0');
        Observer.Expect('second 0, 2', '1');
        Observer.Expect('first 0, 9', '0');
        Observer.Expect('second 0, 9', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_MissingCaptionField_Length_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 2', Format(R.OptShortCaption::A, 2));
        Observer.Observe('second 2', Format(R.OptShortCaption::B, 2));
        Observer.Observe('first -2', Format(R.OptShortCaption::A, -2));
        Observer.Observe('second -2', Format(R.OptShortCaption::B, -2));
        Observer.Observe('first 16', Format(R.OptShortCaption::A, 16));
        Observer.Observe('second 16', Format(R.OptShortCaption::B, 16));
        Observer.Observe('first -16', Format(R.OptShortCaption::A, -16));
        Observer.Observe('second -16', Format(R.OptShortCaption::B, -16));
        Observer.Expect('first 2', 'On');
        Observer.Expect('second 2', 'B ');
        Observer.Expect('first -2', 'On');
        Observer.Expect('second -2', 'B');
        Observer.Expect('first 16', 'Only One        ');
        Observer.Expect('second 16', 'B               ');
        Observer.Expect('first -16', 'Only One');
        Observer.Expect('second -16', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_MissingCaptionField_LengthAndFormatNumber_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 16, 1', Format(R.OptShortCaption::A, 16, 1));
        Observer.Observe('second 16, 1', Format(R.OptShortCaption::B, 16, 1));
        Observer.Observe('first 4, 2', Format(R.OptShortCaption::A, 4, 2));
        Observer.Observe('second 4, 2', Format(R.OptShortCaption::B, 4, 2));
        Observer.Observe('first -4, 2', Format(R.OptShortCaption::A, -4, 2));
        Observer.Observe('second -4, 2', Format(R.OptShortCaption::B, -4, 2));
        Observer.Observe('first 4, 9', Format(R.OptShortCaption::A, 4, 9));
        Observer.Observe('second 4, 9', Format(R.OptShortCaption::B, 4, 9));
        Observer.Expect('first 16, 1', 'Only One        ');
        Observer.Expect('second 16, 1', 'B               ');
        Observer.Expect('first 4, 2', '0   ');
        Observer.Expect('second 4, 2', '1   ');
        Observer.Expect('first -4, 2', '0');
        Observer.Expect('second -4, 2', '1');
        Observer.Expect('first 4, 9', '0   ');
        Observer.Expect('second 4, 9', '1   ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_MissingCaptionField_FormatString_GivesCaptionOrOrdinal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('first 0, <Text>', Format(R.OptShortCaption::A, 0, '<Text>'));
        Observer.Observe('second 0, <Text>', Format(R.OptShortCaption::B, 0, '<Text>'));
        Observer.Observe('first 0, <Number>', Format(R.OptShortCaption::A, 0, '<Number>'));
        Observer.Observe('second 0, <Number>', Format(R.OptShortCaption::B, 0, '<Number>'));
        Observer.Observe('first 0, <Standard Format,0>', Format(R.OptShortCaption::A, 0, '<Standard Format,0>'));
        Observer.Observe('second 0, <Standard Format,0>', Format(R.OptShortCaption::B, 0, '<Standard Format,0>'));
        Observer.Observe('first 0, <Standard Format,1>', Format(R.OptShortCaption::A, 0, '<Standard Format,1>'));
        Observer.Observe('second 0, <Standard Format,1>', Format(R.OptShortCaption::B, 0, '<Standard Format,1>'));
        Observer.Observe('first 0, <Standard Format,2>', Format(R.OptShortCaption::A, 0, '<Standard Format,2>'));
        Observer.Observe('second 0, <Standard Format,2>', Format(R.OptShortCaption::B, 0, '<Standard Format,2>'));
        Observer.Observe('first 0, <Standard Format,9>', Format(R.OptShortCaption::A, 0, '<Standard Format,9>'));
        Observer.Observe('second 0, <Standard Format,9>', Format(R.OptShortCaption::B, 0, '<Standard Format,9>'));
        Observer.Observe('first 16, <Text>', Format(R.OptShortCaption::A, 16, '<Text>'));
        Observer.Observe('second 16, <Text>', Format(R.OptShortCaption::B, 16, '<Text>'));
        Observer.Expect('first 0, <Text>', 'Only One');
        Observer.Expect('second 0, <Text>', 'B');
        Observer.Expect('first 0, <Number>', '0');
        Observer.Expect('second 0, <Number>', '1');
        Observer.Expect('first 0, <Standard Format,0>', 'Only One');
        Observer.Expect('second 0, <Standard Format,0>', 'B');
        Observer.Expect('first 0, <Standard Format,1>', 'Only One');
        Observer.Expect('second 0, <Standard Format,1>', 'B');
        Observer.Expect('first 0, <Standard Format,2>', '0');
        Observer.Expect('second 0, <Standard Format,2>', '1');
        Observer.Expect('first 0, <Standard Format,9>', '0');
        Observer.Expect('second 0, <Standard Format,9>', '1');
        Observer.Expect('first 16, <Text>', 'Only One        ');
        Observer.Expect('second 16, <Text>', 'B               ');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionField_German_KeepsTheCaption()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
        Saved: Integer;
    begin
        Initialize();

        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('first 0, 0', Format(R.Opt::"A-B", 0, 0));
        Observer.Observe('second 0, 0', Format(R.Opt::C, 0, 0));
        Observer.Observe('first 0, 1', Format(R.Opt::"A-B", 0, 1));
        Observer.Observe('second 0, 1', Format(R.Opt::C, 0, 1));
        Observer.Observe('first 0, 2', Format(R.Opt::"A-B", 0, 2));
        Observer.Observe('second 0, 2', Format(R.Opt::C, 0, 2));
        Observer.Observe('first 0, 9', Format(R.Opt::"A-B", 0, 9));
        Observer.Observe('second 0, 9', Format(R.Opt::C, 0, 9));
        Observer.Observe('first 16', Format(R.Opt::"A-B", 16));
        Observer.Observe('second 16', Format(R.Opt::C, 16));
        Observer.Observe('first 0, <Text>', Format(R.Opt::"A-B", 0, '<Text>'));
        Observer.Observe('second 0, <Text>', Format(R.Opt::C, 0, '<Text>'));
        GlobalLanguage(Saved);
        Observer.Expect('first 0, 0', 'First');
        Observer.Expect('second 0, 0', 'Second');
        Observer.Expect('first 0, 1', 'First');
        Observer.Expect('second 0, 1', 'Second');
        Observer.Expect('first 0, 2', '0');
        Observer.Expect('second 0, 2', '1');
        Observer.Expect('first 0, 9', '0');
        Observer.Expect('second 0, 9', '1');
        Observer.Expect('first 16', 'First           ');
        Observer.Expect('second 16', 'Second          ');
        Observer.Expect('first 0, <Text>', 'First');
        Observer.Expect('second 0, <Text>', 'Second');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_OptionCaptionMLField_German_GivesGermanCaption()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
        Saved: Integer;
    begin
        Initialize();

        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('first 0, 0', Format(R.OptML::"A-B", 0, 0));
        Observer.Observe('second 0, 0', Format(R.OptML::C, 0, 0));
        Observer.Observe('first 0, 1', Format(R.OptML::"A-B", 0, 1));
        Observer.Observe('second 0, 1', Format(R.OptML::C, 0, 1));
        Observer.Observe('first 0, 2', Format(R.OptML::"A-B", 0, 2));
        Observer.Observe('second 0, 2', Format(R.OptML::C, 0, 2));
        Observer.Observe('first 0, 9', Format(R.OptML::"A-B", 0, 9));
        Observer.Observe('second 0, 9', Format(R.OptML::C, 0, 9));
        Observer.Observe('first 16', Format(R.OptML::"A-B", 16));
        Observer.Observe('second 16', Format(R.OptML::C, 16));
        Observer.Observe('first 0, <Text>', Format(R.OptML::"A-B", 0, '<Text>'));
        Observer.Observe('second 0, <Text>', Format(R.OptML::C, 0, '<Text>'));
        GlobalLanguage(Saved);
        Observer.Expect('first 0, 0', 'Deutsch Eins');
        Observer.Expect('second 0, 0', 'Deutsch Zwei');
        Observer.Expect('first 0, 1', 'Deutsch Eins');
        Observer.Expect('second 0, 1', 'Deutsch Zwei');
        Observer.Expect('first 0, 2', '0');
        Observer.Expect('second 0, 2', '1');
        Observer.Expect('first 0, 9', '0');
        Observer.Expect('second 0, 9', '1');
        Observer.Expect('first 16', 'Deutsch Eins    ');
        Observer.Expect('second 16', 'Deutsch Zwei    ');
        Observer.Expect('first 0, <Text>', 'Deutsch Eins');
        Observer.Expect('second 0, <Text>', 'Deutsch Zwei');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_StringWithoutField_GivesTheStringItself()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('empty', Format(R.Opt::C, 0, ''));
        Observer.Observe('text', Format(R.Opt::C, 0, 'X'));
        Observer.Expect('empty', '');
        Observer.Expect('text', 'X');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_UnknownFormat_RaisesError()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
        S: Text;
    begin
        Initialize();

        asserterror S := Format(R.Opt::C, 0, -1);
        Observer.ObserveError('minus1');
        asserterror S := Format(R.Opt::C, 0, 3);
        Observer.ObserveError('n3');
        asserterror S := Format(R.Opt::C, 0, 4);
        Observer.ObserveError('n4');
        asserterror S := Format(R.Opt::C, 0, 5);
        Observer.ObserveError('n5');
        asserterror S := Format(R.Opt::C, 0, 6);
        Observer.ObserveError('n6');
        asserterror S := Format(R.Opt::C, 0, 7);
        Observer.ObserveError('n7');
        asserterror S := Format(R.Opt::C, 0, 8);
        Observer.ObserveError('n8');
        asserterror S := Format(R.Opt::C, 0, 10);
        Observer.ObserveError('n10');
        asserterror S := Format(R.Opt::C, 0, '<Integer>');
        Observer.ObserveError('Integer');
        Observer.Expect('minus1|text', 'Standard format number -1 does not exist for the type ''Option''.');
        Observer.Expect('minus1|code', 'InvalidStandardFormat');
        Observer.Expect('n3|text', 'Standard format number 3 does not exist for the type ''Option''.');
        Observer.Expect('n3|code', 'InvalidStandardFormat');
        Observer.Expect('n4|text', 'Standard format number 4 does not exist for the type ''Option''.');
        Observer.Expect('n4|code', 'InvalidStandardFormat');
        Observer.Expect('n5|text', 'Standard format number 5 does not exist for the type ''Option''.');
        Observer.Expect('n5|code', 'InvalidStandardFormat');
        Observer.Expect('n6|text', 'Standard format number 6 does not exist for the type ''Option''.');
        Observer.Expect('n6|code', 'InvalidStandardFormat');
        Observer.Expect('n7|text', 'Standard format number 7 does not exist for the type ''Option''.');
        Observer.Expect('n7|code', 'InvalidStandardFormat');
        Observer.Expect('n8|text', 'Standard format number 8 does not exist for the type ''Option''.');
        Observer.Expect('n8|code', 'InvalidStandardFormat');
        Observer.Expect('n10|text', 'Standard format number 10 does not exist for the type ''Option''.');
        Observer.Expect('n10|code', 'InvalidStandardFormat');
        Observer.Expect('Integer|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer>');
        Observer.Expect('Integer|code', 'InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Format_OptionMember_TwoDigitOrdinal_Length_CutsOrPadsOnTheRight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnE Option Rec";
    begin
        Initialize();

        Observer.Observe('1, 2', Format(R.OptEleven::M10, 1, 2));
        Observer.Observe('-1, 2', Format(R.OptEleven::M10, -1, 2));
        Observer.Observe('1, 9', Format(R.OptEleven::M10, 1, 9));
        Observer.Observe('-1, 9', Format(R.OptEleven::M10, -1, 9));
        Observer.Observe('1, <Number>', Format(R.OptEleven::M10, 1, '<Number>'));
        Observer.Observe('-1, <Number>', Format(R.OptEleven::M10, -1, '<Number>'));
        Observer.Observe('2, 2', Format(R.OptEleven::M10, 2, 2));
        Observer.Observe('4, 2', Format(R.OptEleven::M10, 4, 2));
        Observer.Observe('-4, 2', Format(R.OptEleven::M10, -4, 2));
        Observer.Observe('0, 2', Format(R.OptEleven::M10, 0, 2));
        Observer.Expect('1, 2', '1');
        Observer.Expect('-1, 2', '1');
        Observer.Expect('1, 9', '1');
        Observer.Expect('-1, 9', '1');
        Observer.Expect('1, <Number>', '1');
        Observer.Expect('-1, <Number>', '1');
        Observer.Expect('2, 2', '10');
        Observer.Expect('4, 2', '10  ');
        Observer.Expect('-4, 2', '10');
        Observer.Expect('0, 2', '10');
        Observer.Verify();
    end;
}
