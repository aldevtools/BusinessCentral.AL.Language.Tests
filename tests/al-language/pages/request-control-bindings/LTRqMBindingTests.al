// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert, ALTFixtureCleanup
// BC versions: 27.5+
// Area: request page controls, binding (report variable, record field, array element, requestpage variable,
// reportextension control) by value type (14 types): SetValue, Value(), AssertEquals, OnValidate, value after OK.
// Then, not on every binding: Enum entry forms, no group, no OnValidate, temporary record, table field OnValidate,
// SaveValues, RunRequestPage parameters. Not measured: XmlPort request page, pages.
// local object: every object here is the request page under test or its own log (the reports assert control names)
codeunit 62266 "LT RqM Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT RqM Log";
        Exp: Text;
        Dt: DateTime;
        Du: Duration;
        Gu: Guid;
        Df: DateFormula;

    local procedure Start(Which: Integer)
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        L.Reset(Which);
        Dt := CreateDateTime(20260315D, 101500T);
        Du := 90000;
        Gu := '{aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee}';
        Evaluate(Df, '<1M+2D>');
    end;

    local procedure Done()
    var
        Assert: Codeunit Assert;
    begin
        Assert.AreEqual(Exp, L.Get(), 'request page control log');
    end;

    [TryFunction]
    local procedure Run(Id: Integer)
    begin
        Report.RunModal(Id);
    end;

    local procedure Go(Id: Integer; Which: Integer)
    begin
        Exp := Expected(Which);
        // a variable of the requestpage section is read in OnQueryClosePage, not in a report trigger
        if Id = 62268 then
            Exp := Exp.Replace('|report ', '|close ');
        GoWith(Id, Which, Exp);
    end;

    local procedure GoWith(Id: Integer; Which: Integer; NewExp: Text)
    begin
        Exp := NewExp;
        Start(Which);
        if not Run(Id) then
            L.Add('run [' + GetLastErrorCode() + '] ' + GetLastErrorText());
        Done();
    end;

    // one expected log per value type: the same for all five bindings
    local procedure Expected(Which: Integer): Text
    begin
        case Which of
            1: exit('pre Pre|val Abc|set ok|value Abc|assert ok|report Abc|');
            2: exit('pre PRE|val ABC|set ok|value ABC|assert [TestAssertEquals] AssertEquals for Field: c02 Expected = ''abc'', Actual = ''ABC''|report ABC|');
            3: exit('pre 7|val 5|set ok|value 5|assert ok|report 5|');
            4: exit('pre 7|val 5000000000|set ok|value 5000000000|assert ok|report 5000000000|');
            5: exit('pre 7.50|val 1234.5|set ok|value 1,234.50|assert ok|report 1234.5|');
            6: exit('pre Yes|val false|set ok|value No|assert ok|report false|');
            7: exit('pre 1/2/2026|val 2026-03-15|set ok|value 3/15/2026|assert ok|report 2026-03-15|');
            8: exit('pre 2:00:00 AM|val 10:15:00|set ok|value 10:15:00 AM|assert ok|report 10:15:00|');
            9: exit('pre 1/2/2026 2:00 AM|val 2026-03-15T10:15:00Z|set ok|value 3/15/2026 10:15 AM|assert ok|report 2026-03-15T10:15:00Z|');
            10: exit('pre 1 hour|val P0DT0H1M30.0S|set ok|value 1 minute 30 seconds|assert ok|report P0DT0H1M30.0S|');
            11: exit('pre {11111111-2222-3333-4444-555555555555}|val {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE}|set ok|value {aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee}|assert ok|report {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE}|');
            12: exit('pre 1W|val 1M+2D|set ok|value 1M+2D|assert ok|report 1M+2D|');
            13: exit('pre Gamma|val 1|set ok|value Beta|assert ok|report 1|');
            14: exit('pre Gamma|val 5|set ok|value Beta|assert ok|report 5|');
        end;
    end;

    [Test] [HandlerFunctions('HGlobal')] procedure G01Text() begin Go(62265, 1); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G02Code() begin Go(62265, 2); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G03Integer() begin Go(62265, 3); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G04BigInteger() begin Go(62265, 4); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G05Decimal() begin Go(62265, 5); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G06Boolean() begin Go(62265, 6); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G07Date() begin Go(62265, 7); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G08Time() begin Go(62265, 8); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G09DateTime() begin Go(62265, 9); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G10Duration() begin Go(62265, 10); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G11Guid() begin Go(62265, 11); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G12DateFormula() begin Go(62265, 12); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G13Option() begin Go(62265, 13); end;
    [Test] [HandlerFunctions('HGlobal')] procedure G14Enum() begin Go(62265, 14); end;
    [Test] [HandlerFunctions('HField')] procedure R01Text() begin Go(62266, 1); end;
    [Test] [HandlerFunctions('HField')] procedure R02Code() begin Go(62266, 2); end;
    [Test] [HandlerFunctions('HField')] procedure R03Integer() begin Go(62266, 3); end;
    [Test] [HandlerFunctions('HField')] procedure R04BigInteger() begin Go(62266, 4); end;
    [Test] [HandlerFunctions('HField')] procedure R05Decimal() begin Go(62266, 5); end;
    [Test] [HandlerFunctions('HField')] procedure R06Boolean() begin Go(62266, 6); end;
    [Test] [HandlerFunctions('HField')] procedure R07Date() begin Go(62266, 7); end;
    [Test] [HandlerFunctions('HField')] procedure R08Time() begin Go(62266, 8); end;
    [Test] [HandlerFunctions('HField')] procedure R09DateTime() begin Go(62266, 9); end;
    [Test] [HandlerFunctions('HField')] procedure R10Duration() begin Go(62266, 10); end;
    [Test] [HandlerFunctions('HField')] procedure R11Guid() begin Go(62266, 11); end;
    [Test] [HandlerFunctions('HField')] procedure R12DateFormula() begin Go(62266, 12); end;
    [Test] [HandlerFunctions('HField')] procedure R13Option() begin Go(62266, 13); end;
    [Test] [HandlerFunctions('HField')] procedure R14Enum() begin Go(62266, 14); end;
    [Test] [HandlerFunctions('HElement')] procedure A01Text() begin Go(62267, 1); end;
    [Test] [HandlerFunctions('HElement')] procedure A02Code() begin Go(62267, 2); end;
    [Test] [HandlerFunctions('HElement')] procedure A03Integer() begin Go(62267, 3); end;
    [Test] [HandlerFunctions('HElement')] procedure A04BigInteger() begin Go(62267, 4); end;
    [Test] [HandlerFunctions('HElement')] procedure A05Decimal() begin Go(62267, 5); end;
    [Test] [HandlerFunctions('HElement')] procedure A06Boolean() begin Go(62267, 6); end;
    [Test] [HandlerFunctions('HElement')] procedure A07Date() begin Go(62267, 7); end;
    [Test] [HandlerFunctions('HElement')] procedure A08Time() begin Go(62267, 8); end;
    [Test] [HandlerFunctions('HElement')] procedure A09DateTime() begin Go(62267, 9); end;
    [Test] [HandlerFunctions('HElement')] procedure A10Duration() begin Go(62267, 10); end;
    [Test] [HandlerFunctions('HElement')] procedure A11Guid() begin Go(62267, 11); end;
    [Test] [HandlerFunctions('HElement')] procedure A12DateFormula() begin Go(62267, 12); end;
    [Test] [HandlerFunctions('HElement')] procedure A13Option() begin Go(62267, 13); end;
    [Test] [HandlerFunctions('HElement')] procedure A14Enum() begin Go(62267, 14); end;
    [Test] [HandlerFunctions('HSection')] procedure S01Text() begin Go(62268, 1); end;
    [Test] [HandlerFunctions('HSection')] procedure S02Code() begin Go(62268, 2); end;
    [Test] [HandlerFunctions('HSection')] procedure S03Integer() begin Go(62268, 3); end;
    [Test] [HandlerFunctions('HSection')] procedure S04BigInteger() begin Go(62268, 4); end;
    [Test] [HandlerFunctions('HSection')] procedure S05Decimal() begin Go(62268, 5); end;
    [Test] [HandlerFunctions('HSection')] procedure S06Boolean() begin Go(62268, 6); end;
    [Test] [HandlerFunctions('HSection')] procedure S07Date() begin Go(62268, 7); end;
    [Test] [HandlerFunctions('HSection')] procedure S08Time() begin Go(62268, 8); end;
    [Test] [HandlerFunctions('HSection')] procedure S09DateTime() begin Go(62268, 9); end;
    [Test] [HandlerFunctions('HSection')] procedure S10Duration() begin Go(62268, 10); end;
    [Test] [HandlerFunctions('HSection')] procedure S11Guid() begin Go(62268, 11); end;
    [Test] [HandlerFunctions('HSection')] procedure S12DateFormula() begin Go(62268, 12); end;
    [Test] [HandlerFunctions('HSection')] procedure S13Option() begin Go(62268, 13); end;
    [Test] [HandlerFunctions('HSection')] procedure S14Enum() begin Go(62268, 14); end;
    [Test] [HandlerFunctions('HBase')] procedure X01Text() begin Go(62269, 1); end;
    [Test] [HandlerFunctions('HBase')] procedure X02Code() begin Go(62269, 2); end;
    [Test] [HandlerFunctions('HBase')] procedure X03Integer() begin Go(62269, 3); end;
    [Test] [HandlerFunctions('HBase')] procedure X04BigInteger() begin Go(62269, 4); end;
    [Test] [HandlerFunctions('HBase')] procedure X05Decimal() begin Go(62269, 5); end;
    [Test] [HandlerFunctions('HBase')] procedure X06Boolean() begin Go(62269, 6); end;
    [Test] [HandlerFunctions('HBase')] procedure X07Date() begin Go(62269, 7); end;
    [Test] [HandlerFunctions('HBase')] procedure X08Time() begin Go(62269, 8); end;
    [Test] [HandlerFunctions('HBase')] procedure X09DateTime() begin Go(62269, 9); end;
    [Test] [HandlerFunctions('HBase')] procedure X10Duration() begin Go(62269, 10); end;
    [Test] [HandlerFunctions('HBase')] procedure X11Guid() begin Go(62269, 11); end;
    [Test] [HandlerFunctions('HBase')] procedure X12DateFormula() begin Go(62269, 12); end;
    [Test] [HandlerFunctions('HBase')] procedure X13Option() begin Go(62269, 13); end;
    [Test] [HandlerFunctions('HBase')] procedure X14Enum() begin Go(62269, 14); end;

    // Enum entries, on a control over a record field (e2) and over a requestpage variable (e4); captions differ from names
    [Test] [HandlerFunctions('HEntry')] procedure E1EnumValue() begin GoWith(62270, 1, 'val e2 3|e2 ok|val e4 3|e4 ok|value Dos Dos|report 0 0 0 0 0 0 3|'); end;
    [Test] [HandlerFunctions('HEntry')] procedure E2Integer() begin GoWith(62270, 2, 'val e2 3|e2 ok|val e4 3|e4 ok|value Dos Dos|report 0 0 0 0 0 0 3|'); end;
    [Test] [HandlerFunctions('HEntry')] procedure E3VariantName() begin GoWith(62270, 3, 'e2 [Evaluate:Format] The value "Two" can''t be evaluated into type Option.|e4 [Evaluate:Format] The value "Two" can''t be evaluated into type Option.|value Uno Uno|report 0 0 0 0 0 0 0|'); end;
    [Test] [HandlerFunctions('HEntry')] procedure E4VariantEnum() begin GoWith(62270, 4, 'val e2 3|e2 ok|val e4 3|e4 ok|value Dos Dos|report 0 0 0 0 0 0 3|'); end;
    [Test] [HandlerFunctions('HEntry')] procedure E5Caption() begin GoWith(62270, 5, 'val e2 3|e2 ok|val e4 3|e4 ok|value Dos Dos|report 0 0 0 0 0 0 3|'); end;
    [Test] [HandlerFunctions('HEntry')] procedure E6Name() begin GoWith(62270, 6, 'e2 [TestValidation] Validation error for Field: e2,  Message = ''Your entry of ''Two'' is not an acceptable value for ''e2''.''|e4 [TestValidation] Validation error for Field: e4,  Message = ''Your entry of ''Two'' is not an acceptable value for ''e4''.''|value 0 0|report 0 0 0 0 0 0 0|'); end;
    [Test] [HandlerFunctions('HEntry')] procedure E7Unknown() begin GoWith(62270, 7, 'e2 [TestValidation] Validation error for Field: e2,  Message = ''Your entry of ''Zzz'' is not an acceptable value for ''e2''.''|e4 [TestValidation] Validation error for Field: e4,  Message = ''Your entry of ''Zzz'' is not an acceptable value for ''e4''.''|value 0 0|report 0 0 0 0 0 0 0|'); end;
    // no group, no OnValidate, temporary record
    [Test] [HandlerFunctions('HShape')] procedure M1Shapes() begin GoWith(62270, 1, 'val ng 1|val tmp 5|value 1 2 3 4 5 Beta|report 3 4 0 0 0 5 0|'); end;
    // the table field's OnValidate does not run
    [Test] [HandlerFunctions('HTable')] procedure M2TableOnValidate() begin GoWith(62270, 1, 'control 4 0|tv ok|tv2 ok|value 4 6|report 0 0 4 6 0 0 0|'); end;
    [Test] [HandlerFunctions('HSaved')] procedure M3SaveValues()
    begin
        Exp := 'saved 11 12 13 14 Beta|';
        Start(1);
        Report.RunModal(62271);
        L.Reset(2);
        Report.RunModal(62271);
        Done();
    end;

    [Test] [HandlerFunctions('HSection')] procedure M4Parameters()
    var
        P: Text;
    begin
        Start(3);
        P := Report.RunRequestPage(62268);
        Start(3);
        // the names are the variable names, without a requestpage prefix
        P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '<Field name="sDa">') - StrPos(P, '<Options>'));
        L.Add(P);
        Exp := '<Options><Field name="sTx">Pre</Field><Field name="sCd">PRE</Field><Field name="sIn">5</Field><Field name="sBi">7</Field><Field name="sDe">7.5</Field><Field name="sBo">true</Field>|';
        Done();
    end;

    [RequestPageHandler]
    procedure HEntry(var P: TestRequestPage "LT RqM Small")
    var
        V: Variant;
    begin
        case L.Which() of
            1: begin asserterror begin P.e2.SetValue("LT RqM Cap"::Two); Error('ok'); end; L.Err('e2'); asserterror begin P.e4.SetValue("LT RqM Cap"::Two); Error('ok'); end; L.Err('e4'); end;
            2: begin asserterror begin P.e2.SetValue(3); Error('ok'); end; L.Err('e2'); asserterror begin P.e4.SetValue(3); Error('ok'); end; L.Err('e4'); end;
            3: begin V := 'Two'; asserterror begin P.e2.SetValue(V); Error('ok'); end; L.Err('e2'); asserterror begin P.e4.SetValue(V); Error('ok'); end; L.Err('e4'); end;
            4: begin V := "LT RqM Cap"::Two; asserterror begin P.e2.SetValue(V); Error('ok'); end; L.Err('e2'); asserterror begin P.e4.SetValue(V); Error('ok'); end; L.Err('e4'); end;
            5: begin asserterror begin P.e2.SetValue('Dos'); Error('ok'); end; L.Err('e2'); asserterror begin P.e4.SetValue('Dos'); Error('ok'); end; L.Err('e4'); end;
            6: begin asserterror begin P.e2.SetValue('Two'); Error('ok'); end; L.Err('e2'); asserterror begin P.e4.SetValue('Two'); Error('ok'); end; L.Err('e4'); end;
            7: begin asserterror begin P.e2.SetValue('Zzz'); Error('ok'); end; L.Err('e2'); asserterror begin P.e4.SetValue('Zzz'); Error('ok'); end; L.Err('e4'); end;
        end;
        L.Add('value ' + P.e2.Value() + ' ' + P.e4.Value());
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HShape(var P: TestRequestPage "LT RqM Small")
    begin
        P.ng.SetValue(1);
        P.bare.SetValue(2);
        P.bareR.SetValue(3);
        P.bareA.SetValue(4);
        P.nt.SetValue(5);
        P.tmp.SetValue('Beta');
        L.Add(StrSubstNo('value %1 %2 %3 %4 %5 %6', P.ng.Value(), P.bare.Value(), P.bareR.Value(), P.bareA.Value(), P.nt.Value(), P.tmp.Value()));
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HTable(var P: TestRequestPage "LT RqM Small")
    begin
        asserterror begin P.tv.SetValue(4); Error('ok'); end; L.Err('tv');
        asserterror begin P.tv2.SetValue(6); Error('ok'); end; L.Err('tv2');
        L.Add('value ' + P.tv.Value() + ' ' + P.tv2.Value());
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HSaved(var P: TestRequestPage "LT RqM Saved")
    begin
        if L.Which() = 1 then begin
            P.gv.SetValue(11);
            P.f.SetValue(12);
            P.a.SetValue(13);
            P.s.SetValue(14);
            P.se.SetValue('Beta');
        end else
            L.Add(StrSubstNo('saved %1 %2 %3 %4 %5', P.gv.Value(), P.f.Value(), P.a.Value(), P.s.Value(), P.se.Value()));
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HGlobal(var P: TestRequestPage "LT RqM Global")
    begin
        case L.Which() of
            1: begin L.Add('pre ' + P.c01.Value()); asserterror begin P.c01.SetValue('Abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c01.Value()); asserterror begin P.c01.AssertEquals('Abc'); Error('ok'); end; L.Err('assert'); end;
            2: begin L.Add('pre ' + P.c02.Value()); asserterror begin P.c02.SetValue('abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c02.Value()); asserterror begin P.c02.AssertEquals('abc'); Error('ok'); end; L.Err('assert'); end;
            3: begin L.Add('pre ' + P.c03.Value()); asserterror begin P.c03.SetValue(5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c03.Value()); asserterror begin P.c03.AssertEquals(5); Error('ok'); end; L.Err('assert'); end;
            4: begin L.Add('pre ' + P.c04.Value()); asserterror begin P.c04.SetValue(5000000000L); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c04.Value()); asserterror begin P.c04.AssertEquals(5000000000L); Error('ok'); end; L.Err('assert'); end;
            5: begin L.Add('pre ' + P.c05.Value()); asserterror begin P.c05.SetValue(1234.5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c05.Value()); asserterror begin P.c05.AssertEquals(1234.5); Error('ok'); end; L.Err('assert'); end;
            6: begin L.Add('pre ' + P.c06.Value()); asserterror begin P.c06.SetValue(false); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c06.Value()); asserterror begin P.c06.AssertEquals(false); Error('ok'); end; L.Err('assert'); end;
            7: begin L.Add('pre ' + P.c07.Value()); asserterror begin P.c07.SetValue(20260315D); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c07.Value()); asserterror begin P.c07.AssertEquals(20260315D); Error('ok'); end; L.Err('assert'); end;
            8: begin L.Add('pre ' + P.c08.Value()); asserterror begin P.c08.SetValue(101500T); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c08.Value()); asserterror begin P.c08.AssertEquals(101500T); Error('ok'); end; L.Err('assert'); end;
            9: begin L.Add('pre ' + P.c09.Value()); asserterror begin P.c09.SetValue(Dt); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c09.Value()); asserterror begin P.c09.AssertEquals(Dt); Error('ok'); end; L.Err('assert'); end;
            10: begin L.Add('pre ' + P.c10.Value()); asserterror begin P.c10.SetValue(Du); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c10.Value()); asserterror begin P.c10.AssertEquals(Du); Error('ok'); end; L.Err('assert'); end;
            11: begin L.Add('pre ' + P.c11.Value()); asserterror begin P.c11.SetValue(Gu); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c11.Value()); asserterror begin P.c11.AssertEquals(Gu); Error('ok'); end; L.Err('assert'); end;
            12: begin L.Add('pre ' + P.c12.Value()); asserterror begin P.c12.SetValue(Df); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c12.Value()); asserterror begin P.c12.AssertEquals(Df); Error('ok'); end; L.Err('assert'); end;
            13: begin L.Add('pre ' + P.c13.Value()); asserterror begin P.c13.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c13.Value()); asserterror begin P.c13.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
            14: begin L.Add('pre ' + P.c14.Value()); asserterror begin P.c14.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c14.Value()); asserterror begin P.c14.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
        end;
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HField(var P: TestRequestPage "LT RqM Field")
    begin
        case L.Which() of
            1: begin L.Add('pre ' + P.c01.Value()); asserterror begin P.c01.SetValue('Abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c01.Value()); asserterror begin P.c01.AssertEquals('Abc'); Error('ok'); end; L.Err('assert'); end;
            2: begin L.Add('pre ' + P.c02.Value()); asserterror begin P.c02.SetValue('abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c02.Value()); asserterror begin P.c02.AssertEquals('abc'); Error('ok'); end; L.Err('assert'); end;
            3: begin L.Add('pre ' + P.c03.Value()); asserterror begin P.c03.SetValue(5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c03.Value()); asserterror begin P.c03.AssertEquals(5); Error('ok'); end; L.Err('assert'); end;
            4: begin L.Add('pre ' + P.c04.Value()); asserterror begin P.c04.SetValue(5000000000L); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c04.Value()); asserterror begin P.c04.AssertEquals(5000000000L); Error('ok'); end; L.Err('assert'); end;
            5: begin L.Add('pre ' + P.c05.Value()); asserterror begin P.c05.SetValue(1234.5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c05.Value()); asserterror begin P.c05.AssertEquals(1234.5); Error('ok'); end; L.Err('assert'); end;
            6: begin L.Add('pre ' + P.c06.Value()); asserterror begin P.c06.SetValue(false); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c06.Value()); asserterror begin P.c06.AssertEquals(false); Error('ok'); end; L.Err('assert'); end;
            7: begin L.Add('pre ' + P.c07.Value()); asserterror begin P.c07.SetValue(20260315D); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c07.Value()); asserterror begin P.c07.AssertEquals(20260315D); Error('ok'); end; L.Err('assert'); end;
            8: begin L.Add('pre ' + P.c08.Value()); asserterror begin P.c08.SetValue(101500T); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c08.Value()); asserterror begin P.c08.AssertEquals(101500T); Error('ok'); end; L.Err('assert'); end;
            9: begin L.Add('pre ' + P.c09.Value()); asserterror begin P.c09.SetValue(Dt); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c09.Value()); asserterror begin P.c09.AssertEquals(Dt); Error('ok'); end; L.Err('assert'); end;
            10: begin L.Add('pre ' + P.c10.Value()); asserterror begin P.c10.SetValue(Du); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c10.Value()); asserterror begin P.c10.AssertEquals(Du); Error('ok'); end; L.Err('assert'); end;
            11: begin L.Add('pre ' + P.c11.Value()); asserterror begin P.c11.SetValue(Gu); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c11.Value()); asserterror begin P.c11.AssertEquals(Gu); Error('ok'); end; L.Err('assert'); end;
            12: begin L.Add('pre ' + P.c12.Value()); asserterror begin P.c12.SetValue(Df); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c12.Value()); asserterror begin P.c12.AssertEquals(Df); Error('ok'); end; L.Err('assert'); end;
            13: begin L.Add('pre ' + P.c13.Value()); asserterror begin P.c13.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c13.Value()); asserterror begin P.c13.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
            14: begin L.Add('pre ' + P.c14.Value()); asserterror begin P.c14.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c14.Value()); asserterror begin P.c14.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
        end;
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HElement(var P: TestRequestPage "LT RqM Element")
    begin
        case L.Which() of
            1: begin L.Add('pre ' + P.c01.Value()); asserterror begin P.c01.SetValue('Abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c01.Value()); asserterror begin P.c01.AssertEquals('Abc'); Error('ok'); end; L.Err('assert'); end;
            2: begin L.Add('pre ' + P.c02.Value()); asserterror begin P.c02.SetValue('abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c02.Value()); asserterror begin P.c02.AssertEquals('abc'); Error('ok'); end; L.Err('assert'); end;
            3: begin L.Add('pre ' + P.c03.Value()); asserterror begin P.c03.SetValue(5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c03.Value()); asserterror begin P.c03.AssertEquals(5); Error('ok'); end; L.Err('assert'); end;
            4: begin L.Add('pre ' + P.c04.Value()); asserterror begin P.c04.SetValue(5000000000L); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c04.Value()); asserterror begin P.c04.AssertEquals(5000000000L); Error('ok'); end; L.Err('assert'); end;
            5: begin L.Add('pre ' + P.c05.Value()); asserterror begin P.c05.SetValue(1234.5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c05.Value()); asserterror begin P.c05.AssertEquals(1234.5); Error('ok'); end; L.Err('assert'); end;
            6: begin L.Add('pre ' + P.c06.Value()); asserterror begin P.c06.SetValue(false); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c06.Value()); asserterror begin P.c06.AssertEquals(false); Error('ok'); end; L.Err('assert'); end;
            7: begin L.Add('pre ' + P.c07.Value()); asserterror begin P.c07.SetValue(20260315D); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c07.Value()); asserterror begin P.c07.AssertEquals(20260315D); Error('ok'); end; L.Err('assert'); end;
            8: begin L.Add('pre ' + P.c08.Value()); asserterror begin P.c08.SetValue(101500T); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c08.Value()); asserterror begin P.c08.AssertEquals(101500T); Error('ok'); end; L.Err('assert'); end;
            9: begin L.Add('pre ' + P.c09.Value()); asserterror begin P.c09.SetValue(Dt); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c09.Value()); asserterror begin P.c09.AssertEquals(Dt); Error('ok'); end; L.Err('assert'); end;
            10: begin L.Add('pre ' + P.c10.Value()); asserterror begin P.c10.SetValue(Du); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c10.Value()); asserterror begin P.c10.AssertEquals(Du); Error('ok'); end; L.Err('assert'); end;
            11: begin L.Add('pre ' + P.c11.Value()); asserterror begin P.c11.SetValue(Gu); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c11.Value()); asserterror begin P.c11.AssertEquals(Gu); Error('ok'); end; L.Err('assert'); end;
            12: begin L.Add('pre ' + P.c12.Value()); asserterror begin P.c12.SetValue(Df); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c12.Value()); asserterror begin P.c12.AssertEquals(Df); Error('ok'); end; L.Err('assert'); end;
            13: begin L.Add('pre ' + P.c13.Value()); asserterror begin P.c13.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c13.Value()); asserterror begin P.c13.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
            14: begin L.Add('pre ' + P.c14.Value()); asserterror begin P.c14.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c14.Value()); asserterror begin P.c14.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
        end;
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HSection(var P: TestRequestPage "LT RqM Section")
    begin
        case L.Which() of
            1: begin L.Add('pre ' + P.c01.Value()); asserterror begin P.c01.SetValue('Abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c01.Value()); asserterror begin P.c01.AssertEquals('Abc'); Error('ok'); end; L.Err('assert'); end;
            2: begin L.Add('pre ' + P.c02.Value()); asserterror begin P.c02.SetValue('abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c02.Value()); asserterror begin P.c02.AssertEquals('abc'); Error('ok'); end; L.Err('assert'); end;
            3: begin L.Add('pre ' + P.c03.Value()); asserterror begin P.c03.SetValue(5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c03.Value()); asserterror begin P.c03.AssertEquals(5); Error('ok'); end; L.Err('assert'); end;
            4: begin L.Add('pre ' + P.c04.Value()); asserterror begin P.c04.SetValue(5000000000L); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c04.Value()); asserterror begin P.c04.AssertEquals(5000000000L); Error('ok'); end; L.Err('assert'); end;
            5: begin L.Add('pre ' + P.c05.Value()); asserterror begin P.c05.SetValue(1234.5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c05.Value()); asserterror begin P.c05.AssertEquals(1234.5); Error('ok'); end; L.Err('assert'); end;
            6: begin L.Add('pre ' + P.c06.Value()); asserterror begin P.c06.SetValue(false); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c06.Value()); asserterror begin P.c06.AssertEquals(false); Error('ok'); end; L.Err('assert'); end;
            7: begin L.Add('pre ' + P.c07.Value()); asserterror begin P.c07.SetValue(20260315D); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c07.Value()); asserterror begin P.c07.AssertEquals(20260315D); Error('ok'); end; L.Err('assert'); end;
            8: begin L.Add('pre ' + P.c08.Value()); asserterror begin P.c08.SetValue(101500T); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c08.Value()); asserterror begin P.c08.AssertEquals(101500T); Error('ok'); end; L.Err('assert'); end;
            9: begin L.Add('pre ' + P.c09.Value()); asserterror begin P.c09.SetValue(Dt); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c09.Value()); asserterror begin P.c09.AssertEquals(Dt); Error('ok'); end; L.Err('assert'); end;
            10: begin L.Add('pre ' + P.c10.Value()); asserterror begin P.c10.SetValue(Du); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c10.Value()); asserterror begin P.c10.AssertEquals(Du); Error('ok'); end; L.Err('assert'); end;
            11: begin L.Add('pre ' + P.c11.Value()); asserterror begin P.c11.SetValue(Gu); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c11.Value()); asserterror begin P.c11.AssertEquals(Gu); Error('ok'); end; L.Err('assert'); end;
            12: begin L.Add('pre ' + P.c12.Value()); asserterror begin P.c12.SetValue(Df); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c12.Value()); asserterror begin P.c12.AssertEquals(Df); Error('ok'); end; L.Err('assert'); end;
            13: begin L.Add('pre ' + P.c13.Value()); asserterror begin P.c13.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c13.Value()); asserterror begin P.c13.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
            14: begin L.Add('pre ' + P.c14.Value()); asserterror begin P.c14.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c14.Value()); asserterror begin P.c14.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
        end;
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HBase(var P: TestRequestPage "LT RqM Base")
    begin
        case L.Which() of
            1: begin L.Add('pre ' + P.c01.Value()); asserterror begin P.c01.SetValue('Abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c01.Value()); asserterror begin P.c01.AssertEquals('Abc'); Error('ok'); end; L.Err('assert'); end;
            2: begin L.Add('pre ' + P.c02.Value()); asserterror begin P.c02.SetValue('abc'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c02.Value()); asserterror begin P.c02.AssertEquals('abc'); Error('ok'); end; L.Err('assert'); end;
            3: begin L.Add('pre ' + P.c03.Value()); asserterror begin P.c03.SetValue(5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c03.Value()); asserterror begin P.c03.AssertEquals(5); Error('ok'); end; L.Err('assert'); end;
            4: begin L.Add('pre ' + P.c04.Value()); asserterror begin P.c04.SetValue(5000000000L); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c04.Value()); asserterror begin P.c04.AssertEquals(5000000000L); Error('ok'); end; L.Err('assert'); end;
            5: begin L.Add('pre ' + P.c05.Value()); asserterror begin P.c05.SetValue(1234.5); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c05.Value()); asserterror begin P.c05.AssertEquals(1234.5); Error('ok'); end; L.Err('assert'); end;
            6: begin L.Add('pre ' + P.c06.Value()); asserterror begin P.c06.SetValue(false); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c06.Value()); asserterror begin P.c06.AssertEquals(false); Error('ok'); end; L.Err('assert'); end;
            7: begin L.Add('pre ' + P.c07.Value()); asserterror begin P.c07.SetValue(20260315D); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c07.Value()); asserterror begin P.c07.AssertEquals(20260315D); Error('ok'); end; L.Err('assert'); end;
            8: begin L.Add('pre ' + P.c08.Value()); asserterror begin P.c08.SetValue(101500T); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c08.Value()); asserterror begin P.c08.AssertEquals(101500T); Error('ok'); end; L.Err('assert'); end;
            9: begin L.Add('pre ' + P.c09.Value()); asserterror begin P.c09.SetValue(Dt); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c09.Value()); asserterror begin P.c09.AssertEquals(Dt); Error('ok'); end; L.Err('assert'); end;
            10: begin L.Add('pre ' + P.c10.Value()); asserterror begin P.c10.SetValue(Du); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c10.Value()); asserterror begin P.c10.AssertEquals(Du); Error('ok'); end; L.Err('assert'); end;
            11: begin L.Add('pre ' + P.c11.Value()); asserterror begin P.c11.SetValue(Gu); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c11.Value()); asserterror begin P.c11.AssertEquals(Gu); Error('ok'); end; L.Err('assert'); end;
            12: begin L.Add('pre ' + P.c12.Value()); asserterror begin P.c12.SetValue(Df); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c12.Value()); asserterror begin P.c12.AssertEquals(Df); Error('ok'); end; L.Err('assert'); end;
            13: begin L.Add('pre ' + P.c13.Value()); asserterror begin P.c13.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c13.Value()); asserterror begin P.c13.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
            14: begin L.Add('pre ' + P.c14.Value()); asserterror begin P.c14.SetValue('Beta'); Error('ok'); end; L.Err('set'); L.Add('value ' + P.c14.Value()); asserterror begin P.c14.AssertEquals('Beta'); Error('ok'); end; L.Err('assert'); end;
        end;
        P.OK().Invoke();
    end;
}
