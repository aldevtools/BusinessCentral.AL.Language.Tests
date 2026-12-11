// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-string-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10188 (round 1 of the review of the runner pull request): the code table of a Boolean format string, the codes composed
//        in one string, and the composed string with a Length, for a true and a false value, under GlobalLanguage 1033 and 1031.
//        Format(Value, Length, FormatString); FMBooleanNumber.al holds the single-code cells.
// Facts: a format string for a Boolean splits into literal text and codes; each code adds a fixed piece and the pieces join in order, then the
//        Length cuts or pads the joined text (positive: cut or pad on the right; negative: pad is not added, text is not cut to the length
//        when shorter). <Number> gives 1 or 0, <Text> gives the language's Yes/No text (Ja/Nein in 1031), <Comma,.>, <Precision,0:0> and
//        <Filler Character,*> give an empty piece, <Number,N> pads the digit to N characters (the filler character replaces the blank).
//        An invalid code (<Month> and the other date and time codes) raises InvalidFormatString whatever text or code is around it, with the
//        whole format string in the text; with a Length too. <Standard Format,5> raises InvalidStandardFormat in any position. The cells
//        '<Number><Standard Format,5>' and '<Number><Standard Format,10>' raise an IndexOutOfRange error and
//        '<Number><Standard Format,2>' gives a control character: they pin what BC does, they are not behavior to build on.
//        A true and a false value, and 1033 and 1031, give the same answers apart from the digit, the Yes/No text (Ja/Nein) and the language
//        of the error texts (German under 1031).
// BC versions: 27, 28, 29

