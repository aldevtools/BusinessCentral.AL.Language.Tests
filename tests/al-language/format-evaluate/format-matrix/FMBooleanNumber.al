// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-string-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10188: the <Number> code and the remaining format-string codes on a Boolean (Format(Value, Length, FormatString)).
// Facts: <Number> gives 1 for true and 0 for false, in 1033 and 1031, for a variable, a constant, an expression, a table field, a Variant
//        and a FieldRef value. The code name is case-insensitive. <Number,N> pads to N with blanks (or the filler character) on the right;
//        N 0 and 1 do not pad. Literal text around the code is kept ('Bool: <Number>' gives 'Bool: 1'). An unclosed '<Number' and unknown
//        codes ('<Numbers>', '<Foo>') raise InvalidFormatString. The date, time and number codes not pinned in FMBoolean.al raise
//        InvalidFormatString; '<Comma,.>' and '<Precision,0:0>' give an empty text. '<Standard Format,5..8,10>' raise InvalidStandardFormat
//        with a text that names the type 'Char'. A positive Length pads or cuts the result, a negative Length does not pad.
//        Standard formats 0..10 by number and the codes <Text>, <Integer>, <Sign>, ... are in FMBoolean.al.
// BC versions: 27, 28, 29

table 77757 "LT FM BoolNum Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 77755 "LT FM Boolean Number"
{
    Subtype = Test;

    [TryFunction]
    local procedure TryS(V: Boolean; S: Text; var R: Text)
    begin
        R := Format(V, 0, S);
    end;

    [TryFunction]
    local procedure TryL(V: Boolean; Len: Integer; S: Text; var R: Text)
    begin
        R := Format(V, Len, S);
    end;

    [TryFunction]
    local procedure TryLN(V: Boolean; Len: Integer; N: Integer; var R: Text)
    begin
        R := Format(V, Len, N);
    end;

    local procedure Outcome(Ok: Boolean; R: Text): Text
    begin
        if Ok then
            exit('ok:[' + R + ']');
        exit('err:' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure CellS(var O: Codeunit "Probe Observer"; Name: Text; V: Boolean; S: Text)
    var
        R: Text;
    begin
        ClearLastError();
        O.Observe(Name, Outcome(TryS(V, S, R), R));
    end;

    local procedure CellL(var O: Codeunit "Probe Observer"; Name: Text; V: Boolean; Len: Integer; S: Text)
    var
        R: Text;
    begin
        ClearLastError();
        O.Observe(Name, Outcome(TryL(V, Len, S, R), R));
    end;

    local procedure CellLN(var O: Codeunit "Probe Observer"; Name: Text; V: Boolean; Len: Integer; N: Integer)
    var
        R: Text;
    begin
        ClearLastError();
        O.Observe(Name, Outcome(TryLN(V, Len, N, R), R));
    end;

    [Test]
    procedure Format_BooleanNumberCode_True()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        V: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        V := true;
        CellS(O, '<Number>', V, '<Number>');
        CellS(O, '<Number,5>', V, '<Number,5>');
        CellS(O, '<Number,1>', V, '<Number,1>');
        CellS(O, '<Number,0>', V, '<Number,0>');
        CellS(O, '<Number,2>', V, '<Number,2>');
        CellS(O, 'Bool: <Number>', V, 'Bool: <Number>');
        CellS(O, '<Number> end', V, '<Number> end');
        CellS(O, '<Number><Text>', V, '<Number><Text>');
        CellS(O, '<Text> <Number>', V, '<Text> <Number>');
        CellS(O, '<Number>/<Number>', V, '<Number>/<Number>');
        CellS(O, '<number>', V, '<number>');
        CellS(O, '<NUMBER>', V, '<NUMBER>');
        CellS(O, '<Filler Character,*><Number,5>', V, '<Filler Character,*><Number,5>');
        CellS(O, '<Number,5><Filler Character,*>', V, '<Number,5><Filler Character,*>');
        CellS(O, '<Number', V, '<Number');
        CellS(O, 'Number', V, 'Number');
        CellS(O, '<Numbers>', V, '<Numbers>');
        CellS(O, '<Foo>', V, '<Foo>');
        CellS(O, '<Text><Number,3>', V, '<Text><Number,3>');
        CellS(O, '<Standard Format,2><Number>', V, '<Standard Format,2><Number>');
        GlobalLanguage(Saved);
        O.Expect('<Number>', 'ok:[1]');
        O.Expect('<Number,5>', 'ok:[1    ]');
        O.Expect('<Number,1>', 'ok:[1]');
        O.Expect('<Number,0>', 'ok:[1]');
        O.Expect('<Number,2>', 'ok:[1 ]');
        O.Expect('Bool: <Number>', 'ok:[Bool: 1]');
        O.Expect('<Number> end', 'ok:[1 end]');
        O.Expect('<Number><Text>', 'ok:[1Yes]');
        O.Expect('<Text> <Number>', 'ok:[Yes 1]');
        O.Expect('<Number>/<Number>', 'ok:[1/1]');
        O.Expect('<number>', 'ok:[1]');
        O.Expect('<NUMBER>', 'ok:[1]');
        O.Expect('<Filler Character,*><Number,5>', 'ok:[1****]');
        O.Expect('<Number,5><Filler Character,*>', 'ok:[1****]');
        O.Expect('<Number', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number');
        O.Expect('Number', 'ok:[Number]');
        O.Expect('<Numbers>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Numbers>');
        O.Expect('<Foo>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Foo>');
        O.Expect('<Text><Number,3>', 'ok:[Yes1  ]');
        O.Expect('<Standard Format,2><Number>', 'ok:[11]');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanNumberCode_False()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        V: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        V := false;
        CellS(O, '<Number>', V, '<Number>');
        CellS(O, '<Number,5>', V, '<Number,5>');
        CellS(O, '<Number,1>', V, '<Number,1>');
        CellS(O, '<Number,0>', V, '<Number,0>');
        CellS(O, '<Number,2>', V, '<Number,2>');
        CellS(O, 'Bool: <Number>', V, 'Bool: <Number>');
        CellS(O, '<Number> end', V, '<Number> end');
        CellS(O, '<Number><Text>', V, '<Number><Text>');
        CellS(O, '<Text> <Number>', V, '<Text> <Number>');
        CellS(O, '<Number>/<Number>', V, '<Number>/<Number>');
        CellS(O, '<number>', V, '<number>');
        CellS(O, '<NUMBER>', V, '<NUMBER>');
        CellS(O, '<Filler Character,*><Number,5>', V, '<Filler Character,*><Number,5>');
        CellS(O, '<Number,5><Filler Character,*>', V, '<Number,5><Filler Character,*>');
        CellS(O, '<Number', V, '<Number');
        CellS(O, 'Number', V, 'Number');
        CellS(O, '<Numbers>', V, '<Numbers>');
        CellS(O, '<Foo>', V, '<Foo>');
        CellS(O, '<Text><Number,3>', V, '<Text><Number,3>');
        CellS(O, '<Standard Format,2><Number>', V, '<Standard Format,2><Number>');
        GlobalLanguage(Saved);
        O.Expect('<Number>', 'ok:[0]');
        O.Expect('<Number,5>', 'ok:[0    ]');
        O.Expect('<Number,1>', 'ok:[0]');
        O.Expect('<Number,0>', 'ok:[0]');
        O.Expect('<Number,2>', 'ok:[0 ]');
        O.Expect('Bool: <Number>', 'ok:[Bool: 0]');
        O.Expect('<Number> end', 'ok:[0 end]');
        O.Expect('<Number><Text>', 'ok:[0No]');
        O.Expect('<Text> <Number>', 'ok:[No 0]');
        O.Expect('<Number>/<Number>', 'ok:[0/0]');
        O.Expect('<number>', 'ok:[0]');
        O.Expect('<NUMBER>', 'ok:[0]');
        O.Expect('<Filler Character,*><Number,5>', 'ok:[0****]');
        O.Expect('<Number,5><Filler Character,*>', 'ok:[0****]');
        O.Expect('<Number', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number');
        O.Expect('Number', 'ok:[Number]');
        O.Expect('<Numbers>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Numbers>');
        O.Expect('<Foo>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Foo>');
        O.Expect('<Text><Number,3>', 'ok:[No0  ]');
        O.Expect('<Standard Format,2><Number>', 'ok:[00]');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanOtherCodes_True()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        V: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        V := true;
        CellS(O, '<Standard Format,5>', V, '<Standard Format,5>');
        CellS(O, '<Standard Format,6>', V, '<Standard Format,6>');
        CellS(O, '<Standard Format,7>', V, '<Standard Format,7>');
        CellS(O, '<Standard Format,8>', V, '<Standard Format,8>');
        CellS(O, '<Standard Format,10>', V, '<Standard Format,10>');
        CellS(O, '<Month>', V, '<Month>');
        CellS(O, '<Month Text>', V, '<Month Text>');
        CellS(O, '<Year>', V, '<Year>');
        CellS(O, '<Year4>', V, '<Year4>');
        CellS(O, '<Quarter>', V, '<Quarter>');
        CellS(O, '<Week>', V, '<Week>');
        CellS(O, '<Weekday>', V, '<Weekday>');
        CellS(O, '<Weekday Text>', V, '<Weekday Text>');
        CellS(O, '<Closing>', V, '<Closing>');
        CellS(O, '<Hours12>', V, '<Hours12>');
        CellS(O, '<Minutes>', V, '<Minutes>');
        CellS(O, '<Seconds>', V, '<Seconds>');
        CellS(O, '<Second dec>', V, '<Second dec>');
        CellS(O, '<Thousands>', V, '<Thousands>');
        CellS(O, '<AM/PM>', V, '<AM/PM>');
        CellS(O, '<Integer Thousand>', V, '<Integer Thousand>');
        CellS(O, '<Comma,.>', V, '<Comma,.>');
        CellS(O, '<Precision,0:0>', V, '<Precision,0:0>');
        GlobalLanguage(Saved);
        O.Expect('<Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,6>', 'err:InvalidStandardFormat:Standard format number 6 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,7>', 'err:InvalidStandardFormat:Standard format number 7 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,8>', 'err:InvalidStandardFormat:Standard format number 8 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,10>', 'err:InvalidStandardFormat:Standard format number 10 does not exist for the type ''Char''.');
        O.Expect('<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month>');
        O.Expect('<Month Text>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month Text>');
        O.Expect('<Year>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Year>x');
        O.Expect('<Year4>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Year4>');
        O.Expect('<Quarter>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Quarter>');
        O.Expect('<Week>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Week>');
        O.Expect('<Weekday>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Weekday>');
        O.Expect('<Weekday Text>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Weekday Text>');
        O.Expect('<Closing>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Closing>');
        O.Expect('<Hours12>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Hours12>');
        O.Expect('<Minutes>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Minutes>');
        O.Expect('<Seconds>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Seconds>');
        O.Expect('<Second dec>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Second dec>');
        O.Expect('<Thousands>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Thousands>');
        O.Expect('<AM/PM>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<AM/PM>');
        O.Expect('<Integer Thousand>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Integer Thousand>');
        O.Expect('<Comma,.>', 'ok:[]');
        O.Expect('<Precision,0:0>', 'ok:[]');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanOtherCodes_False()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        V: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        V := false;
        CellS(O, '<Standard Format,5>', V, '<Standard Format,5>');
        CellS(O, '<Standard Format,6>', V, '<Standard Format,6>');
        CellS(O, '<Standard Format,7>', V, '<Standard Format,7>');
        CellS(O, '<Standard Format,8>', V, '<Standard Format,8>');
        CellS(O, '<Standard Format,10>', V, '<Standard Format,10>');
        CellS(O, '<Month>', V, '<Month>');
        CellS(O, '<Month Text>', V, '<Month Text>');
        CellS(O, '<Year>', V, '<Year>');
        CellS(O, '<Year4>', V, '<Year4>');
        CellS(O, '<Quarter>', V, '<Quarter>');
        CellS(O, '<Week>', V, '<Week>');
        CellS(O, '<Weekday>', V, '<Weekday>');
        CellS(O, '<Weekday Text>', V, '<Weekday Text>');
        CellS(O, '<Closing>', V, '<Closing>');
        CellS(O, '<Hours12>', V, '<Hours12>');
        CellS(O, '<Minutes>', V, '<Minutes>');
        CellS(O, '<Seconds>', V, '<Seconds>');
        CellS(O, '<Second dec>', V, '<Second dec>');
        CellS(O, '<Thousands>', V, '<Thousands>');
        CellS(O, '<AM/PM>', V, '<AM/PM>');
        CellS(O, '<Integer Thousand>', V, '<Integer Thousand>');
        CellS(O, '<Comma,.>', V, '<Comma,.>');
        CellS(O, '<Precision,0:0>', V, '<Precision,0:0>');
        GlobalLanguage(Saved);
        O.Expect('<Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,6>', 'err:InvalidStandardFormat:Standard format number 6 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,7>', 'err:InvalidStandardFormat:Standard format number 7 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,8>', 'err:InvalidStandardFormat:Standard format number 8 does not exist for the type ''Char''.');
        O.Expect('<Standard Format,10>', 'err:InvalidStandardFormat:Standard format number 10 does not exist for the type ''Char''.');
        O.Expect('<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month>');
        O.Expect('<Month Text>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month Text>');
        O.Expect('<Year>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Year>x');
        O.Expect('<Year4>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Year4>');
        O.Expect('<Quarter>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Quarter>');
        O.Expect('<Week>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Week>');
        O.Expect('<Weekday>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Weekday>');
        O.Expect('<Weekday Text>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Weekday Text>');
        O.Expect('<Closing>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Closing>');
        O.Expect('<Hours12>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Hours12>');
        O.Expect('<Minutes>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Minutes>');
        O.Expect('<Seconds>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Seconds>');
        O.Expect('<Second dec>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Second dec>');
        O.Expect('<Thousands>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Thousands>');
        O.Expect('<AM/PM>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<AM/PM>');
        O.Expect('<Integer Thousand>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Integer Thousand>');
        O.Expect('<Comma,.>', 'ok:[]');
        O.Expect('<Precision,0:0>', 'ok:[]');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanLength_True()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        V: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        V := true;
        CellL(O, 'len5 <Number>', V, 5, '<Number>');
        CellL(O, 'len-5 <Number>', V, -5, '<Number>');
        CellL(O, 'len1 <Number>', V, 1, '<Number>');
        CellL(O, 'len1 Bool: <Number>', V, 1, 'Bool: <Number>');
        CellL(O, 'len5 <Text>', V, 5, '<Text>');
        CellL(O, 'len2 <Text>', V, 2, '<Text>');
        CellL(O, 'len-5 <Text>', V, -5, '<Text>');
        CellLN(O, 'len5 n0', V, 5, 0);
        CellLN(O, 'len-5 n0', V, -5, 0);
        CellLN(O, 'len2 n0', V, 2, 0);
        CellLN(O, 'len5 n2', V, 5, 2);
        CellLN(O, 'len-5 n2', V, -5, 2);
        CellLN(O, 'len5 n9', V, 5, 9);
        CellLN(O, 'len2 n9', V, 2, 9);
        GlobalLanguage(Saved);
        O.Expect('len5 <Number>', 'ok:[1    ]');
        O.Expect('len-5 <Number>', 'ok:[1]');
        O.Expect('len1 <Number>', 'ok:[1]');
        O.Expect('len1 Bool: <Number>', 'ok:[B]');
        O.Expect('len5 <Text>', 'ok:[Yes  ]');
        O.Expect('len2 <Text>', 'ok:[Ye]');
        O.Expect('len-5 <Text>', 'ok:[Yes]');
        O.Expect('len5 n0', 'ok:[Yes  ]');
        O.Expect('len-5 n0', 'ok:[Yes]');
        O.Expect('len2 n0', 'ok:[Ye]');
        O.Expect('len5 n2', 'ok:[1    ]');
        O.Expect('len-5 n2', 'ok:[1]');
        O.Expect('len5 n9', 'ok:[true ]');
        O.Expect('len2 n9', 'ok:[tr]');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanLength_False()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        V: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        V := false;
        CellL(O, 'len5 <Number>', V, 5, '<Number>');
        CellL(O, 'len-5 <Number>', V, -5, '<Number>');
        CellL(O, 'len1 <Number>', V, 1, '<Number>');
        CellL(O, 'len1 Bool: <Number>', V, 1, 'Bool: <Number>');
        CellL(O, 'len5 <Text>', V, 5, '<Text>');
        CellL(O, 'len2 <Text>', V, 2, '<Text>');
        CellL(O, 'len-5 <Text>', V, -5, '<Text>');
        CellLN(O, 'len5 n0', V, 5, 0);
        CellLN(O, 'len-5 n0', V, -5, 0);
        CellLN(O, 'len2 n0', V, 2, 0);
        CellLN(O, 'len5 n2', V, 5, 2);
        CellLN(O, 'len-5 n2', V, -5, 2);
        CellLN(O, 'len5 n9', V, 5, 9);
        CellLN(O, 'len2 n9', V, 2, 9);
        GlobalLanguage(Saved);
        O.Expect('len5 <Number>', 'ok:[0    ]');
        O.Expect('len-5 <Number>', 'ok:[0]');
        O.Expect('len1 <Number>', 'ok:[0]');
        O.Expect('len1 Bool: <Number>', 'ok:[B]');
        O.Expect('len5 <Text>', 'ok:[No   ]');
        O.Expect('len2 <Text>', 'ok:[No]');
        O.Expect('len-5 <Text>', 'ok:[No]');
        O.Expect('len5 n0', 'ok:[No   ]');
        O.Expect('len-5 n0', 'ok:[No]');
        O.Expect('len2 n0', 'ok:[No]');
        O.Expect('len5 n2', 'ok:[0    ]');
        O.Expect('len-5 n2', 'ok:[0]');
        O.Expect('len5 n9', 'ok:[false]');
        O.Expect('len2 n9', 'ok:[fa]');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanNumber_Literals()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        B: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        B := true;
        O.Observe('var true <Number>', Format(B, 0, '<Number>'));
        O.Observe('var true Bool: <Number>', Format(B, 0, 'Bool: <Number>'));
        B := false;
        O.Observe('var false <Number>', Format(B, 0, '<Number>'));
        O.Observe('var false Bool: <Number>', Format(B, 0, 'Bool: <Number>'));
        O.Observe('const true <Number>', Format(true, 0, '<Number>'));
        O.Observe('const false <Number>', Format(false, 0, '<Number>'));
        O.Observe('expr 1=1 <Number>', Format(1 = 1, 0, '<Number>'));
        O.Observe('expr 1=2 <Number>', Format(1 = 2, 0, '<Number>'));
        O.Observe('not true <Number>', Format(not B, 0, '<Number>'));
        O.Observe('true n2', Format(true, 0, 2));
        O.Observe('false n2', Format(false, 0, 2));
        GlobalLanguage(Saved);
        O.Expect('var true <Number>', '1');
        O.Expect('var true Bool: <Number>', 'Bool: 1');
        O.Expect('var false <Number>', '0');
        O.Expect('var false Bool: <Number>', 'Bool: 0');
        O.Expect('const true <Number>', '1');
        O.Expect('const false <Number>', '0');
        O.Expect('expr 1=1 <Number>', '1');
        O.Expect('expr 1=2 <Number>', '0');
        O.Expect('not true <Number>', '1');
        O.Expect('true n2', '1');
        O.Expect('false n2', '0');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanNumber_FieldVariantFieldRef()
    var
        O: Codeunit "Probe Observer";
        Row: Record "LT FM BoolNum Row";
        RR: RecordRef;
        V: Variant;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Flag := true;
        Row.Insert();
        O.Observe('field true <Number>', Format(Row.Flag, 0, '<Number>'));
        O.Observe('field true Bool: <Number>', Format(Row.Flag, 0, 'Bool: <Number>'));
        Row.Flag := false;
        O.Observe('field false <Number>', Format(Row.Flag, 0, '<Number>'));
        V := true;
        O.Observe('variant true <Number>', Format(V, 0, '<Number>'));
        O.Observe('variant true Bool: <Number>', Format(V, 0, 'Bool: <Number>'));
        V := false;
        O.Observe('variant false <Number>', Format(V, 0, '<Number>'));
        RR.GetTable(Row);
        RR.FindFirst();
        O.Observe('fieldref true <Number>', Format(RR.Field(2).Value, 0, '<Number>'));
        RR.Field(2).Value := false;
        O.Observe('fieldref false <Number>', Format(RR.Field(2).Value, 0, '<Number>'));
        GlobalLanguage(Saved);
        O.Expect('field true <Number>', '1');
        O.Expect('field true Bool: <Number>', 'Bool: 1');
        O.Expect('field false <Number>', '0');
        O.Expect('variant true <Number>', '1');
        O.Expect('variant true Bool: <Number>', 'Bool: 1');
        O.Expect('variant false <Number>', '0');
        O.Expect('fieldref true <Number>', '1');
        O.Expect('fieldref false <Number>', '0');
        O.Verify();
    end;



    [Test]
    procedure Format_BooleanNumber_German()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
        V: Boolean;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        V := true;
        CellS(O, 'true <Number>', V, '<Number>');
        CellS(O, 'true Bool: <Number>', V, 'Bool: <Number>');
        CellS(O, 'true <Number><Text>', V, '<Number><Text>');
        CellS(O, 'true <Number,5>', V, '<Number,5>');
        V := false;
        CellS(O, 'false <Number>', V, '<Number>');
        CellS(O, 'false Bool: <Number>', V, 'Bool: <Number>');
        CellS(O, 'false <Number><Text>', V, '<Number><Text>');
        GlobalLanguage(Saved);
        O.Expect('true <Number>', 'ok:[1]');
        O.Expect('true Bool: <Number>', 'ok:[Bool: 1]');
        O.Expect('true <Number><Text>', 'ok:[1Ja]');
        O.Expect('true <Number,5>', 'ok:[1    ]');
        O.Expect('false <Number>', 'ok:[0]');
        O.Expect('false Bool: <Number>', 'ok:[Bool: 0]');
        O.Expect('false <Number><Text>', 'ok:[0Nein]');
        O.Verify();
    end;


}
