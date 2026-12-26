// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own table 97704, page 97711, log 97701, subscribers 97702 and 97703
// Order of caption reads: when OnResolveCaptionClass and the expression run, and what an earlier read leaves for a later one
// A step is <number><reader><field><language>: F = FieldRef.Caption, T = CaptionClassTranslate, P = caption of a control of a
// page opened now, E = TestField error, S = SelectLatestVersion. log = events and expression runs of that step.
// Seq_G: step 3 is asserted as far as BC showed it, steps 4 and 5 run without an assert.
// The sequences share the session: a test expects the captions the earlier tests of this codeunit left there.
// After_*: a bound OnAfterCaptionClassResolve subscriber that answers ''. Under 1033 the log shows no event: the answer is
// the caption that an earlier read left in the session's cache, so the subscriber has no effect there.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97851 "LT CapSrc Read Order"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CapSrc Log";
        Out: Text;

    [Test]
    procedure Field_Caption_ReadOrderA_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSA1033', 'F', 10, 'LTCSS,sa', 1033);
        Check('1FSA1033=answer sa 1033 log=[LTCSS,sa@1033]', 'Seq_A');
        Out := Step('2FSA1031', 'F', 10, 'LTCSS,sa', 1031);
        Check('2FSA1031=answer sa 1031 log=[LTCSS,sa@1031]', 'Seq_A');
        Out := Step('3FSA1033', 'F', 10, 'LTCSS,sa', 1033);
        Check('3FSA1033=answer sa 1033 log=', 'Seq_A');
        Out := Step('4FSA1031', 'F', 10, 'LTCSS,sa', 1031);
        Check('4FSA1031=answer sa 1031 log=', 'Seq_A');
    end;

    [Test]
    procedure Field_Caption_ReadOrderB_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSB1033', 'F', 11, 'LTCSS,sb', 1033);
        Check('1FSB1033=answer sb 1033 log=[LTCSS,sb@1033]', 'Seq_B');
        Out := Step('2FSB1031', 'F', 11, 'LTCSS,sb', 1031);
        Check('2FSB1031=answer sb 1031 log=[LTCSS,sb@1031]', 'Seq_B');
        Out := Step('3TSB1031', 'T', 11, 'LTCSS,sb', 1031);
        Check('3TSB1031=answer sb 1031 log=', 'Seq_B');
        Out := Step('4TSB1033', 'T', 11, 'LTCSS,sb', 1033);
        Check('4TSB1033=answer sb 1033 log=', 'Seq_B');
    end;

    [Test]
    procedure Field_Caption_ReadOrderC_RaisesAsLogged()
    begin
        Init();
        Out := Step('1TSC1033', 'T', 12, 'LTCSS,sc', 1033);
        Check('1TSC1033=answer sc 1033 log=[LTCSS,sc@1033]', 'Seq_C');
        Out := Step('2TSC1031', 'T', 12, 'LTCSS,sc', 1031);
        Check('2TSC1031=answer sc 1031 log=[LTCSS,sc@1031]', 'Seq_C');
        Out := Step('3TSC1033', 'T', 12, 'LTCSS,sc', 1033);
        Check('3TSC1033=answer sc 1033 log=', 'Seq_C');
        Out := Step('4FSC1031', 'F', 12, 'LTCSS,sc', 1031);
        Check('4FSC1031=answer sc 1031 log=', 'Seq_C');
    end;

    [Test]
    procedure Field_Caption_ReadOrderD_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSD1031', 'F', 13, 'LTCSS,sd', 1031);
        Check('1FSD1031=answer sd 1031 log=[LTCSS,sd@1031]', 'Seq_D');
        Out := Step('2TSD1033', 'T', 13, 'LTCSS,sd', 1033);
        Check('2TSD1033=answer sd 1033 log=[LTCSS,sd@1033]', 'Seq_D');
        Out := Step('3FSD1031', 'F', 13, 'LTCSS,sd', 1031);
        Check('3FSD1031=answer sd 1031 log=', 'Seq_D');
    end;

    [Test]
    procedure Field_Caption_ReadOrderE_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSE1033', 'F', 14, 'LTCSS,se', 1033);
        Check('1FSE1033=answer se 1033 log=[LTCSS,se@1033]', 'Seq_E');
        Out := Step('2FSE1031', 'F', 14, 'LTCSS,se', 1031);
        Check('2FSE1031=answer se 1031 log=[LTCSS,se@1031]', 'Seq_E');
        Out := Step('3SSE1031', 'S', 14, 'LTCSS,se', 1031);
        Check('3SSE1031= log=', 'Seq_E');
        Out := Step('4TSE1031', 'T', 14, 'LTCSS,se', 1031);
        Check('4TSE1031=answer se 1031 log=[LTCSS,se@1031]', 'Seq_E');
        Out := Step('5FSE1033', 'F', 14, 'LTCSS,se', 1033);
        Check('5FSE1033=answer se 1033 log=[LTCSS,se@1033]', 'Seq_E');
        Out := Step('6FSE1031', 'F', 14, 'LTCSS,se', 1031);
        Check('6FSE1031=answer se 1031 log=', 'Seq_E');
    end;

    [Test]
    procedure Field_Caption_ReadOrderF_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSF1033', 'F', 15, 'LTCSS,sf', 1033);
        Check('1FSF1033=answer sf 1033 log=[LTCSS,sf@1033]', 'Seq_F');
        Out := Step('2FSV1031', 'F', 24, 'LTCSV,sv', 1031);
        Check('2FSV1031=answer sv 1031 log=[LTCSV,sv@1031]', 'Seq_F');
        Out := Step('3FSF1033', 'F', 15, 'LTCSS,sf', 1033);
        Check('3FSF1033=answer sf 1033 log=[LTCSS,sf@1033]', 'Seq_F');
        Out := Step('4FSF1031', 'F', 15, 'LTCSS,sf', 1031);
        Check('4FSF1031=answer sf 1031 log=[LTCSS,sf@1031]', 'Seq_F');
    end;

    [Test]
    procedure Field_Caption_ReadOrderG_RaisesAsLogged()
    begin
        Init();
        Out := Step('1PSG1033', 'P', 16, 'LTCSS,sg', 1033);
        Check('1PSG1033=answer sg 1033 log=[LTCSS,sa@1033][LTCSS,sb@1033][LTCSS,sc@1033][LTCSS,sd@1033][LTCSS,se@1033][LTCSS,sg@1033][LTCSS,sh@1033][LTCSE,sj@1033][run SK][LTCSS,sk@1033][LTCSS,sl@1033][run SM][LTCSS,sm@1033][LTCSQ,sn@1033][LTCSV,sv@1033][run SX][LTCSQ,AFT q@1033][run AX3][run AXT][run AXQ][LTCSQ,AFT xq@1033][LTCSS,sa@1033][LTCSS,sb@1033][LTCSS,sc@1033][LTCSS,sd@1033][LTCSS,se@1033][LTCSS,sf@1033][LTCSS,sg@1033][LTCSS,sh@1033][LTCSE,sj@1033][run SK][LTCSS,sk@1033][LTCSS,sl@1033][run SM][LTCSS,sm@1033][LTCSQ,sn@1033][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ]', 'Seq_G');
        Out := Step('2PSG1031', 'P', 16, 'LTCSS,sg', 1031);
        Check('2PSG1031=answer sg 1031 log=[LTCSS,sa@1031][LTCSS,sb@1031][LTCSS,sc@1031][LTCSS,sd@1031][LTCSS,se@1031][LTCSS,sf@1031][LTCSS,sg@1031][LTCSS,sh@1031][LTCSE,sj@1031][run SK][LTCSS,sk@1031][LTCSS,sl@1031][run SM][LTCSS,sm@1031][LTCSQ,sn@1031][LTCSV,sv@1031][run SX][LTCSQ,AFT q@1031][run AX3][run AXT][run AXQ][LTCSQ,AFT xq@1031][LTCSS,sa@1031][LTCSS,sb@1031][LTCSS,sc@1031][LTCSS,sd@1031][LTCSS,se@1031][LTCSS,sf@1031][LTCSS,sg@1031][LTCSS,sh@1031][LTCSE,sj@1031][run SK][LTCSS,sk@1031][LTCSS,sl@1031][run SM][LTCSS,sm@1031][LTCSQ,sn@1031][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ]', 'Seq_G');
        Out := Step('3PSG1033', 'P', 16, 'LTCSS,sg', 1033);
        CheckStart('3PSG1033=answer sg 1033 log=[LTCSS,sa@1033][LTCSS,sb@1033][LTCSS,sc@1033][LTCSS,sd@1033][LTCSS,se@1033][LTCSS,sf@1033][LTCSS,sg@1033][LTCSS,sh@1033][LTCSE,sj@1033][run SK][LTCSS,sk@1033][LTCSS,sl@1033][run SM][LTCSS,sm@1033][LTCSQ,sn@1033][LTCSV,sv@1033', 'Seq_G');
        Out := Step('4FSG1031', 'F', 16, 'LTCSS,sg', 1031);
        Out := Step('5FSG1033', 'F', 16, 'LTCSS,sg', 1033);
    end;

    [Test]
    procedure Field_Caption_ReadOrderH_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSH1033', 'F', 17, 'LTCSS,sh', 1033);
        Check('1FSH1033=answer sh 1033 log=', 'Seq_H');
        Out := Step('2PSH1031', 'P', 17, 'LTCSS,sh', 1031);
        Check('2PSH1031=answer sh 1031 log=[LTCSS,sa@1031][LTCSS,sb@1031][LTCSS,sc@1031][LTCSS,sd@1031][LTCSS,se@1031][LTCSS,sf@1031][LTCSS,sh@1031][LTCSE,sj@1031][run SK][LTCSS,sk@1031][LTCSS,sl@1031][run SM][LTCSS,sm@1031][LTCSQ,sn@1031][LTCSV,sv@1031][run SX][LTCSQ,AFT q@1031][run AX3][run AXT][run AXQ][LTCSQ,AFT xq@1031][LTCSS,sa@1031][LTCSS,sb@1031][LTCSS,sc@1031][LTCSS,sd@1031][LTCSS,se@1031][LTCSS,sf@1031][LTCSS,sg@1031][LTCSS,sh@1031][LTCSE,sj@1031][run SK][LTCSS,sk@1031][LTCSS,sl@1031][run SM][LTCSS,sm@1031][LTCSQ,sn@1031][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ]', 'Seq_H');
        Out := Step('3PSH1033', 'P', 17, 'LTCSS,sh', 1033);
        Check('3PSH1033=answer sh 1033 log=[LTCSS,sa@1033][LTCSS,sb@1033][LTCSS,sc@1033][LTCSS,sd@1033][LTCSS,se@1033][LTCSS,sf@1033][LTCSS,sg@1033][LTCSS,sh@1033][LTCSE,sj@1033][run SK][LTCSS,sk@1033][LTCSS,sl@1033][run SM][LTCSS,sm@1033][LTCSQ,sn@1033][LTCSV,sv@1033][run SX][LTCSQ,AFT q@1033][run AX3][run AXT][run AXQ][LTCSQ,AFT xq@1033][LTCSS,sa@1033][LTCSS,sb@1033][LTCSS,sc@1033][LTCSS,sd@1033][LTCSS,se@1033][LTCSS,sf@1033][LTCSS,sg@1033][LTCSS,sh@1033][LTCSE,sj@1033][run SK][LTCSS,sk@1033][LTCSS,sl@1033][run SM][LTCSS,sm@1033][LTCSQ,sn@1033][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ][run SK][run SM][run SX][run AX3][run AXT][run AXQ]', 'Seq_H');
        Out := Step('4TSH1031', 'T', 17, 'LTCSS,sh', 1031);
        Check('4TSH1031=answer sh 1031 log=[LTCSS,sh@1031]', 'Seq_H');
    end;

    [Test]
    procedure Field_Caption_ReadOrderI_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSI1033', 'F', 18, '2,0,si', 1033);
        Check('1FSI1033=si Excl. VAT log=', 'Seq_I');
        Out := Step('2FSI1031', 'F', 18, '2,0,si', 1031);
        Check('2FSI1031=si Excl. VAT log=', 'Seq_I');
        Out := Step('3TSI1031', 'T', 18, '2,0,si', 1031);
        Check('3TSI1031=si Excl. VAT log=', 'Seq_I');
        Out := Step('4TSI1033', 'T', 18, '2,0,si', 1033);
        Check('4TSI1033=si Excl. VAT log=', 'Seq_I');
    end;

    [Test]
    procedure Field_Caption_ReadOrderJ_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSJ1033', 'F', 19, 'LTCSE,sj', 1033);
        Check('1FSJ1033=SJ cap log=', 'Seq_J');
        Out := Step('2FSJ1033', 'F', 19, 'LTCSE,sj', 1033);
        Check('2FSJ1033=SJ cap log=', 'Seq_J');
        Out := Step('3FSJ1031', 'F', 19, 'LTCSE,sj', 1031);
        Check('3FSJ1031=SJ cap [DE] log=[LTCSE,sj@1031]', 'Seq_J');
        Out := Step('4TSJ1031', 'T', 19, 'LTCSE,sj', 1031);
        Check('4TSJ1031= log=', 'Seq_J');
    end;

    [Test]
    procedure Field_Caption_ReadOrderK_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSK1033', 'F', 20, 'LTCSS,sk', 1033);
        Check('1FSK1033=answer sk 1033 log=[run SK]', 'Seq_K');
        Out := Step('2FSK1033', 'F', 20, 'LTCSS,sk', 1033);
        Check('2FSK1033=answer sk 1033 log=[run SK]', 'Seq_K');
        Out := Step('3FSK1031', 'F', 20, 'LTCSS,sk', 1031);
        Check('3FSK1031=answer sk 1031 log=[run SK][LTCSS,sk@1031]', 'Seq_K');
        Out := Step('4FSK1033', 'F', 20, 'LTCSS,sk', 1033);
        Check('4FSK1033=answer sk 1033 log=[run SK]', 'Seq_K');
    end;

    [Test]
    procedure Field_Caption_ReadOrderL_RaisesAsLogged()
    begin
        Init();
        Out := Step('1ESL1033', 'E', 21, 'LTCSS,sl', 1033);
        Check('1ESL1033=answer sl 1033 must have a value in CapSrc Seq: CapSrc Seq No=A. It cannot be zero or empty. log=', 'Seq_L');
        Out := Step('2ESL1033', 'E', 21, 'LTCSS,sl', 1033);
        Check('2ESL1033=answer sl 1033 must have a value in CapSrc Seq: CapSrc Seq No=A. It cannot be zero or empty. log=', 'Seq_L');
        Out := Step('3FSL1033', 'F', 21, 'LTCSS,sl', 1033);
        Check('3FSL1033=answer sl 1033 log=', 'Seq_L');
        Out := Step('4ESL1031', 'E', 21, 'LTCSS,sl', 1031);
        Check('4ESL1031=''answer sl 1031'' muss in ''CapSrc Seq [DE]'' einen Wert enthalten: ''CapSrc Seq No [DE]=A''. Der Wert darf nicht null oder leer sein. log=[LTCSS,sl@1031]', 'Seq_L');
    end;

    [Test]
    procedure Field_Caption_ReadOrderM_RaisesAsLogged()
    begin
        Init();
        Out := Step('1ESM1033', 'E', 22, 'LTCSS,sm', 1033);
        Check('1ESM1033=answer sm 1033 must have a value in CapSrc Seq: CapSrc Seq No=A. It cannot be zero or empty. log=[run SM]', 'Seq_M');
        Out := Step('2ESM1033', 'E', 22, 'LTCSS,sm', 1033);
        Check('2ESM1033=answer sm 1033 must have a value in CapSrc Seq: CapSrc Seq No=A. It cannot be zero or empty. log=[run SM]', 'Seq_M');
        Out := Step('3FSM1033', 'F', 22, 'LTCSS,sm', 1033);
        Check('3FSM1033=answer sm 1033 log=[run SM]', 'Seq_M');
    end;

    [Test]
    procedure Field_Caption_ReadOrderN_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSN1033', 'F', 23, 'LTCSQ,sn', 1033);
        Check('1FSN1033=LTCSQ,sn log=', 'Seq_N');
        Out := Step('2FSN1031', 'F', 23, 'LTCSQ,sn', 1031);
        Check('2FSN1031=LTCSQ,sn log=[LTCSQ,sn@1031]', 'Seq_N');
        Out := Step('3FSN1033', 'F', 23, 'LTCSQ,sn', 1033);
        Check('3FSN1033=LTCSQ,sn log=', 'Seq_N');
        Out := Step('4TSN1031', 'T', 23, 'LTCSQ,sn', 1031);
        Check('4TSN1031=LTCSQ,sn log=', 'Seq_N');
    end;

    [Test]
    procedure Field_Caption_ReadOrderX_RaisesAsLogged()
    begin
        Init();
        Out := Step('1FSX1033', 'F', 25, '3,sx three', 1033);
        Check('1FSX1033=sx three log=[run SX]', 'Seq_X');
        Out := Step('2ESX1033', 'E', 25, '3,sx three', 1033);
        Check('2ESX1033=sx three must have a value in CapSrc Seq: CapSrc Seq No=A. It cannot be zero or empty. log=[run SX]', 'Seq_X');
        Out := Step('3FSX1031', 'F', 25, '3,sx three', 1031);
        Check('3FSX1031=sx three log=[run SX]', 'Seq_X');
        Out := Step('4ESX1031', 'E', 25, '3,sx three', 1031);
        Check('4ESX1031=''sx three'' muss in ''CapSrc Seq [DE]'' einen Wert enthalten: ''CapSrc Seq No [DE]=A''. Der Wert darf nicht null oder leer sein. log=[run SX]', 'Seq_X');
    end;

    [Test]
    procedure Field_Caption_CachedBefore_BlankingSubscriberHasNoEffect_Lang1033()
    begin
        Out := 'OBS|' + After(26, 1033);
        Check('OBS|F=AFT three log=', 'After_A3_1033');
        Out := 'OBS|' + After(27, 1033);
        Check('OBS|F=AFT nocomma log=', 'After_AT_1033');
        Out := 'OBS|' + After(28, 1033);
        Check('OBS|F=LTCSQ,AFT q log=', 'After_AQ_1033');
        Out := 'OBS|' + After(29, 1033);
        Check('OBS|F=AFT xthree log=[run AX3]', 'After_AX3_1033');
        Out := 'OBS|' + After(30, 1033);
        Check('OBS|F=AFT xnocomma log=[run AXT]', 'After_AXT_1033');
        Out := 'OBS|' + After(31, 1033);
        Check('OBS|F=LTCSQ,AFT xq log=[run AXQ]', 'After_AXQ_1033');
    end;

    [Test]
    procedure Field_Caption_AfterSubscriberBlanks_Lang1031()
    begin
        Out := 'OBS|' + After(26, 1031);
        Check('OBS|F=A3 cap [DE] log=', 'After_A3_1031');
        Out := 'OBS|' + After(27, 1031);
        Check('OBS|F=AT cap [DE] log=', 'After_AT_1031');
        Out := 'OBS|' + After(28, 1031);
        Check('OBS|F=AQ cap [DE] log=[LTCSQ,AFT q@1031]', 'After_AQ_1031');
        Out := 'OBS|' + After(29, 1031);
        Check('OBS|F=AX3 cap [DE] log=[run AX3]', 'After_AX3_1031');
        Out := 'OBS|' + After(30, 1031);
        Check('OBS|F=AXT cap [DE] log=[run AXT]', 'After_AXT_1031');
        Out := 'OBS|' + After(31, 1031);
        Check('OBS|F=AXQ cap [DE] log=[run AXQ][LTCSQ,AFT xq@1031]', 'After_AXQ_1031');
    end;

    local procedure Step(Name: Text; Op: Text; No: Integer; Class: Text; L: Integer): Text
    var
        S: Record "LT CapSrc Seq";
        RecRef: RecordRef;
        P: TestPage "LT CapSrc Seq Card";
        V: Text;
    begin
        S.FindFirst();
        RecRef.GetTable(S);
        GlobalLanguage(L);
        case Op of
            'F':
                V := RecRef.Field(No).Caption();
            'T':
                V := CaptionClassTranslate(Class);
            'S':
                SelectLatestVersion();
            'E':
                begin
                    asserterror RecRef.Field(No).TestField();
                    V := GetLastErrorText();
                end;
            'P':
                begin
                    P.OpenView();
                    if Class.EndsWith('sg') then
                        V := P.DSG.Caption()
                    else
                        V := P.DSH.Caption();
                    P.Close();
                end;
        end;
        exit(Name + '=' + V + ' log=' + Log.Take());
    end;

    local procedure After(No: Integer; L: Integer) Result: Text
    var
        Subscriber: Codeunit "LT CapSrc After Subscriber";
    begin
        Init();
        BindSubscription(Subscriber);
        Result := Step('F', 'F', No, '', L);
        UnbindSubscription(Subscriber);
        GlobalLanguage(1033);
    end;

    local procedure CheckStart(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, CopyStr(Out, 1, StrLen(Expected)), Cell);
    end;

    local procedure Init()
    var
        S: Record "LT CapSrc Seq";
    begin
        GlobalLanguage(1033);
        S.DeleteAll();
        S."No." := 'A';
        S.Insert();
        Commit();
        Log.Take();
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, DelChr(Out, '>', ' '), Cell);
    end;
}