codeunit 77761 "LT FM Boolean Compose"
{
    Subtype = Test;

    [TryFunction]
    local procedure TryL(V: Boolean; Len: Integer; S: Text; var R: Text)
    begin
        R := Format(V, Len, S);
    end;

    local procedure Outcome(Ok: Boolean; R: Text): Text
    begin
        if Ok then
            exit('ok:[' + R + ']');
        exit('err:' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure Cell(var O: Codeunit "Probe Observer"; V: Boolean; Len: Integer; S: Text)
    var
        R: Text;
    begin
        ClearLastError();
        O.Observe(Format(Len) + ' ' + S, Outcome(TryL(V, Len, S, R), R));
    end;


    [Test]
    procedure Format_BooleanCodes_True_1033_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, true, 0, '<Number>');
        Cell(O, true, 0, '<Text>');
        Cell(O, true, 0, '<Month>');
        Cell(O, true, 0, '<Comma,.>');
        Cell(O, true, 0, '<Filler Character,*>');
        Cell(O, true, 0, '<Number,0>');
        Cell(O, true, 0, '<Number,1>');
        Cell(O, true, 0, '<Number,2>');
        Cell(O, true, 0, '<Number,3>');
        Cell(O, true, 0, '<Number,4>');
        Cell(O, true, 0, '<Number,5>');
        Cell(O, true, 0, '<Number,6>');
        Cell(O, true, 0, '<Number,7>');
        Cell(O, true, 0, '<Number,8>');
        Cell(O, true, 0, '<Number,9>');
        Cell(O, true, 0, '<Number,10>');
        Cell(O, true, 0, '<Number,15>');
        Cell(O, true, 0, '<Number,30>');
        GlobalLanguage(Saved);
        O.Expect('0 <Number>', 'ok:[1]');
        O.Expect('0 <Text>', 'ok:[Yes]');
        O.Expect('0 <Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month>');
        O.Expect('0 <Comma,.>', 'ok:[]');
        O.Expect('0 <Filler Character,*>', 'ok:[]');
        O.Expect('0 <Number,0>', 'ok:[1]');
        O.Expect('0 <Number,1>', 'ok:[1]');
        O.Expect('0 <Number,2>', 'ok:[1 ]');
        O.Expect('0 <Number,3>', 'ok:[1  ]');
        O.Expect('0 <Number,4>', 'ok:[1   ]');
        O.Expect('0 <Number,5>', 'ok:[1    ]');
        O.Expect('0 <Number,6>', 'ok:[1     ]');
        O.Expect('0 <Number,7>', 'ok:[1      ]');
        O.Expect('0 <Number,8>', 'ok:[1       ]');
        O.Expect('0 <Number,9>', 'ok:[1        ]');
        O.Expect('0 <Number,10>', 'ok:[1         ]');
        O.Expect('0 <Number,15>', 'ok:[1              ]');
        O.Expect('0 <Number,30>', 'ok:[1                             ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_True_1033_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, true, 0, 'x<Month>');
        Cell(O, true, 0, '<Month>x');
        Cell(O, true, 0, '<Number><Month>');
        Cell(O, true, 0, '<Month><Number>');
        Cell(O, true, 0, 'Bool: <Number><Month>');
        Cell(O, true, 0, '<Number> <Month>');
        Cell(O, true, 0, '<Number><Comma,.>');
        Cell(O, true, 0, '<Comma,.><Number>');
        Cell(O, true, 0, 'x<Comma,.>y');
        Cell(O, true, 0, '<Precision,0:0><Number>');
        Cell(O, true, 0, '<Number><Precision,0:0>');
        Cell(O, true, 0, 'x <Standard Format,5>');
        Cell(O, true, 0, '<Number><Standard Format,5>');
        Cell(O, true, 0, '<Standard Format,5> x');
        Cell(O, true, 0, '<Standard Format,2> x');
        Cell(O, true, 0, 'x<Standard Format,2>y');
        Cell(O, true, 0, '<Number><Standard Format,2>');
        Cell(O, true, 0, '<Standard Format,2><Number>');
        Cell(O, true, 0, '<Standard Format,2><Standard Format,2>');
        Cell(O, true, 0, '<Number><Standard Format,10>');
        GlobalLanguage(Saved);
        O.Expect('0 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Expect('0 <Month>x', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month>x');
        O.Expect('0 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('0 <Month><Number>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month><Number>');
        O.Expect('0 Bool: <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\Bool: <Number><Month>');
        O.Expect('0 <Number> <Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number> <Month>');
        O.Expect('0 <Number><Comma,.>', 'ok:[1]');
        O.Expect('0 <Comma,.><Number>', 'ok:[1]');
        O.Expect('0 x<Comma,.>y', 'ok:[xy]');
        O.Expect('0 <Precision,0:0><Number>', 'ok:[1]');
        O.Expect('0 <Number><Precision,0:0>', 'ok:[1]');
        O.Expect('0 x <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('0 <Number><Standard Format,5>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Expect('0 <Standard Format,5> x', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('0 <Standard Format,2> x', 'ok:[1 x]');
        O.Expect('0 x<Standard Format,2>y', 'ok:[x1y]');
        O.Expect('0 <Number><Standard Format,2>', 'ok:[1\u0002]');
        O.Expect('0 <Standard Format,2><Number>', 'ok:[11]');
        O.Expect('0 <Standard Format,2><Standard Format,2>', 'ok:[1\u0002]');
        O.Expect('0 <Number><Standard Format,10>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_True_1033_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, true, 0, '<Text><Number>');
        Cell(O, true, 0, '<Number><Number>');
        Cell(O, true, 0, '<Text><Text>');
        Cell(O, true, 0, '<Text> <Number>');
        Cell(O, true, 0, '<Number>,<Text>');
        Cell(O, true, 0, '<Text>x');
        Cell(O, true, 0, '<Filler Character,*><Number>');
        Cell(O, true, 0, '<Number><Filler Character,*>');
        Cell(O, true, 0, '<Filler Character,*><Number,5>');
        Cell(O, true, 0, '<Number,5><Filler Character,*>');
        Cell(O, true, 0, 'x<Filler Character,*>');
        Cell(O, true, 0, '<Filler Character,*><Text>');
        Cell(O, true, 0, '<Filler Character,*><Month>');
        Cell(O, true, 0, '<Number,5><Number,5>');
        Cell(O, true, 0, '<Number,3><Text>');
        Cell(O, true, 0, '<Text><Number,3>');
        Cell(O, true, 0, '<Number,0><Number>');
        Cell(O, true, 0, '<Text,5>');
        Cell(O, true, 0, '<Number,5,3>');
        Cell(O, true, 0, '<Number,x>');
        GlobalLanguage(Saved);
        O.Expect('0 <Text><Number>', 'ok:[Yes1]');
        O.Expect('0 <Number><Number>', 'ok:[11]');
        O.Expect('0 <Text><Text>', 'ok:[YesYes]');
        O.Expect('0 <Text> <Number>', 'ok:[Yes 1]');
        O.Expect('0 <Number>,<Text>', 'ok:[1,Yes]');
        O.Expect('0 <Text>x', 'ok:[Yesx]');
        O.Expect('0 <Filler Character,*><Number>', 'ok:[1]');
        O.Expect('0 <Number><Filler Character,*>', 'ok:[1]');
        O.Expect('0 <Filler Character,*><Number,5>', 'ok:[1****]');
        O.Expect('0 <Number,5><Filler Character,*>', 'ok:[1****]');
        O.Expect('0 x<Filler Character,*>', 'ok:[x]');
        O.Expect('0 <Filler Character,*><Text>', 'ok:[Yes]');
        O.Expect('0 <Filler Character,*><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Filler Character,*><Month>');
        O.Expect('0 <Number,5><Number,5>', 'ok:[1    1    ]');
        O.Expect('0 <Number,3><Text>', 'ok:[1  Yes]');
        O.Expect('0 <Text><Number,3>', 'ok:[Yes1  ]');
        O.Expect('0 <Number,0><Number>', 'ok:[11]');
        O.Expect('0 <Text,5>', 'ok:[Yes  ]');
        O.Expect('0 <Number,5,3>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number,5,3>');
        O.Expect('0 <Number,x>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number,x>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1033_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, true, 5, '<Number>');
        Cell(O, true, 2, '<Number>');
        Cell(O, true, -5, '<Number>');
        Cell(O, true, 5, '<Text>');
        Cell(O, true, 2, '<Text>');
        Cell(O, true, -5, '<Text>');
        Cell(O, true, 5, '<Number><Month>');
        Cell(O, true, 2, '<Number><Month>');
        Cell(O, true, -5, '<Number><Month>');
        Cell(O, true, 5, '<Number><Comma,.>');
        Cell(O, true, 2, '<Number><Comma,.>');
        Cell(O, true, -5, '<Number><Comma,.>');
        Cell(O, true, 5, '<Comma,.>');
        Cell(O, true, 2, '<Comma,.>');
        Cell(O, true, -5, '<Comma,.>');
        Cell(O, true, 5, '<Standard Format,5>');
        Cell(O, true, 2, '<Standard Format,5>');
        Cell(O, true, -5, '<Standard Format,5>');
        Cell(O, true, 5, 'x<Month>');
        Cell(O, true, 2, 'x<Month>');
        GlobalLanguage(Saved);
        O.Expect('5 <Number>', 'ok:[1    ]');
        O.Expect('2 <Number>', 'ok:[1 ]');
        O.Expect('-5 <Number>', 'ok:[1]');
        O.Expect('5 <Text>', 'ok:[Yes  ]');
        O.Expect('2 <Text>', 'ok:[Ye]');
        O.Expect('-5 <Text>', 'ok:[Yes]');
        O.Expect('5 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('2 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('-5 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('5 <Number><Comma,.>', 'ok:[1    ]');
        O.Expect('2 <Number><Comma,.>', 'ok:[1 ]');
        O.Expect('-5 <Number><Comma,.>', 'ok:[1]');
        O.Expect('5 <Comma,.>', 'ok:[     ]');
        O.Expect('2 <Comma,.>', 'ok:[  ]');
        O.Expect('-5 <Comma,.>', 'ok:[]');
        O.Expect('5 <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('2 <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('-5 <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('5 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Expect('2 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1033_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, true, -5, 'x<Month>');
        Cell(O, true, 5, '<Number> <Text>');
        Cell(O, true, 2, '<Number> <Text>');
        Cell(O, true, -5, '<Number> <Text>');
        Cell(O, true, 5, '<Number,5>');
        Cell(O, true, 2, '<Number,5>');
        Cell(O, true, -5, '<Number,5>');
        Cell(O, true, 5, '<Number,9>');
        Cell(O, true, 2, '<Number,9>');
        Cell(O, true, -5, '<Number,9>');
        Cell(O, true, 5, '<Number,10>');
        Cell(O, true, 2, '<Number,10>');
        Cell(O, true, -5, '<Number,10>');
        Cell(O, true, 5, '<Number,30>');
        Cell(O, true, 2, '<Number,30>');
        Cell(O, true, -5, '<Number,30>');
        Cell(O, true, 5, '<Filler Character,*><Number>');
        Cell(O, true, 2, '<Filler Character,*><Number>');
        Cell(O, true, -5, '<Filler Character,*><Number>');
        Cell(O, true, 5, '<Number><Filler Character,*>');
        GlobalLanguage(Saved);
        O.Expect('-5 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Expect('5 <Number> <Text>', 'ok:[1 Yes]');
        O.Expect('2 <Number> <Text>', 'ok:[1 ]');
        O.Expect('-5 <Number> <Text>', 'ok:[1 Yes]');
        O.Expect('5 <Number,5>', 'ok:[1    ]');
        O.Expect('2 <Number,5>', 'ok:[1 ]');
        O.Expect('-5 <Number,5>', 'ok:[1    ]');
        O.Expect('5 <Number,9>', 'ok:[1    ]');
        O.Expect('2 <Number,9>', 'ok:[1 ]');
        O.Expect('-5 <Number,9>', 'ok:[1    ]');
        O.Expect('5 <Number,10>', 'ok:[1    ]');
        O.Expect('2 <Number,10>', 'ok:[1 ]');
        O.Expect('-5 <Number,10>', 'ok:[1    ]');
        O.Expect('5 <Number,30>', 'ok:[1    ]');
        O.Expect('2 <Number,30>', 'ok:[1 ]');
        O.Expect('-5 <Number,30>', 'ok:[1    ]');
        O.Expect('5 <Filler Character,*><Number>', 'ok:[1    ]');
        O.Expect('2 <Filler Character,*><Number>', 'ok:[1 ]');
        O.Expect('-5 <Filler Character,*><Number>', 'ok:[1]');
        O.Expect('5 <Number><Filler Character,*>', 'ok:[1    ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1033_C()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, true, 2, '<Number><Filler Character,*>');
        Cell(O, true, -5, '<Number><Filler Character,*>');
        Cell(O, true, 5, '<Filler Character,*><Number,5>');
        Cell(O, true, 2, '<Filler Character,*><Number,5>');
        Cell(O, true, -5, '<Filler Character,*><Number,5>');
        Cell(O, true, 5, '<Number,5>x');
        Cell(O, true, 2, '<Number,5>x');
        Cell(O, true, -5, '<Number,5>x');
        Cell(O, true, 5, 'x<Number,5>');
        Cell(O, true, 2, 'x<Number,5>');
        Cell(O, true, -5, 'x<Number,5>');
        Cell(O, true, 5, 'Bool: <Number>');
        Cell(O, true, 2, 'Bool: <Number>');
        Cell(O, true, -5, 'Bool: <Number>');
        Cell(O, true, 8, '<Number,5>');
        Cell(O, true, -8, '<Number,5>');
        Cell(O, true, 2, '<Number,5>');
        Cell(O, true, 20, '<Number,10>');
        Cell(O, true, 5, '<Number,10>');
        Cell(O, true, 20, '<Number,9>');
        GlobalLanguage(Saved);
        O.Expect('2 <Number><Filler Character,*>', 'ok:[1 ]');
        O.Expect('-5 <Number><Filler Character,*>', 'ok:[1]');
        O.Expect('5 <Filler Character,*><Number,5>', 'ok:[1****]');
        O.Expect('2 <Filler Character,*><Number,5>', 'ok:[1*]');
        O.Expect('-5 <Filler Character,*><Number,5>', 'ok:[1****]');
        O.Expect('5 <Number,5>x', 'ok:[1    ]');
        O.Expect('2 <Number,5>x', 'ok:[1 ]');
        O.Expect('-5 <Number,5>x', 'ok:[1    ]');
        O.Expect('5 x<Number,5>', 'ok:[x1   ]');
        O.Expect('2 x<Number,5>', 'ok:[x1]');
        O.Expect('-5 x<Number,5>', 'ok:[x1   ]');
        O.Expect('5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('2 Bool: <Number>', 'ok:[Bo]');
        O.Expect('-5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('8 <Number,5>', 'ok:[1       ]');
        O.Expect('-8 <Number,5>', 'ok:[1    ]');
        O.Expect('2 <Number,5>', 'ok:[1 ]');
        O.Expect('20 <Number,10>', 'ok:[1                   ]');
        O.Expect('5 <Number,10>', 'ok:[1    ]');
        O.Expect('20 <Number,9>', 'ok:[1                   ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1033_D()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, true, 40, '<Number,30>');
        Cell(O, true, 20, '<Number,30>');
        Cell(O, true, 1, '<Number>');
        Cell(O, true, 0, '<Number>');
        Cell(O, true, 1, '<Text>');
        Cell(O, true, 3, 'x<Number>y');
        Cell(O, true, 0, '<Number,10>');
        GlobalLanguage(Saved);
        O.Expect('40 <Number,30>', 'ok:[1                                       ]');
        O.Expect('20 <Number,30>', 'ok:[1                   ]');
        O.Expect('1 <Number>', 'ok:[1]');
        O.Expect('0 <Number>', 'ok:[1]');
        O.Expect('1 <Text>', 'ok:[Y]');
        O.Expect('3 x<Number>y', 'ok:[x1y]');
        O.Expect('0 <Number,10>', 'ok:[1         ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCodes_False_1033_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, false, 0, '<Number>');
        Cell(O, false, 0, '<Text>');
        Cell(O, false, 0, '<Month>');
        Cell(O, false, 0, '<Comma,.>');
        Cell(O, false, 0, '<Filler Character,*>');
        Cell(O, false, 0, '<Number,0>');
        Cell(O, false, 0, '<Number,1>');
        Cell(O, false, 0, '<Number,2>');
        Cell(O, false, 0, '<Number,3>');
        Cell(O, false, 0, '<Number,4>');
        Cell(O, false, 0, '<Number,5>');
        Cell(O, false, 0, '<Number,6>');
        Cell(O, false, 0, '<Number,7>');
        Cell(O, false, 0, '<Number,8>');
        Cell(O, false, 0, '<Number,9>');
        Cell(O, false, 0, '<Number,10>');
        Cell(O, false, 0, '<Number,15>');
        Cell(O, false, 0, '<Number,30>');
        GlobalLanguage(Saved);
        O.Expect('0 <Number>', 'ok:[0]');
        O.Expect('0 <Text>', 'ok:[No]');
        O.Expect('0 <Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month>');
        O.Expect('0 <Comma,.>', 'ok:[]');
        O.Expect('0 <Filler Character,*>', 'ok:[]');
        O.Expect('0 <Number,0>', 'ok:[0]');
        O.Expect('0 <Number,1>', 'ok:[0]');
        O.Expect('0 <Number,2>', 'ok:[0 ]');
        O.Expect('0 <Number,3>', 'ok:[0  ]');
        O.Expect('0 <Number,4>', 'ok:[0   ]');
        O.Expect('0 <Number,5>', 'ok:[0    ]');
        O.Expect('0 <Number,6>', 'ok:[0     ]');
        O.Expect('0 <Number,7>', 'ok:[0      ]');
        O.Expect('0 <Number,8>', 'ok:[0       ]');
        O.Expect('0 <Number,9>', 'ok:[0        ]');
        O.Expect('0 <Number,10>', 'ok:[0         ]');
        O.Expect('0 <Number,15>', 'ok:[0              ]');
        O.Expect('0 <Number,30>', 'ok:[0                             ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_False_1033_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, false, 0, 'x<Month>');
        Cell(O, false, 0, '<Month>x');
        Cell(O, false, 0, '<Number><Month>');
        Cell(O, false, 0, '<Month><Number>');
        Cell(O, false, 0, 'Bool: <Number><Month>');
        Cell(O, false, 0, '<Number> <Month>');
        Cell(O, false, 0, '<Number><Comma,.>');
        Cell(O, false, 0, '<Comma,.><Number>');
        Cell(O, false, 0, 'x<Comma,.>y');
        Cell(O, false, 0, '<Precision,0:0><Number>');
        Cell(O, false, 0, '<Number><Precision,0:0>');
        Cell(O, false, 0, 'x <Standard Format,5>');
        Cell(O, false, 0, '<Number><Standard Format,5>');
        Cell(O, false, 0, '<Standard Format,5> x');
        Cell(O, false, 0, '<Standard Format,2> x');
        Cell(O, false, 0, 'x<Standard Format,2>y');
        Cell(O, false, 0, '<Number><Standard Format,2>');
        Cell(O, false, 0, '<Standard Format,2><Number>');
        Cell(O, false, 0, '<Standard Format,2><Standard Format,2>');
        Cell(O, false, 0, '<Number><Standard Format,10>');
        GlobalLanguage(Saved);
        O.Expect('0 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Expect('0 <Month>x', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month>x');
        O.Expect('0 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('0 <Month><Number>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Month><Number>');
        O.Expect('0 Bool: <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\Bool: <Number><Month>');
        O.Expect('0 <Number> <Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number> <Month>');
        O.Expect('0 <Number><Comma,.>', 'ok:[0]');
        O.Expect('0 <Comma,.><Number>', 'ok:[0]');
        O.Expect('0 x<Comma,.>y', 'ok:[xy]');
        O.Expect('0 <Precision,0:0><Number>', 'ok:[0]');
        O.Expect('0 <Number><Precision,0:0>', 'ok:[0]');
        O.Expect('0 x <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('0 <Number><Standard Format,5>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Expect('0 <Standard Format,5> x', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('0 <Standard Format,2> x', 'ok:[0 x]');
        O.Expect('0 x<Standard Format,2>y', 'ok:[x0y]');
        O.Expect('0 <Number><Standard Format,2>', 'ok:[0\u0002]');
        O.Expect('0 <Standard Format,2><Number>', 'ok:[00]');
        O.Expect('0 <Standard Format,2><Standard Format,2>', 'ok:[0\u0002]');
        O.Expect('0 <Number><Standard Format,10>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_False_1033_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, false, 0, '<Text><Number>');
        Cell(O, false, 0, '<Number><Number>');
        Cell(O, false, 0, '<Text><Text>');
        Cell(O, false, 0, '<Text> <Number>');
        Cell(O, false, 0, '<Number>,<Text>');
        Cell(O, false, 0, '<Text>x');
        Cell(O, false, 0, '<Filler Character,*><Number>');
        Cell(O, false, 0, '<Number><Filler Character,*>');
        Cell(O, false, 0, '<Filler Character,*><Number,5>');
        Cell(O, false, 0, '<Number,5><Filler Character,*>');
        Cell(O, false, 0, 'x<Filler Character,*>');
        Cell(O, false, 0, '<Filler Character,*><Text>');
        Cell(O, false, 0, '<Filler Character,*><Month>');
        Cell(O, false, 0, '<Number,5><Number,5>');
        Cell(O, false, 0, '<Number,3><Text>');
        Cell(O, false, 0, '<Text><Number,3>');
        Cell(O, false, 0, '<Number,0><Number>');
        Cell(O, false, 0, '<Text,5>');
        Cell(O, false, 0, '<Number,5,3>');
        Cell(O, false, 0, '<Number,x>');
        GlobalLanguage(Saved);
        O.Expect('0 <Text><Number>', 'ok:[No0]');
        O.Expect('0 <Number><Number>', 'ok:[00]');
        O.Expect('0 <Text><Text>', 'ok:[NoNo]');
        O.Expect('0 <Text> <Number>', 'ok:[No 0]');
        O.Expect('0 <Number>,<Text>', 'ok:[0,No]');
        O.Expect('0 <Text>x', 'ok:[Nox]');
        O.Expect('0 <Filler Character,*><Number>', 'ok:[0]');
        O.Expect('0 <Number><Filler Character,*>', 'ok:[0]');
        O.Expect('0 <Filler Character,*><Number,5>', 'ok:[0****]');
        O.Expect('0 <Number,5><Filler Character,*>', 'ok:[0****]');
        O.Expect('0 x<Filler Character,*>', 'ok:[x]');
        O.Expect('0 <Filler Character,*><Text>', 'ok:[No]');
        O.Expect('0 <Filler Character,*><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Filler Character,*><Month>');
        O.Expect('0 <Number,5><Number,5>', 'ok:[0    0    ]');
        O.Expect('0 <Number,3><Text>', 'ok:[0  No]');
        O.Expect('0 <Text><Number,3>', 'ok:[No0  ]');
        O.Expect('0 <Number,0><Number>', 'ok:[00]');
        O.Expect('0 <Text,5>', 'ok:[No   ]');
        O.Expect('0 <Number,5,3>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number,5,3>');
        O.Expect('0 <Number,x>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number,x>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1033_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, false, 5, '<Number>');
        Cell(O, false, 2, '<Number>');
        Cell(O, false, -5, '<Number>');
        Cell(O, false, 5, '<Text>');
        Cell(O, false, 2, '<Text>');
        Cell(O, false, -5, '<Text>');
        Cell(O, false, 5, '<Number><Month>');
        Cell(O, false, 2, '<Number><Month>');
        Cell(O, false, -5, '<Number><Month>');
        Cell(O, false, 5, '<Number><Comma,.>');
        Cell(O, false, 2, '<Number><Comma,.>');
        Cell(O, false, -5, '<Number><Comma,.>');
        Cell(O, false, 5, '<Comma,.>');
        Cell(O, false, 2, '<Comma,.>');
        Cell(O, false, -5, '<Comma,.>');
        Cell(O, false, 5, '<Standard Format,5>');
        Cell(O, false, 2, '<Standard Format,5>');
        Cell(O, false, -5, '<Standard Format,5>');
        Cell(O, false, 5, 'x<Month>');
        Cell(O, false, 2, 'x<Month>');
        GlobalLanguage(Saved);
        O.Expect('5 <Number>', 'ok:[0    ]');
        O.Expect('2 <Number>', 'ok:[0 ]');
        O.Expect('-5 <Number>', 'ok:[0]');
        O.Expect('5 <Text>', 'ok:[No   ]');
        O.Expect('2 <Text>', 'ok:[No]');
        O.Expect('-5 <Text>', 'ok:[No]');
        O.Expect('5 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('2 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('-5 <Number><Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\<Number><Month>');
        O.Expect('5 <Number><Comma,.>', 'ok:[0    ]');
        O.Expect('2 <Number><Comma,.>', 'ok:[0 ]');
        O.Expect('-5 <Number><Comma,.>', 'ok:[0]');
        O.Expect('5 <Comma,.>', 'ok:[     ]');
        O.Expect('2 <Comma,.>', 'ok:[  ]');
        O.Expect('-5 <Comma,.>', 'ok:[]');
        O.Expect('5 <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('2 <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('-5 <Standard Format,5>', 'err:InvalidStandardFormat:Standard format number 5 does not exist for the type ''Char''.');
        O.Expect('5 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Expect('2 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1033_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, false, -5, 'x<Month>');
        Cell(O, false, 5, '<Number> <Text>');
        Cell(O, false, 2, '<Number> <Text>');
        Cell(O, false, -5, '<Number> <Text>');
        Cell(O, false, 5, '<Number,5>');
        Cell(O, false, 2, '<Number,5>');
        Cell(O, false, -5, '<Number,5>');
        Cell(O, false, 5, '<Number,9>');
        Cell(O, false, 2, '<Number,9>');
        Cell(O, false, -5, '<Number,9>');
        Cell(O, false, 5, '<Number,10>');
        Cell(O, false, 2, '<Number,10>');
        Cell(O, false, -5, '<Number,10>');
        Cell(O, false, 5, '<Number,30>');
        Cell(O, false, 2, '<Number,30>');
        Cell(O, false, -5, '<Number,30>');
        Cell(O, false, 5, '<Filler Character,*><Number>');
        Cell(O, false, 2, '<Filler Character,*><Number>');
        Cell(O, false, -5, '<Filler Character,*><Number>');
        Cell(O, false, 5, '<Number><Filler Character,*>');
        GlobalLanguage(Saved);
        O.Expect('-5 x<Month>', 'err:InvalidFormatString:An invalid field or attribute has been specified for the ''Format'' property.\\x<Month>');
        O.Expect('5 <Number> <Text>', 'ok:[0 No ]');
        O.Expect('2 <Number> <Text>', 'ok:[0 ]');
        O.Expect('-5 <Number> <Text>', 'ok:[0 No]');
        O.Expect('5 <Number,5>', 'ok:[0    ]');
        O.Expect('2 <Number,5>', 'ok:[0 ]');
        O.Expect('-5 <Number,5>', 'ok:[0    ]');
        O.Expect('5 <Number,9>', 'ok:[0    ]');
        O.Expect('2 <Number,9>', 'ok:[0 ]');
        O.Expect('-5 <Number,9>', 'ok:[0    ]');
        O.Expect('5 <Number,10>', 'ok:[0    ]');
        O.Expect('2 <Number,10>', 'ok:[0 ]');
        O.Expect('-5 <Number,10>', 'ok:[0    ]');
        O.Expect('5 <Number,30>', 'ok:[0    ]');
        O.Expect('2 <Number,30>', 'ok:[0 ]');
        O.Expect('-5 <Number,30>', 'ok:[0    ]');
        O.Expect('5 <Filler Character,*><Number>', 'ok:[0    ]');
        O.Expect('2 <Filler Character,*><Number>', 'ok:[0 ]');
        O.Expect('-5 <Filler Character,*><Number>', 'ok:[0]');
        O.Expect('5 <Number><Filler Character,*>', 'ok:[0    ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1033_C()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, false, 2, '<Number><Filler Character,*>');
        Cell(O, false, -5, '<Number><Filler Character,*>');
        Cell(O, false, 5, '<Filler Character,*><Number,5>');
        Cell(O, false, 2, '<Filler Character,*><Number,5>');
        Cell(O, false, -5, '<Filler Character,*><Number,5>');
        Cell(O, false, 5, '<Number,5>x');
        Cell(O, false, 2, '<Number,5>x');
        Cell(O, false, -5, '<Number,5>x');
        Cell(O, false, 5, 'x<Number,5>');
        Cell(O, false, 2, 'x<Number,5>');
        Cell(O, false, -5, 'x<Number,5>');
        Cell(O, false, 5, 'Bool: <Number>');
        Cell(O, false, 2, 'Bool: <Number>');
        Cell(O, false, -5, 'Bool: <Number>');
        Cell(O, false, 8, '<Number,5>');
        Cell(O, false, -8, '<Number,5>');
        Cell(O, false, 2, '<Number,5>');
        Cell(O, false, 20, '<Number,10>');
        Cell(O, false, 5, '<Number,10>');
        Cell(O, false, 20, '<Number,9>');
        GlobalLanguage(Saved);
        O.Expect('2 <Number><Filler Character,*>', 'ok:[0 ]');
        O.Expect('-5 <Number><Filler Character,*>', 'ok:[0]');
        O.Expect('5 <Filler Character,*><Number,5>', 'ok:[0****]');
        O.Expect('2 <Filler Character,*><Number,5>', 'ok:[0*]');
        O.Expect('-5 <Filler Character,*><Number,5>', 'ok:[0****]');
        O.Expect('5 <Number,5>x', 'ok:[0    ]');
        O.Expect('2 <Number,5>x', 'ok:[0 ]');
        O.Expect('-5 <Number,5>x', 'ok:[0    ]');
        O.Expect('5 x<Number,5>', 'ok:[x0   ]');
        O.Expect('2 x<Number,5>', 'ok:[x0]');
        O.Expect('-5 x<Number,5>', 'ok:[x0   ]');
        O.Expect('5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('2 Bool: <Number>', 'ok:[Bo]');
        O.Expect('-5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('8 <Number,5>', 'ok:[0       ]');
        O.Expect('-8 <Number,5>', 'ok:[0    ]');
        O.Expect('2 <Number,5>', 'ok:[0 ]');
        O.Expect('20 <Number,10>', 'ok:[0                   ]');
        O.Expect('5 <Number,10>', 'ok:[0    ]');
        O.Expect('20 <Number,9>', 'ok:[0                   ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1033_D()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);

        Cell(O, false, 40, '<Number,30>');
        Cell(O, false, 20, '<Number,30>');
        Cell(O, false, 1, '<Number>');
        Cell(O, false, 0, '<Number>');
        Cell(O, false, 1, '<Text>');
        Cell(O, false, 3, 'x<Number>y');
        Cell(O, false, 0, '<Number,10>');
        GlobalLanguage(Saved);
        O.Expect('40 <Number,30>', 'ok:[0                                       ]');
        O.Expect('20 <Number,30>', 'ok:[0                   ]');
        O.Expect('1 <Number>', 'ok:[0]');
        O.Expect('0 <Number>', 'ok:[0]');
        O.Expect('1 <Text>', 'ok:[N]');
        O.Expect('3 x<Number>y', 'ok:[x0y]');
        O.Expect('0 <Number,10>', 'ok:[0         ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCodes_True_1031_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, true, 0, '<Number>');
        Cell(O, true, 0, '<Text>');
        Cell(O, true, 0, '<Month>');
        Cell(O, true, 0, '<Comma,.>');
        Cell(O, true, 0, '<Filler Character,*>');
        Cell(O, true, 0, '<Number,0>');
        Cell(O, true, 0, '<Number,1>');
        Cell(O, true, 0, '<Number,2>');
        Cell(O, true, 0, '<Number,3>');
        Cell(O, true, 0, '<Number,4>');
        Cell(O, true, 0, '<Number,5>');
        Cell(O, true, 0, '<Number,6>');
        Cell(O, true, 0, '<Number,7>');
        Cell(O, true, 0, '<Number,8>');
        Cell(O, true, 0, '<Number,9>');
        Cell(O, true, 0, '<Number,10>');
        Cell(O, true, 0, '<Number,15>');
        Cell(O, true, 0, '<Number,30>');
        GlobalLanguage(Saved);
        O.Expect('0 <Number>', 'ok:[1]');
        O.Expect('0 <Text>', 'ok:[Ja]');
        O.Expect('0 <Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Month>');
        O.Expect('0 <Comma,.>', 'ok:[]');
        O.Expect('0 <Filler Character,*>', 'ok:[]');
        O.Expect('0 <Number,0>', 'ok:[1]');
        O.Expect('0 <Number,1>', 'ok:[1]');
        O.Expect('0 <Number,2>', 'ok:[1 ]');
        O.Expect('0 <Number,3>', 'ok:[1  ]');
        O.Expect('0 <Number,4>', 'ok:[1   ]');
        O.Expect('0 <Number,5>', 'ok:[1    ]');
        O.Expect('0 <Number,6>', 'ok:[1     ]');
        O.Expect('0 <Number,7>', 'ok:[1      ]');
        O.Expect('0 <Number,8>', 'ok:[1       ]');
        O.Expect('0 <Number,9>', 'ok:[1        ]');
        O.Expect('0 <Number,10>', 'ok:[1         ]');
        O.Expect('0 <Number,15>', 'ok:[1              ]');
        O.Expect('0 <Number,30>', 'ok:[1                             ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_True_1031_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, true, 0, 'x<Month>');
        Cell(O, true, 0, '<Month>x');
        Cell(O, true, 0, '<Number><Month>');
        Cell(O, true, 0, '<Month><Number>');
        Cell(O, true, 0, 'Bool: <Number><Month>');
        Cell(O, true, 0, '<Number> <Month>');
        Cell(O, true, 0, '<Number><Comma,.>');
        Cell(O, true, 0, '<Comma,.><Number>');
        Cell(O, true, 0, 'x<Comma,.>y');
        Cell(O, true, 0, '<Precision,0:0><Number>');
        Cell(O, true, 0, '<Number><Precision,0:0>');
        Cell(O, true, 0, 'x <Standard Format,5>');
        Cell(O, true, 0, '<Number><Standard Format,5>');
        Cell(O, true, 0, '<Standard Format,5> x');
        Cell(O, true, 0, '<Standard Format,2> x');
        Cell(O, true, 0, 'x<Standard Format,2>y');
        Cell(O, true, 0, '<Number><Standard Format,2>');
        Cell(O, true, 0, '<Standard Format,2><Number>');
        Cell(O, true, 0, '<Standard Format,2><Standard Format,2>');
        Cell(O, true, 0, '<Number><Standard Format,10>');
        GlobalLanguage(Saved);
        O.Expect('0 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Expect('0 <Month>x', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Month>x');
        O.Expect('0 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('0 <Month><Number>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Month><Number>');
        O.Expect('0 Bool: <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\Bool: <Number><Month>');
        O.Expect('0 <Number> <Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number> <Month>');
        O.Expect('0 <Number><Comma,.>', 'ok:[1]');
        O.Expect('0 <Comma,.><Number>', 'ok:[1]');
        O.Expect('0 x<Comma,.>y', 'ok:[xy]');
        O.Expect('0 <Precision,0:0><Number>', 'ok:[1]');
        O.Expect('0 <Number><Precision,0:0>', 'ok:[1]');
        O.Expect('0 x <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('0 <Number><Standard Format,5>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Expect('0 <Standard Format,5> x', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('0 <Standard Format,2> x', 'ok:[1 x]');
        O.Expect('0 x<Standard Format,2>y', 'ok:[x1y]');
        O.Expect('0 <Number><Standard Format,2>', 'ok:[1\u0002]');
        O.Expect('0 <Standard Format,2><Number>', 'ok:[11]');
        O.Expect('0 <Standard Format,2><Standard Format,2>', 'ok:[1\u0002]');
        O.Expect('0 <Number><Standard Format,10>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_True_1031_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, true, 0, '<Text><Number>');
        Cell(O, true, 0, '<Number><Number>');
        Cell(O, true, 0, '<Text><Text>');
        Cell(O, true, 0, '<Text> <Number>');
        Cell(O, true, 0, '<Number>,<Text>');
        Cell(O, true, 0, '<Text>x');
        Cell(O, true, 0, '<Filler Character,*><Number>');
        Cell(O, true, 0, '<Number><Filler Character,*>');
        Cell(O, true, 0, '<Filler Character,*><Number,5>');
        Cell(O, true, 0, '<Number,5><Filler Character,*>');
        Cell(O, true, 0, 'x<Filler Character,*>');
        Cell(O, true, 0, '<Filler Character,*><Text>');
        Cell(O, true, 0, '<Filler Character,*><Month>');
        Cell(O, true, 0, '<Number,5><Number,5>');
        Cell(O, true, 0, '<Number,3><Text>');
        Cell(O, true, 0, '<Text><Number,3>');
        Cell(O, true, 0, '<Number,0><Number>');
        Cell(O, true, 0, '<Text,5>');
        Cell(O, true, 0, '<Number,5,3>');
        Cell(O, true, 0, '<Number,x>');
        GlobalLanguage(Saved);
        O.Expect('0 <Text><Number>', 'ok:[Ja1]');
        O.Expect('0 <Number><Number>', 'ok:[11]');
        O.Expect('0 <Text><Text>', 'ok:[JaJa]');
        O.Expect('0 <Text> <Number>', 'ok:[Ja 1]');
        O.Expect('0 <Number>,<Text>', 'ok:[1,Ja]');
        O.Expect('0 <Text>x', 'ok:[Jax]');
        O.Expect('0 <Filler Character,*><Number>', 'ok:[1]');
        O.Expect('0 <Number><Filler Character,*>', 'ok:[1]');
        O.Expect('0 <Filler Character,*><Number,5>', 'ok:[1****]');
        O.Expect('0 <Number,5><Filler Character,*>', 'ok:[1****]');
        O.Expect('0 x<Filler Character,*>', 'ok:[x]');
        O.Expect('0 <Filler Character,*><Text>', 'ok:[Ja]');
        O.Expect('0 <Filler Character,*><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Filler Character,*><Month>');
        O.Expect('0 <Number,5><Number,5>', 'ok:[1    1    ]');
        O.Expect('0 <Number,3><Text>', 'ok:[1  Ja]');
        O.Expect('0 <Text><Number,3>', 'ok:[Ja1  ]');
        O.Expect('0 <Number,0><Number>', 'ok:[11]');
        O.Expect('0 <Text,5>', 'ok:[Ja   ]');
        O.Expect('0 <Number,5,3>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number,5,3>');
        O.Expect('0 <Number,x>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number,x>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1031_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, true, 5, '<Number>');
        Cell(O, true, 2, '<Number>');
        Cell(O, true, -5, '<Number>');
        Cell(O, true, 5, '<Text>');
        Cell(O, true, 2, '<Text>');
        Cell(O, true, -5, '<Text>');
        Cell(O, true, 5, '<Number><Month>');
        Cell(O, true, 2, '<Number><Month>');
        Cell(O, true, -5, '<Number><Month>');
        Cell(O, true, 5, '<Number><Comma,.>');
        Cell(O, true, 2, '<Number><Comma,.>');
        Cell(O, true, -5, '<Number><Comma,.>');
        Cell(O, true, 5, '<Comma,.>');
        Cell(O, true, 2, '<Comma,.>');
        Cell(O, true, -5, '<Comma,.>');
        Cell(O, true, 5, '<Standard Format,5>');
        Cell(O, true, 2, '<Standard Format,5>');
        Cell(O, true, -5, '<Standard Format,5>');
        Cell(O, true, 5, 'x<Month>');
        Cell(O, true, 2, 'x<Month>');
        GlobalLanguage(Saved);
        O.Expect('5 <Number>', 'ok:[1    ]');
        O.Expect('2 <Number>', 'ok:[1 ]');
        O.Expect('-5 <Number>', 'ok:[1]');
        O.Expect('5 <Text>', 'ok:[Ja   ]');
        O.Expect('2 <Text>', 'ok:[Ja]');
        O.Expect('-5 <Text>', 'ok:[Ja]');
        O.Expect('5 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('2 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('-5 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('5 <Number><Comma,.>', 'ok:[1    ]');
        O.Expect('2 <Number><Comma,.>', 'ok:[1 ]');
        O.Expect('-5 <Number><Comma,.>', 'ok:[1]');
        O.Expect('5 <Comma,.>', 'ok:[     ]');
        O.Expect('2 <Comma,.>', 'ok:[  ]');
        O.Expect('-5 <Comma,.>', 'ok:[]');
        O.Expect('5 <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('2 <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('-5 <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('5 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Expect('2 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1031_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, true, -5, 'x<Month>');
        Cell(O, true, 5, '<Number> <Text>');
        Cell(O, true, 2, '<Number> <Text>');
        Cell(O, true, -5, '<Number> <Text>');
        Cell(O, true, 5, '<Number,5>');
        Cell(O, true, 2, '<Number,5>');
        Cell(O, true, -5, '<Number,5>');
        Cell(O, true, 5, '<Number,9>');
        Cell(O, true, 2, '<Number,9>');
        Cell(O, true, -5, '<Number,9>');
        Cell(O, true, 5, '<Number,10>');
        Cell(O, true, 2, '<Number,10>');
        Cell(O, true, -5, '<Number,10>');
        Cell(O, true, 5, '<Number,30>');
        Cell(O, true, 2, '<Number,30>');
        Cell(O, true, -5, '<Number,30>');
        Cell(O, true, 5, '<Filler Character,*><Number>');
        Cell(O, true, 2, '<Filler Character,*><Number>');
        Cell(O, true, -5, '<Filler Character,*><Number>');
        Cell(O, true, 5, '<Number><Filler Character,*>');
        GlobalLanguage(Saved);
        O.Expect('-5 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Expect('5 <Number> <Text>', 'ok:[1 Ja ]');
        O.Expect('2 <Number> <Text>', 'ok:[1 ]');
        O.Expect('-5 <Number> <Text>', 'ok:[1 Ja]');
        O.Expect('5 <Number,5>', 'ok:[1    ]');
        O.Expect('2 <Number,5>', 'ok:[1 ]');
        O.Expect('-5 <Number,5>', 'ok:[1    ]');
        O.Expect('5 <Number,9>', 'ok:[1    ]');
        O.Expect('2 <Number,9>', 'ok:[1 ]');
        O.Expect('-5 <Number,9>', 'ok:[1    ]');
        O.Expect('5 <Number,10>', 'ok:[1    ]');
        O.Expect('2 <Number,10>', 'ok:[1 ]');
        O.Expect('-5 <Number,10>', 'ok:[1    ]');
        O.Expect('5 <Number,30>', 'ok:[1    ]');
        O.Expect('2 <Number,30>', 'ok:[1 ]');
        O.Expect('-5 <Number,30>', 'ok:[1    ]');
        O.Expect('5 <Filler Character,*><Number>', 'ok:[1    ]');
        O.Expect('2 <Filler Character,*><Number>', 'ok:[1 ]');
        O.Expect('-5 <Filler Character,*><Number>', 'ok:[1]');
        O.Expect('5 <Number><Filler Character,*>', 'ok:[1    ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1031_C()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, true, 2, '<Number><Filler Character,*>');
        Cell(O, true, -5, '<Number><Filler Character,*>');
        Cell(O, true, 5, '<Filler Character,*><Number,5>');
        Cell(O, true, 2, '<Filler Character,*><Number,5>');
        Cell(O, true, -5, '<Filler Character,*><Number,5>');
        Cell(O, true, 5, '<Number,5>x');
        Cell(O, true, 2, '<Number,5>x');
        Cell(O, true, -5, '<Number,5>x');
        Cell(O, true, 5, 'x<Number,5>');
        Cell(O, true, 2, 'x<Number,5>');
        Cell(O, true, -5, 'x<Number,5>');
        Cell(O, true, 5, 'Bool: <Number>');
        Cell(O, true, 2, 'Bool: <Number>');
        Cell(O, true, -5, 'Bool: <Number>');
        Cell(O, true, 8, '<Number,5>');
        Cell(O, true, -8, '<Number,5>');
        Cell(O, true, 2, '<Number,5>');
        Cell(O, true, 20, '<Number,10>');
        Cell(O, true, 5, '<Number,10>');
        Cell(O, true, 20, '<Number,9>');
        GlobalLanguage(Saved);
        O.Expect('2 <Number><Filler Character,*>', 'ok:[1 ]');
        O.Expect('-5 <Number><Filler Character,*>', 'ok:[1]');
        O.Expect('5 <Filler Character,*><Number,5>', 'ok:[1****]');
        O.Expect('2 <Filler Character,*><Number,5>', 'ok:[1*]');
        O.Expect('-5 <Filler Character,*><Number,5>', 'ok:[1****]');
        O.Expect('5 <Number,5>x', 'ok:[1    ]');
        O.Expect('2 <Number,5>x', 'ok:[1 ]');
        O.Expect('-5 <Number,5>x', 'ok:[1    ]');
        O.Expect('5 x<Number,5>', 'ok:[x1   ]');
        O.Expect('2 x<Number,5>', 'ok:[x1]');
        O.Expect('-5 x<Number,5>', 'ok:[x1   ]');
        O.Expect('5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('2 Bool: <Number>', 'ok:[Bo]');
        O.Expect('-5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('8 <Number,5>', 'ok:[1       ]');
        O.Expect('-8 <Number,5>', 'ok:[1    ]');
        O.Expect('2 <Number,5>', 'ok:[1 ]');
        O.Expect('20 <Number,10>', 'ok:[1                   ]');
        O.Expect('5 <Number,10>', 'ok:[1    ]');
        O.Expect('20 <Number,9>', 'ok:[1                   ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_True_1031_D()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, true, 40, '<Number,30>');
        Cell(O, true, 20, '<Number,30>');
        Cell(O, true, 1, '<Number>');
        Cell(O, true, 0, '<Number>');
        Cell(O, true, 1, '<Text>');
        Cell(O, true, 3, 'x<Number>y');
        Cell(O, true, 0, '<Number,10>');
        GlobalLanguage(Saved);
        O.Expect('40 <Number,30>', 'ok:[1                                       ]');
        O.Expect('20 <Number,30>', 'ok:[1                   ]');
        O.Expect('1 <Number>', 'ok:[1]');
        O.Expect('0 <Number>', 'ok:[1]');
        O.Expect('1 <Text>', 'ok:[J]');
        O.Expect('3 x<Number>y', 'ok:[x1y]');
        O.Expect('0 <Number,10>', 'ok:[1         ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCodes_False_1031_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, false, 0, '<Number>');
        Cell(O, false, 0, '<Text>');
        Cell(O, false, 0, '<Month>');
        Cell(O, false, 0, '<Comma,.>');
        Cell(O, false, 0, '<Filler Character,*>');
        Cell(O, false, 0, '<Number,0>');
        Cell(O, false, 0, '<Number,1>');
        Cell(O, false, 0, '<Number,2>');
        Cell(O, false, 0, '<Number,3>');
        Cell(O, false, 0, '<Number,4>');
        Cell(O, false, 0, '<Number,5>');
        Cell(O, false, 0, '<Number,6>');
        Cell(O, false, 0, '<Number,7>');
        Cell(O, false, 0, '<Number,8>');
        Cell(O, false, 0, '<Number,9>');
        Cell(O, false, 0, '<Number,10>');
        Cell(O, false, 0, '<Number,15>');
        Cell(O, false, 0, '<Number,30>');
        GlobalLanguage(Saved);
        O.Expect('0 <Number>', 'ok:[0]');
        O.Expect('0 <Text>', 'ok:[Nein]');
        O.Expect('0 <Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Month>');
        O.Expect('0 <Comma,.>', 'ok:[]');
        O.Expect('0 <Filler Character,*>', 'ok:[]');
        O.Expect('0 <Number,0>', 'ok:[0]');
        O.Expect('0 <Number,1>', 'ok:[0]');
        O.Expect('0 <Number,2>', 'ok:[0 ]');
        O.Expect('0 <Number,3>', 'ok:[0  ]');
        O.Expect('0 <Number,4>', 'ok:[0   ]');
        O.Expect('0 <Number,5>', 'ok:[0    ]');
        O.Expect('0 <Number,6>', 'ok:[0     ]');
        O.Expect('0 <Number,7>', 'ok:[0      ]');
        O.Expect('0 <Number,8>', 'ok:[0       ]');
        O.Expect('0 <Number,9>', 'ok:[0        ]');
        O.Expect('0 <Number,10>', 'ok:[0         ]');
        O.Expect('0 <Number,15>', 'ok:[0              ]');
        O.Expect('0 <Number,30>', 'ok:[0                             ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_False_1031_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, false, 0, 'x<Month>');
        Cell(O, false, 0, '<Month>x');
        Cell(O, false, 0, '<Number><Month>');
        Cell(O, false, 0, '<Month><Number>');
        Cell(O, false, 0, 'Bool: <Number><Month>');
        Cell(O, false, 0, '<Number> <Month>');
        Cell(O, false, 0, '<Number><Comma,.>');
        Cell(O, false, 0, '<Comma,.><Number>');
        Cell(O, false, 0, 'x<Comma,.>y');
        Cell(O, false, 0, '<Precision,0:0><Number>');
        Cell(O, false, 0, '<Number><Precision,0:0>');
        Cell(O, false, 0, 'x <Standard Format,5>');
        Cell(O, false, 0, '<Number><Standard Format,5>');
        Cell(O, false, 0, '<Standard Format,5> x');
        Cell(O, false, 0, '<Standard Format,2> x');
        Cell(O, false, 0, 'x<Standard Format,2>y');
        Cell(O, false, 0, '<Number><Standard Format,2>');
        Cell(O, false, 0, '<Standard Format,2><Number>');
        Cell(O, false, 0, '<Standard Format,2><Standard Format,2>');
        Cell(O, false, 0, '<Number><Standard Format,10>');
        GlobalLanguage(Saved);
        O.Expect('0 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Expect('0 <Month>x', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Month>x');
        O.Expect('0 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('0 <Month><Number>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Month><Number>');
        O.Expect('0 Bool: <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\Bool: <Number><Month>');
        O.Expect('0 <Number> <Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number> <Month>');
        O.Expect('0 <Number><Comma,.>', 'ok:[0]');
        O.Expect('0 <Comma,.><Number>', 'ok:[0]');
        O.Expect('0 x<Comma,.>y', 'ok:[xy]');
        O.Expect('0 <Precision,0:0><Number>', 'ok:[0]');
        O.Expect('0 <Number><Precision,0:0>', 'ok:[0]');
        O.Expect('0 x <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('0 <Number><Standard Format,5>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Expect('0 <Standard Format,5> x', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('0 <Standard Format,2> x', 'ok:[0 x]');
        O.Expect('0 x<Standard Format,2>y', 'ok:[x0y]');
        O.Expect('0 <Number><Standard Format,2>', 'ok:[0\u0002]');
        O.Expect('0 <Standard Format,2><Number>', 'ok:[00]');
        O.Expect('0 <Standard Format,2><Standard Format,2>', 'ok:[0\u0002]');
        O.Expect('0 <Number><Standard Format,10>', 'err:AL:IndexOutOfRange:Index was outside the bounds of the array.');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanCompose_False_1031_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, false, 0, '<Text><Number>');
        Cell(O, false, 0, '<Number><Number>');
        Cell(O, false, 0, '<Text><Text>');
        Cell(O, false, 0, '<Text> <Number>');
        Cell(O, false, 0, '<Number>,<Text>');
        Cell(O, false, 0, '<Text>x');
        Cell(O, false, 0, '<Filler Character,*><Number>');
        Cell(O, false, 0, '<Number><Filler Character,*>');
        Cell(O, false, 0, '<Filler Character,*><Number,5>');
        Cell(O, false, 0, '<Number,5><Filler Character,*>');
        Cell(O, false, 0, 'x<Filler Character,*>');
        Cell(O, false, 0, '<Filler Character,*><Text>');
        Cell(O, false, 0, '<Filler Character,*><Month>');
        Cell(O, false, 0, '<Number,5><Number,5>');
        Cell(O, false, 0, '<Number,3><Text>');
        Cell(O, false, 0, '<Text><Number,3>');
        Cell(O, false, 0, '<Number,0><Number>');
        Cell(O, false, 0, '<Text,5>');
        Cell(O, false, 0, '<Number,5,3>');
        Cell(O, false, 0, '<Number,x>');
        GlobalLanguage(Saved);
        O.Expect('0 <Text><Number>', 'ok:[Nein0]');
        O.Expect('0 <Number><Number>', 'ok:[00]');
        O.Expect('0 <Text><Text>', 'ok:[NeinNein]');
        O.Expect('0 <Text> <Number>', 'ok:[Nein 0]');
        O.Expect('0 <Number>,<Text>', 'ok:[0,Nein]');
        O.Expect('0 <Text>x', 'ok:[Neinx]');
        O.Expect('0 <Filler Character,*><Number>', 'ok:[0]');
        O.Expect('0 <Number><Filler Character,*>', 'ok:[0]');
        O.Expect('0 <Filler Character,*><Number,5>', 'ok:[0****]');
        O.Expect('0 <Number,5><Filler Character,*>', 'ok:[0****]');
        O.Expect('0 x<Filler Character,*>', 'ok:[x]');
        O.Expect('0 <Filler Character,*><Text>', 'ok:[Nein]');
        O.Expect('0 <Filler Character,*><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Filler Character,*><Month>');
        O.Expect('0 <Number,5><Number,5>', 'ok:[0    0    ]');
        O.Expect('0 <Number,3><Text>', 'ok:[0  Nein]');
        O.Expect('0 <Text><Number,3>', 'ok:[Nein0  ]');
        O.Expect('0 <Number,0><Number>', 'ok:[00]');
        O.Expect('0 <Text,5>', 'ok:[Nein ]');
        O.Expect('0 <Number,5,3>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number,5,3>');
        O.Expect('0 <Number,x>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number,x>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1031_A()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, false, 5, '<Number>');
        Cell(O, false, 2, '<Number>');
        Cell(O, false, -5, '<Number>');
        Cell(O, false, 5, '<Text>');
        Cell(O, false, 2, '<Text>');
        Cell(O, false, -5, '<Text>');
        Cell(O, false, 5, '<Number><Month>');
        Cell(O, false, 2, '<Number><Month>');
        Cell(O, false, -5, '<Number><Month>');
        Cell(O, false, 5, '<Number><Comma,.>');
        Cell(O, false, 2, '<Number><Comma,.>');
        Cell(O, false, -5, '<Number><Comma,.>');
        Cell(O, false, 5, '<Comma,.>');
        Cell(O, false, 2, '<Comma,.>');
        Cell(O, false, -5, '<Comma,.>');
        Cell(O, false, 5, '<Standard Format,5>');
        Cell(O, false, 2, '<Standard Format,5>');
        Cell(O, false, -5, '<Standard Format,5>');
        Cell(O, false, 5, 'x<Month>');
        Cell(O, false, 2, 'x<Month>');
        GlobalLanguage(Saved);
        O.Expect('5 <Number>', 'ok:[0    ]');
        O.Expect('2 <Number>', 'ok:[0 ]');
        O.Expect('-5 <Number>', 'ok:[0]');
        O.Expect('5 <Text>', 'ok:[Nein ]');
        O.Expect('2 <Text>', 'ok:[Ne]');
        O.Expect('-5 <Text>', 'ok:[Nein]');
        O.Expect('5 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('2 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('-5 <Number><Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Number><Month>');
        O.Expect('5 <Number><Comma,.>', 'ok:[0    ]');
        O.Expect('2 <Number><Comma,.>', 'ok:[0 ]');
        O.Expect('-5 <Number><Comma,.>', 'ok:[0]');
        O.Expect('5 <Comma,.>', 'ok:[     ]');
        O.Expect('2 <Comma,.>', 'ok:[  ]');
        O.Expect('-5 <Comma,.>', 'ok:[]');
        O.Expect('5 <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('2 <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('-5 <Standard Format,5>', 'err:InvalidStandardFormat:Die Standardformatnummer 5 ist für den Typ ''Char'' nicht vorhanden.');
        O.Expect('5 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Expect('2 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1031_B()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, false, -5, 'x<Month>');
        Cell(O, false, 5, '<Number> <Text>');
        Cell(O, false, 2, '<Number> <Text>');
        Cell(O, false, -5, '<Number> <Text>');
        Cell(O, false, 5, '<Number,5>');
        Cell(O, false, 2, '<Number,5>');
        Cell(O, false, -5, '<Number,5>');
        Cell(O, false, 5, '<Number,9>');
        Cell(O, false, 2, '<Number,9>');
        Cell(O, false, -5, '<Number,9>');
        Cell(O, false, 5, '<Number,10>');
        Cell(O, false, 2, '<Number,10>');
        Cell(O, false, -5, '<Number,10>');
        Cell(O, false, 5, '<Number,30>');
        Cell(O, false, 2, '<Number,30>');
        Cell(O, false, -5, '<Number,30>');
        Cell(O, false, 5, '<Filler Character,*><Number>');
        Cell(O, false, 2, '<Filler Character,*><Number>');
        Cell(O, false, -5, '<Filler Character,*><Number>');
        Cell(O, false, 5, '<Number><Filler Character,*>');
        GlobalLanguage(Saved);
        O.Expect('-5 x<Month>', 'err:InvalidFormatString:Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\x<Month>');
        O.Expect('5 <Number> <Text>', 'ok:[0 Nei]');
        O.Expect('2 <Number> <Text>', 'ok:[0 ]');
        O.Expect('-5 <Number> <Text>', 'ok:[0 Nei]');
        O.Expect('5 <Number,5>', 'ok:[0    ]');
        O.Expect('2 <Number,5>', 'ok:[0 ]');
        O.Expect('-5 <Number,5>', 'ok:[0    ]');
        O.Expect('5 <Number,9>', 'ok:[0    ]');
        O.Expect('2 <Number,9>', 'ok:[0 ]');
        O.Expect('-5 <Number,9>', 'ok:[0    ]');
        O.Expect('5 <Number,10>', 'ok:[0    ]');
        O.Expect('2 <Number,10>', 'ok:[0 ]');
        O.Expect('-5 <Number,10>', 'ok:[0    ]');
        O.Expect('5 <Number,30>', 'ok:[0    ]');
        O.Expect('2 <Number,30>', 'ok:[0 ]');
        O.Expect('-5 <Number,30>', 'ok:[0    ]');
        O.Expect('5 <Filler Character,*><Number>', 'ok:[0    ]');
        O.Expect('2 <Filler Character,*><Number>', 'ok:[0 ]');
        O.Expect('-5 <Filler Character,*><Number>', 'ok:[0]');
        O.Expect('5 <Number><Filler Character,*>', 'ok:[0    ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1031_C()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, false, 2, '<Number><Filler Character,*>');
        Cell(O, false, -5, '<Number><Filler Character,*>');
        Cell(O, false, 5, '<Filler Character,*><Number,5>');
        Cell(O, false, 2, '<Filler Character,*><Number,5>');
        Cell(O, false, -5, '<Filler Character,*><Number,5>');
        Cell(O, false, 5, '<Number,5>x');
        Cell(O, false, 2, '<Number,5>x');
        Cell(O, false, -5, '<Number,5>x');
        Cell(O, false, 5, 'x<Number,5>');
        Cell(O, false, 2, 'x<Number,5>');
        Cell(O, false, -5, 'x<Number,5>');
        Cell(O, false, 5, 'Bool: <Number>');
        Cell(O, false, 2, 'Bool: <Number>');
        Cell(O, false, -5, 'Bool: <Number>');
        Cell(O, false, 8, '<Number,5>');
        Cell(O, false, -8, '<Number,5>');
        Cell(O, false, 2, '<Number,5>');
        Cell(O, false, 20, '<Number,10>');
        Cell(O, false, 5, '<Number,10>');
        Cell(O, false, 20, '<Number,9>');
        GlobalLanguage(Saved);
        O.Expect('2 <Number><Filler Character,*>', 'ok:[0 ]');
        O.Expect('-5 <Number><Filler Character,*>', 'ok:[0]');
        O.Expect('5 <Filler Character,*><Number,5>', 'ok:[0****]');
        O.Expect('2 <Filler Character,*><Number,5>', 'ok:[0*]');
        O.Expect('-5 <Filler Character,*><Number,5>', 'ok:[0****]');
        O.Expect('5 <Number,5>x', 'ok:[0    ]');
        O.Expect('2 <Number,5>x', 'ok:[0 ]');
        O.Expect('-5 <Number,5>x', 'ok:[0    ]');
        O.Expect('5 x<Number,5>', 'ok:[x0   ]');
        O.Expect('2 x<Number,5>', 'ok:[x0]');
        O.Expect('-5 x<Number,5>', 'ok:[x0   ]');
        O.Expect('5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('2 Bool: <Number>', 'ok:[Bo]');
        O.Expect('-5 Bool: <Number>', 'ok:[Bool:]');
        O.Expect('8 <Number,5>', 'ok:[0       ]');
        O.Expect('-8 <Number,5>', 'ok:[0    ]');
        O.Expect('2 <Number,5>', 'ok:[0 ]');
        O.Expect('20 <Number,10>', 'ok:[0                   ]');
        O.Expect('5 <Number,10>', 'ok:[0    ]');
        O.Expect('20 <Number,9>', 'ok:[0                   ]');
        O.Verify();
    end;


    [Test]
    procedure Format_BooleanComposeLength_False_1031_D()
    var
        O: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);

        Cell(O, false, 40, '<Number,30>');
        Cell(O, false, 20, '<Number,30>');
        Cell(O, false, 1, '<Number>');
        Cell(O, false, 0, '<Number>');
        Cell(O, false, 1, '<Text>');
        Cell(O, false, 3, 'x<Number>y');
        Cell(O, false, 0, '<Number,10>');
        GlobalLanguage(Saved);
        O.Expect('40 <Number,30>', 'ok:[0                                       ]');
        O.Expect('20 <Number,30>', 'ok:[0                   ]');
        O.Expect('1 <Number>', 'ok:[0]');
        O.Expect('0 <Number>', 'ok:[0]');
        O.Expect('1 <Text>', 'ok:[N]');
        O.Expect('3 x<Number>y', 'ok:[x0y]');
        O.Expect('0 <Number,10>', 'ok:[0         ]');
        O.Verify();
    end;

}
