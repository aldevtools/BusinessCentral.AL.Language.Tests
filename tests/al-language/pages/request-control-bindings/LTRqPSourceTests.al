// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-runrequestpage-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert, ALTFixtureCleanup
// BC versions: 27.5+
// Area: request page controls by source expression (report variable, record field, array element, requestpage
// variable, reportextension control): the field names in the parameters text and who reads them, the letter case
// of a Code control, field properties against control properties, the default caption, SaveValues per run route.
// Not measured: Execute on a report with a layout, SaveAs on a variable with SaveValues, a requestpage variable
// after Execute or SaveAs, FlowFilter, XmlPort request page, cultures other than en-US.
// local object: every object here is the request page under test or its own log (the reports assert control names)
codeunit 62221 "LT PQ Source Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        L: Codeunit "LT PQ Log";

    // ---- parameters text: a field is named by the source expression of its control

    [Test] [HandlerFunctions('HBind')]
    procedure ParametersNameReportVariable()
    begin
        Has(BindParameters(), '<Field name="gCd">N0</Field><Field name="gNu">11</Field><Field name="gEn">5</Field><Field name="gDa">2026-03-11</Field><Field name="gBo">true</Field>');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure ParametersNameRecordField()
    begin
        Has(BindParameters(), '<Field name="R.&quot;Cd&quot;">N1</Field><Field name="R.&quot;Nu&quot;">12</Field><Field name="R.&quot;En&quot;">5</Field><Field name="R.&quot;Da&quot;">2026-03-12</Field><Field name="R.&quot;Bo&quot;">true</Field>');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure ParametersNameArrayElement()
    begin
        Has(BindParameters(), '<Field name="aCd[2]">N2</Field><Field name="aNu[2]">13</Field><Field name="aEn[2]">5</Field><Field name="aDa[2]">2026-03-13</Field><Field name="aBo[2]">true</Field>');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure ParametersNameRequestPageVariable()
    begin
        Has(BindParameters(), '<Field name="sCd">N3</Field><Field name="sNu">14</Field><Field name="sEn">5</Field><Field name="sDa">2026-03-14</Field><Field name="sBo">true</Field>');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure ParametersNameExtensionVariable()
    begin
        Has(BindParameters(), '<Field name="xCd">N4</Field><Field name="xNu">15</Field><Field name="xEn">5</Field><Field name="xDa">2026-03-15</Field><Field name="xBo">true</Field>');
    end;

    [Test] [HandlerFunctions('HSame')]
    procedure ParametersNameRecordFieldWithControlOfSameName()
    var
        P: Text;
    begin
        P := SameParameters();
        Has(P, '<Field name="R.&quot;Cd&quot;">N1</Field>');
        Has(P, '<Field name="R.&quot;En&quot;">5</Field>');
    end;

    [Test] [HandlerFunctions('HSame')]
    procedure ParametersNameArrayElementWithControlOfSameName()
    var
        P: Text;
    begin
        P := SameParameters();
        Has(P, '<Field name="aCd[2]">N2</Field>');
        Has(P, '<Field name="aEn[2]">5</Field>');
    end;

    // ---- Report.Execute reads the parameters text

    [Test] [HandlerFunctions('HBind')]
    procedure ExecuteAppliesReportVariable()
    begin
        ExecuteBind();
        Assert.AreEqual('rep G N0;11;5;2026-03-11;true', L.Line('rep G '), 'report variable');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure ExecuteAppliesRecordField()
    begin
        ExecuteBind();
        Assert.AreEqual('rep R N1;12;5;2026-03-12;true', L.Line('rep R '), 'record field');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure ExecuteAppliesArrayElement()
    begin
        ExecuteBind();
        Assert.AreEqual('rep A N2;13;5;2026-03-13;true', L.Line('rep A '), 'array element');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure ExecuteAppliesExtensionVariable()
    begin
        ExecuteBind();
        Assert.AreEqual('rep X N4;15;5;2026-03-15;true', L.Line('rep X '), 'extension variable');
    end;

    [Test] [HandlerFunctions('HSame')]
    procedure ExecuteAppliesRecordFieldWithControlOfSameName()
    begin
        ExecuteSame();
        Assert.AreEqual('rep R N1;5', L.Line('rep R '), 'record field');
    end;

    [Test] [HandlerFunctions('HSame')]
    procedure ExecuteAppliesArrayElementWithControlOfSameName()
    begin
        ExecuteSame();
        Assert.AreEqual('rep A N2;5', L.Line('rep A '), 'array element');
    end;

    // ---- Report.RunRequestPage reads the parameters text

    [Test] [HandlerFunctions('HBind')]
    procedure RunRequestPageRestoresReportVariable()
    begin
        ReopenBind();
        Assert.AreEqual('val G N0;11;Beta;3/11/2026;Yes', L.Line('val G '), 'report variable');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure RunRequestPageRestoresRecordField()
    begin
        ReopenBind();
        Assert.AreEqual('val R N1;12;Beta;3/12/2026;Yes', L.Line('val R '), 'record field');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure RunRequestPageRestoresArrayElement()
    begin
        ReopenBind();
        Assert.AreEqual('val A N2;13;Beta;3/13/2026;Yes', L.Line('val A '), 'array element');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure RunRequestPageRestoresRequestPageVariable()
    begin
        ReopenBind();
        Assert.AreEqual('val S N3;14;Beta;3/14/2026;Yes', L.Line('val S '), 'requestpage variable');
    end;

    [Test] [HandlerFunctions('HBind')]
    procedure RunRequestPageRestoresExtensionVariable()
    begin
        ReopenBind();
        Assert.AreEqual('val X N4;15;Beta;3/15/2026;Yes', L.Line('val X '), 'extension variable');
    end;

    // ---- Report.SaveAs reads the parameters text

    [Test] [HandlerFunctions('HBindOut')]
    procedure SaveAsAppliesReportVariable()
    begin
        SaveAsBind();
        Assert.AreEqual('rep G N0;11;5;2026-03-11;true', L.Line('rep G '), 'report variable');
    end;

    [Test] [HandlerFunctions('HBindOut')]
    procedure SaveAsAppliesRecordField()
    begin
        SaveAsBind();
        Assert.AreEqual('rep R N1;12;5;2026-03-12;true', L.Line('rep R '), 'record field');
    end;

    [Test] [HandlerFunctions('HBindOut')]
    procedure SaveAsAppliesArrayElement()
    begin
        SaveAsBind();
        Assert.AreEqual('rep A N2;13;5;2026-03-13;true', L.Line('rep A '), 'array element');
    end;

    [Test] [HandlerFunctions('HBindOut')]
    procedure SaveAsAppliesExtensionVariable()
    begin
        SaveAsBind();
        Assert.AreEqual('rep X N4;15;5;2026-03-15;true', L.Line('rep X '), 'extension variable');
    end;

    // ---- a Code control upper-cases, with any binding and decoration; its default caption is the control name

    [Test] [HandlerFunctions('HCase')] procedure CodeReportVariable() begin CodeCell(1, 'gPlain'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRecordField() begin CodeCell(2, 'rPlain'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeArrayElement() begin CodeCell(3, 'aPlain'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRequestPageVariable() begin CodeCell(4, 'sPlain'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeExtensionVariable() begin CodeCell(5, 'xPlain'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeReportVariableWithCaption() begin CodeCell(6, 'Cap'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRecordFieldWithEditable() begin CodeCell(7, 'rEditable'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeArrayElementWithToolTip() begin CodeCell(8, 'aToolTip'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRecordFieldWithExtensionTrigger() begin CodeCell(9, 'rModify'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeArrayElementWithExtensionToolTip() begin CodeCell(10, 'aModify'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeReportVariableWithOnLookup() begin CodeCell(11, 'gLookup'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRequestPageVariableWithCaption() begin CodeCell(12, 'Cap'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRequestPageVariableWithEditable() begin CodeCell(13, 'sEditable'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRequestPageVariableWithToolTip() begin CodeCell(14, 'sToolTip'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRequestPageVariableWithExtensionTrigger() begin CodeCell(15, 'sModify'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeRequestPageVariableWithOnLookup() begin CodeCell(16, 'sLookup'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeReportVariableWithVisible() begin CodeCell(17, 'gVisible'); end;
    [Test] [HandlerFunctions('HCase')] procedure CodeExtensionVariableWithToolTip() begin CodeCell(18, 'xToolTip'); end;

    // ---- a property of the table field does not act on the request page control

    [Test] [HandlerFunctions('HProp')]
    procedure FieldOptionCaptionDoesNotAct()
    begin
        PropCell(1, 'cap f01 v0 Alpha|S(Beta) ok|v Beta|A(Beta) ok|A(Dos) NE Expected = ''Dos'', Actual = ''Beta''|S(Tres) ERR [TestValidation] Validation error for Field: f01,  Message = ''Your entry of ''Tres'' is not an acceptable value for ''f01''.''|v 1|A(Gamma) NE Expected = ''Gamma'', Actual = ''1''|S(Zzz) ERR [TestValidation] Validation error for Field: f01,  Message = ''Your entry of ''Zzz'' is not an acceptable value for ''f01''.''|v 1|S(1) ok|v Beta|A(1) ok|var 1|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldMinMaxValueDoesNotAct()
    begin
        PropCell(2, 'cap f02 v0 0|S(7) ok|v 7|S(3) ok|v 3|S(12) ok|v 12|A(7) NE Expected = ''7'', Actual = ''12''|var 12|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldDecimalPlacesZeroDoesNotAct()
    begin
        PropCell(3, 'cap f03 v0 0.00|S(1.23456) ok|v 1.23|A(1.23456) ok|A(1) NE Expected = ''1.00'', Actual = ''1.23''|var 1|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldDecimalPlacesThreeDoesNotAct()
    begin
        PropCell(4, 'cap f04 v0 0.00|S(1.23456) ok|v 1.23|A(1.23456) ok|A(1.235) NE Expected = ''1.24'', Actual = ''1.23''|S(2) ok|v 2.00|A(2) NE Expected = ''2'', Actual = ''2.00''|var 2.000|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldBlankZeroDoesNotAct()
    begin
        PropCell(5, 'cap f05 v0 0|S(5) ok|v 5|S(0) ok|v 0|A(0) ok|A() NE Expected = '''', Actual = ''0''|var 0|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldNotBlankDoesNotAct()
    begin
        PropCell(6, 'cap f06 v0 |S(A) ok|v A|S() ok|v |A() ok|var |run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldTableRelationDoesNotAct()
    begin
        PropCell(7, 'cap f07 v0 |S(K1) ok|v K1|S(ZZ) ok|v ZZ|A(ZZ) ok|var ZZ|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldInitValueIsInTheRecordVariable()
    begin
        PropCell(8, 'cap f08 v0 42|S(3) ok|v 3|var 3|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FlowFieldControlReadsZeroAndTakesAValue()
    begin
        PropCell(9, 'cap f09 v0 0|S(3) ok|v 3|var 3|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure FieldCaptionIsNotTheControlCaption()
    begin
        PropCell(10, 'cap f10 v0 0|S(3) ok|v 3|var 3|run ok|');
    end;

    // ---- the same property on the control acts

    [Test] [HandlerFunctions('HProp')]
    procedure ControlOptionCaptionOnRecordFieldActs()
    begin
        PropCell(11, 'cap c01 v0 Uno|S(Beta) ERR [TestValidation] Validation error for Field: c01,  Message = ''Your entry of ''Beta'' is not an acceptable value for ''c01''.''|v 0|A(Beta) NE Expected = ''Beta'', Actual = ''0''|A(Dos) NE Expected = ''Dos'', Actual = ''0''|S(Tres) ok|v Tres|A(Gamma) NE Expected = ''Gamma'', Actual = ''Tres''|S(Zzz) ERR [TestValidation] Validation error for Field: c01,  Message = ''Your entry of ''Zzz'' is not an acceptable value for ''c01''.''|v 2|S(1) ok|v Dos|A(1) ok|var 1|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlOptionCaptionWinsOverFieldOptionCaption()
    begin
        PropCell(12, 'cap c02 v0 Ex|S(Why) ok|v Why|A(Dos) NE Expected = ''Dos'', Actual = ''Why''|S(Dos) ERR [TestValidation] Validation error for Field: c02,  Message = ''Your entry of ''Dos'' is not an acceptable value for ''c02''.''|v 1|var 1|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlCaptionOnRecordFieldActs()
    begin
        PropCell(13, 'cap Ctl Cap v0 0|S(3) ok|v 3|var 3|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlOptionCaptionOnVariableActs()
    begin
        PropCell(14, 'cap v01 v0 Uno|S(Beta) ERR [TestValidation] Validation error for Field: v01,  Message = ''Your entry of ''Beta'' is not an acceptable value for ''v01''.''|v 0|A(Beta) NE Expected = ''Beta'', Actual = ''0''|A(Dos) NE Expected = ''Dos'', Actual = ''0''|S(Tres) ok|v Tres|A(Gamma) NE Expected = ''Gamma'', Actual = ''Tres''|S(Zzz) ERR [TestValidation] Validation error for Field: v01,  Message = ''Your entry of ''Zzz'' is not an acceptable value for ''v01''.''|v 2|S(1) ok|v Dos|A(1) ok|var 1|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlMinMaxValueActs()
    begin
        PropCell(15, 'cap v02 v0 0|S(7) ok|v 7|S(3) ERR [TestValidation] Validation error for Field: v02,  Message = ''The value must be greater than or equal to 5. Value: 3.''|v 7|S(12) ERR [TestValidation] Validation error for Field: v02,  Message = ''The value must be less than or equal to 10. Value: 12.''|v 7|A(7) ok|var 7|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlDecimalPlacesZeroActs()
    begin
        PropCell(16, 'cap v03 v0 0|S(1.23456) ok|v 1|A(1.23456) ok|A(1) ok|var 1|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlDecimalPlacesThreeActs()
    begin
        PropCell(17, 'cap v04 v0 0.000|S(1.23456) ok|v 1.235|A(1.23456) ok|A(1.235) ok|S(2) ok|v 2.000|A(2) NE Expected = ''2'', Actual = ''2.000''|var 2|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlBlankZeroActs()
    begin
        PropCell(18, 'cap v05 v0 |S(5) ok|v 5|S(0) ok|v |A(0) ok|A() ok|var 0|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlNotBlankActs()
    begin
        PropCell(19, 'cap v06 v0 |S(A) ok|v A|S() ERR [TestValidation] Validation error for Field: v06,  Message = '' must be filled in. Enter a value.''|v A|A() NE Expected = '''', Actual = ''A''|var A|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlTableRelationActs()
    begin
        PropCell(20, 'cap v07 v0 |S(K1) ok|v K1|S(ZZ) ERR [TestValidation] Validation error for Field: v07,  Message = ''The LT PQ Rel does not exist. Identification fields and values: K=''ZZ''''|v K1|A(ZZ) NE Expected = ''ZZ'', Actual = ''K1''|var K1|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure ControlCaptionOnVariableActs()
    begin
        PropCell(21, 'cap Ctl Cap v0 0|S(3) ok|v 3|var 3|run ok|');
    end;

    [Test] [HandlerFunctions('HProp')]
    procedure OptionVariableReadsOrdinalAfterRefusedEntry()
    begin
        PropCell(22, 'cap v12 v0 Alpha|S(Beta) ok|v Beta|A(Beta) ok|A(Dos) NE Expected = ''Dos'', Actual = ''Beta''|S(Tres) ERR [TestValidation] Validation error for Field: v12,  Message = ''Your entry of ''Tres'' is not an acceptable value for ''v12''.''|v 1|A(Gamma) NE Expected = ''Gamma'', Actual = ''1''|S(Zzz) ERR [TestValidation] Validation error for Field: v12,  Message = ''Your entry of ''Zzz'' is not an acceptable value for ''v12''.''|v 1|S(1) ok|v Beta|A(1) ok|var 1|run ok|');
    end;

    // ---- SaveValues: the second run restores record fields and array elements like report variables

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesRestoredByStaticRunModal()
    begin
        FirstSavedRun();
        asserterror begin Report.RunModal(62223); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual(PageLines() + ReportLines() + 'r ok|', L.Get(), 'second run');
    end;

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesRestoredByNewVariable()
    var
        Rep: Report "LT PQ Saved";
    begin
        FirstSavedRun();
        asserterror begin Rep.RunModal(); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual(PageLines() + ReportLines() + 'r ok|', L.Get(), 'second run');
    end;

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesRestoredAfterProcedureCall()
    var
        Rep: Report "LT PQ Saved";
    begin
        FirstSavedRun();
        asserterror begin Rep.Touch(); Error('ok'); end;
        L.Err('r');
        asserterror begin Rep.RunModal(); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual('r ok|' + PageLines() + ReportLines() + 'r ok|', L.Get(), 'second run');
    end;

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesRestoredAfterUseRequestPageTrue()
    var
        Rep: Report "LT PQ Saved";
    begin
        FirstSavedRun();
        asserterror begin Rep.UseRequestPage(true); Error('ok'); end;
        L.Err('r');
        asserterror begin Rep.RunModal(); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual('r ok|' + PageLines() + ReportLines() + 'r ok|', L.Get(), 'second run');
    end;

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesRestoredWithUseRequestPageFalse()
    var
        Rep: Report "LT PQ Saved";
    begin
        FirstSavedRun();
        asserterror begin Rep.UseRequestPage(false); Error('ok'); end;
        L.Err('r');
        asserterror begin Rep.RunModal(); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual('r ok|' + ReportLines() + 'r ok|', L.Get(), 'second run');
    end;

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesRestoredByRunWithoutRequestPage()
    begin
        FirstSavedRun();
        asserterror begin Report.Run(62223, false); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual(ReportLines() + 'r ok|', L.Get(), 'second run');
    end;

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesNotRestoredByExecuteWithoutParameters()
    begin
        FirstSavedRun();
        asserterror begin Report.Execute(62223, ''); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual('rep G 0;;0;|rep R 0;;0;|rep A 0;;0;|rep X 0;;0;|r ok|', L.Get(), 'second run');
    end;

    [Test] [HandlerFunctions('HSaved')]
    procedure SaveValuesRestoredAfterProcedureCallWithoutRequestPage()
    var
        Rep: Report "LT PQ Saved";
    begin
        FirstSavedRun();
        asserterror begin Rep.Touch(); Error('ok'); end;
        L.Err('r');
        asserterror begin Rep.UseRequestPage(false); Error('ok'); end;
        L.Err('r');
        asserterror begin Rep.Run(); Error('ok'); end;
        L.Err('r');
        Assert.AreEqual('r ok|r ok|' + ReportLines() + 'r ok|', L.Get(), 'second run');
    end;

    // ---- helpers

    local procedure Has(Parameters: Text; Part: Text)
    begin
        Assert.IsTrue(Parameters.Contains(Part), 'missing ' + Part + ' in ' + Parameters);
    end;

    local procedure Start(Which: Integer; Mode: Integer)
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        L.Reset(Which, Mode);
    end;

    local procedure BindParameters() P: Text
    begin
        Start(0, 1);
        P := Report.RunRequestPage(62220);
    end;

    local procedure SameParameters() P: Text
    begin
        Start(0, 1);
        P := Report.RunRequestPage(62222);
    end;

    local procedure ExecuteBind()
    var
        P: Text;
    begin
        P := BindParameters();
        L.Restart();
        asserterror begin Report.Execute(62220, P); Error('ok'); end;
        L.Err('exec');
        Assert.AreEqual('exec ok', L.Line('exec '), 'Execute');
    end;

    local procedure ExecuteSame()
    var
        P: Text;
    begin
        P := SameParameters();
        L.Restart();
        asserterror begin Report.Execute(62222, P); Error('ok'); end;
        L.Err('exec');
        Assert.AreEqual('exec ok', L.Line('exec '), 'Execute');
    end;

    local procedure ReopenBind()
    var
        P: Text;
    begin
        P := BindParameters();
        L.Restart();
        P := Report.RunRequestPage(62220, P);
    end;

    local procedure SaveAsBind()
    var
        Blob: Record "LT PQ Rec" temporary;
        Os: OutStream;
        P: Text;
    begin
        Start(0, 1);
        P := Report.RunRequestPage(62221);
        L.Restart();
        Blob.Out.CreateOutStream(Os);
        asserterror begin Report.SaveAs(62221, P, ReportFormat::Xml, Os); Error('ok'); end;
        L.Err('saveas');
        Assert.AreEqual('saveas ok', L.Line('saveas '), 'SaveAs');
    end;

    local procedure CodeCell(Which: Integer; Caption: Text)
    begin
        Start(Which, 0);
        asserterror begin Report.RunModal(62224); Error('ok'); end;
        L.Err('run');
        Assert.AreEqual(
            'v0 ABC / ' + Caption + '|a1 NE Expected = ''abc'', Actual = ''ABC''|set ok|v ABC|a2 NE Expected = ''abc'', Actual = ''ABC''|var ABC|run ok|',
            L.Get(), 'Code control');
    end;

    local procedure PropCell(Which: Integer; Expected: Text)
    var
        Rel: Record "LT PQ Rel";
    begin
        Start(Which, 0);
        Rel.DeleteAll();
        Rel.K := 'K1';
        Rel.Insert();
        Commit();
        asserterror begin Report.RunModal(62225); Error('ok'); end;
        L.Err('run');
        Assert.AreEqual(Expected, L.Get(), 'property cell');
    end;

    local procedure FirstSavedRun()
    begin
        Start(0, 1);
        Report.RunModal(62223);
        L.Restart();
    end;

    // what the second request page shows, then its OnQueryClosePage
    local procedure PageLines(): Text
    begin
        exit('val G 11;N0;Beta;10:00:00 AM|val R 12;N1;Beta;11:00:00 AM|val A 13;N2;Beta;12:00:00 PM|val S 14;N3;Beta;1:00:00 PM|val X 15;N4;Beta;2:00:00 PM|qc 14;N3;5;13:00:00|');
    end;

    local procedure ReportLines(): Text
    begin
        exit('rep G 11;N0;5;10:00:00|rep R 12;N1;5;11:00:00|rep A 13;N2;5;12:00:00|rep X 15;N4;5;14:00:00|');
    end;

    // ---- handlers

    [RequestPageHandler]
    procedure HBind(var P: TestRequestPage "LT PQ Bind")
    begin
        if L.Mode() = 1 then begin
            P.nGCd.SetValue('N0'); P.nGNu.SetValue(11); P.nGEn.SetValue('Beta'); P.nGDa.SetValue(20260311D); P.nGBo.SetValue(true);
            P.nRCd.SetValue('N1'); P.nRNu.SetValue(12); P.nREn.SetValue('Beta'); P.nRDa.SetValue(20260312D); P.nRBo.SetValue(true);
            P.nACd.SetValue('N2'); P.nANu.SetValue(13); P.nAEn.SetValue('Beta'); P.nADa.SetValue(20260313D); P.nABo.SetValue(true);
            P.nSCd.SetValue('N3'); P.nSNu.SetValue(14); P.nSEn.SetValue('Beta'); P.nSDa.SetValue(20260314D); P.nSBo.SetValue(true);
            P.nXCd.SetValue('N4'); P.nXNu.SetValue(15); P.nXEn.SetValue('Beta'); P.nXDa.SetValue(20260315D); P.nXBo.SetValue(true);
        end;
        L.Add('val G ' + P.nGCd.Value() + ';' + P.nGNu.Value() + ';' + P.nGEn.Value() + ';' + P.nGDa.Value() + ';' + P.nGBo.Value());
        L.Add('val R ' + P.nRCd.Value() + ';' + P.nRNu.Value() + ';' + P.nREn.Value() + ';' + P.nRDa.Value() + ';' + P.nRBo.Value());
        L.Add('val A ' + P.nACd.Value() + ';' + P.nANu.Value() + ';' + P.nAEn.Value() + ';' + P.nADa.Value() + ';' + P.nABo.Value());
        L.Add('val S ' + P.nSCd.Value() + ';' + P.nSNu.Value() + ';' + P.nSEn.Value() + ';' + P.nSDa.Value() + ';' + P.nSBo.Value());
        L.Add('val X ' + P.nXCd.Value() + ';' + P.nXNu.Value() + ';' + P.nXEn.Value() + ';' + P.nXDa.Value() + ';' + P.nXBo.Value());
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HBindOut(var P: TestRequestPage "LT PQ Bind Out")
    begin
        P.nGCd.SetValue('N0'); P.nGNu.SetValue(11); P.nGEn.SetValue('Beta'); P.nGDa.SetValue(20260311D); P.nGBo.SetValue(true);
        P.nRCd.SetValue('N1'); P.nRNu.SetValue(12); P.nREn.SetValue('Beta'); P.nRDa.SetValue(20260312D); P.nRBo.SetValue(true);
        P.nACd.SetValue('N2'); P.nANu.SetValue(13); P.nAEn.SetValue('Beta'); P.nADa.SetValue(20260313D); P.nABo.SetValue(true);
        P.nXCd.SetValue('N4'); P.nXNu.SetValue(15); P.nXEn.SetValue('Beta'); P.nXDa.SetValue(20260315D); P.nXBo.SetValue(true);
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HSame(var P: TestRequestPage "LT PQ Same")
    begin
        P."Cd".SetValue('N1'); P."En".SetValue('Beta');
        P.aCd.SetValue('N2'); P.aEn.SetValue('Beta');
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HSaved(var P: TestRequestPage "LT PQ Saved")
    begin
        if L.Mode() = 1 then begin
            P.nGNu.SetValue(11); P.nGCd.SetValue('N0'); P.nGEn.SetValue('Beta'); P.nGTi.SetValue(100000T);
            P.nRNu.SetValue(12); P.nRCd.SetValue('N1'); P.nREn.SetValue('Beta'); P.nRTi.SetValue(110000T);
            P.nANu.SetValue(13); P.nACd.SetValue('N2'); P.nAEn.SetValue('Beta'); P.nATi.SetValue(120000T);
            P.nSNu.SetValue(14); P.nSCd.SetValue('N3'); P.nSEn.SetValue('Beta'); P.nSTi.SetValue(130000T);
            P.nXNu.SetValue(15); P.nXCd.SetValue('N4'); P.nXEn.SetValue('Beta'); P.nXTi.SetValue(140000T);
        end;
        L.Add('val G ' + P.nGNu.Value() + ';' + P.nGCd.Value() + ';' + P.nGEn.Value() + ';' + P.nGTi.Value());
        L.Add('val R ' + P.nRNu.Value() + ';' + P.nRCd.Value() + ';' + P.nREn.Value() + ';' + P.nRTi.Value());
        L.Add('val A ' + P.nANu.Value() + ';' + P.nACd.Value() + ';' + P.nAEn.Value() + ';' + P.nATi.Value());
        L.Add('val S ' + P.nSNu.Value() + ';' + P.nSCd.Value() + ';' + P.nSEn.Value() + ';' + P.nSTi.Value());
        L.Add('val X ' + P.nXNu.Value() + ';' + P.nXCd.Value() + ';' + P.nXEn.Value() + ';' + P.nXTi.Value());
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HCase(var P: TestRequestPage "LT PQ Case")
    begin
        case L.Which() of
            1:
                begin
                    L.Add('v0 ' + P.gPlain.Value() + ' / ' + P.gPlain.Caption());
                    asserterror begin P.gPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.gPlain.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.gPlain.Value());
                    asserterror begin P.gPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            2:
                begin
                    L.Add('v0 ' + P.rPlain.Value() + ' / ' + P.rPlain.Caption());
                    asserterror begin P.rPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.rPlain.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.rPlain.Value());
                    asserterror begin P.rPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            3:
                begin
                    L.Add('v0 ' + P.aPlain.Value() + ' / ' + P.aPlain.Caption());
                    asserterror begin P.aPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.aPlain.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.aPlain.Value());
                    asserterror begin P.aPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            4:
                begin
                    L.Add('v0 ' + P.sPlain.Value() + ' / ' + P.sPlain.Caption());
                    asserterror begin P.sPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.sPlain.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.sPlain.Value());
                    asserterror begin P.sPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            5:
                begin
                    L.Add('v0 ' + P.xPlain.Value() + ' / ' + P.xPlain.Caption());
                    asserterror begin P.xPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.xPlain.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.xPlain.Value());
                    asserterror begin P.xPlain.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            6:
                begin
                    L.Add('v0 ' + P.gCaption.Value() + ' / ' + P.gCaption.Caption());
                    asserterror begin P.gCaption.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.gCaption.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.gCaption.Value());
                    asserterror begin P.gCaption.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            7:
                begin
                    L.Add('v0 ' + P.rEditable.Value() + ' / ' + P.rEditable.Caption());
                    asserterror begin P.rEditable.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.rEditable.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.rEditable.Value());
                    asserterror begin P.rEditable.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            8:
                begin
                    L.Add('v0 ' + P.aToolTip.Value() + ' / ' + P.aToolTip.Caption());
                    asserterror begin P.aToolTip.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.aToolTip.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.aToolTip.Value());
                    asserterror begin P.aToolTip.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            9:
                begin
                    L.Add('v0 ' + P.rModify.Value() + ' / ' + P.rModify.Caption());
                    asserterror begin P.rModify.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.rModify.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.rModify.Value());
                    asserterror begin P.rModify.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            10:
                begin
                    L.Add('v0 ' + P.aModify.Value() + ' / ' + P.aModify.Caption());
                    asserterror begin P.aModify.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.aModify.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.aModify.Value());
                    asserterror begin P.aModify.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            11:
                begin
                    L.Add('v0 ' + P.gLookup.Value() + ' / ' + P.gLookup.Caption());
                    asserterror begin P.gLookup.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.gLookup.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.gLookup.Value());
                    asserterror begin P.gLookup.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            12:
                begin
                    L.Add('v0 ' + P.sCaption.Value() + ' / ' + P.sCaption.Caption());
                    asserterror begin P.sCaption.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.sCaption.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.sCaption.Value());
                    asserterror begin P.sCaption.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            13:
                begin
                    L.Add('v0 ' + P.sEditable.Value() + ' / ' + P.sEditable.Caption());
                    asserterror begin P.sEditable.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.sEditable.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.sEditable.Value());
                    asserterror begin P.sEditable.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            14:
                begin
                    L.Add('v0 ' + P.sToolTip.Value() + ' / ' + P.sToolTip.Caption());
                    asserterror begin P.sToolTip.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.sToolTip.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.sToolTip.Value());
                    asserterror begin P.sToolTip.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            15:
                begin
                    L.Add('v0 ' + P.sModify.Value() + ' / ' + P.sModify.Caption());
                    asserterror begin P.sModify.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.sModify.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.sModify.Value());
                    asserterror begin P.sModify.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            16:
                begin
                    L.Add('v0 ' + P.sLookup.Value() + ' / ' + P.sLookup.Caption());
                    asserterror begin P.sLookup.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.sLookup.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.sLookup.Value());
                    asserterror begin P.sLookup.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            17:
                begin
                    L.Add('v0 ' + P.gVisible.Value() + ' / ' + P.gVisible.Caption());
                    asserterror begin P.gVisible.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.gVisible.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.gVisible.Value());
                    asserterror begin P.gVisible.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
            18:
                begin
                    L.Add('v0 ' + P.xToolTip.Value() + ' / ' + P.xToolTip.Caption());
                    asserterror begin P.xToolTip.AssertEquals('abc'); Error('ok'); end; L.Err('a1');
                    asserterror begin P.xToolTip.SetValue('abc'); Error('ok'); end; L.Err('set');
                    L.Add('v ' + P.xToolTip.Value());
                    asserterror begin P.xToolTip.AssertEquals('abc'); Error('ok'); end; L.Err('a2');
                end;
        end;
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HProp(var P: TestRequestPage "LT PQ Props")
    begin
        case L.Which() of
            1:
                begin
                    L.Add('cap ' + P.f01.Caption() + ' v0 ' + P.f01.Value());
                    asserterror begin P.f01.SetValue('Beta'); Error('ok'); end; L.Err('S(Beta)'); L.Add('v ' + P.f01.Value());
                    asserterror begin P.f01.AssertEquals('Beta'); Error('ok'); end; L.Err('A(Beta)');
                    asserterror begin P.f01.AssertEquals('Dos'); Error('ok'); end; L.Err('A(Dos)');
                    asserterror begin P.f01.SetValue('Tres'); Error('ok'); end; L.Err('S(Tres)'); L.Add('v ' + P.f01.Value());
                    asserterror begin P.f01.AssertEquals('Gamma'); Error('ok'); end; L.Err('A(Gamma)');
                    asserterror begin P.f01.SetValue('Zzz'); Error('ok'); end; L.Err('S(Zzz)'); L.Add('v ' + P.f01.Value());
                    asserterror begin P.f01.SetValue(1); Error('ok'); end; L.Err('S(1)'); L.Add('v ' + P.f01.Value());
                    asserterror begin P.f01.AssertEquals(1); Error('ok'); end; L.Err('A(1)');
                end;
            2:
                begin
                    L.Add('cap ' + P.f02.Caption() + ' v0 ' + P.f02.Value());
                    asserterror begin P.f02.SetValue(7); Error('ok'); end; L.Err('S(7)'); L.Add('v ' + P.f02.Value());
                    asserterror begin P.f02.SetValue(3); Error('ok'); end; L.Err('S(3)'); L.Add('v ' + P.f02.Value());
                    asserterror begin P.f02.SetValue(12); Error('ok'); end; L.Err('S(12)'); L.Add('v ' + P.f02.Value());
                    asserterror begin P.f02.AssertEquals(7); Error('ok'); end; L.Err('A(7)');
                end;
            3:
                begin
                    L.Add('cap ' + P.f03.Caption() + ' v0 ' + P.f03.Value());
                    asserterror begin P.f03.SetValue(1.23456); Error('ok'); end; L.Err('S(1.23456)'); L.Add('v ' + P.f03.Value());
                    asserterror begin P.f03.AssertEquals(1.23456); Error('ok'); end; L.Err('A(1.23456)');
                    asserterror begin P.f03.AssertEquals(1); Error('ok'); end; L.Err('A(1)');
                end;
            4:
                begin
                    L.Add('cap ' + P.f04.Caption() + ' v0 ' + P.f04.Value());
                    asserterror begin P.f04.SetValue(1.23456); Error('ok'); end; L.Err('S(1.23456)'); L.Add('v ' + P.f04.Value());
                    asserterror begin P.f04.AssertEquals(1.23456); Error('ok'); end; L.Err('A(1.23456)');
                    asserterror begin P.f04.AssertEquals(1.235); Error('ok'); end; L.Err('A(1.235)');
                    asserterror begin P.f04.SetValue(2); Error('ok'); end; L.Err('S(2)'); L.Add('v ' + P.f04.Value());
                    asserterror begin P.f04.AssertEquals('2'); Error('ok'); end; L.Err('A(2)');
                end;
            5:
                begin
                    L.Add('cap ' + P.f05.Caption() + ' v0 ' + P.f05.Value());
                    asserterror begin P.f05.SetValue(5); Error('ok'); end; L.Err('S(5)'); L.Add('v ' + P.f05.Value());
                    asserterror begin P.f05.SetValue(0); Error('ok'); end; L.Err('S(0)'); L.Add('v ' + P.f05.Value());
                    asserterror begin P.f05.AssertEquals(0); Error('ok'); end; L.Err('A(0)');
                    asserterror begin P.f05.AssertEquals(''); Error('ok'); end; L.Err('A()');
                end;
            6:
                begin
                    L.Add('cap ' + P.f06.Caption() + ' v0 ' + P.f06.Value());
                    asserterror begin P.f06.SetValue('A'); Error('ok'); end; L.Err('S(A)'); L.Add('v ' + P.f06.Value());
                    asserterror begin P.f06.SetValue(''); Error('ok'); end; L.Err('S()'); L.Add('v ' + P.f06.Value());
                    asserterror begin P.f06.AssertEquals(''); Error('ok'); end; L.Err('A()');
                end;
            7:
                begin
                    L.Add('cap ' + P.f07.Caption() + ' v0 ' + P.f07.Value());
                    asserterror begin P.f07.SetValue('K1'); Error('ok'); end; L.Err('S(K1)'); L.Add('v ' + P.f07.Value());
                    asserterror begin P.f07.SetValue('ZZ'); Error('ok'); end; L.Err('S(ZZ)'); L.Add('v ' + P.f07.Value());
                    asserterror begin P.f07.AssertEquals('ZZ'); Error('ok'); end; L.Err('A(ZZ)');
                end;
            8:
                begin
                    L.Add('cap ' + P.f08.Caption() + ' v0 ' + P.f08.Value());
                    asserterror begin P.f08.SetValue(3); Error('ok'); end; L.Err('S(3)'); L.Add('v ' + P.f08.Value());
                end;
            9:
                begin
                    L.Add('cap ' + P.f09.Caption() + ' v0 ' + P.f09.Value());
                    asserterror begin P.f09.SetValue(3); Error('ok'); end; L.Err('S(3)'); L.Add('v ' + P.f09.Value());
                end;
            10:
                begin
                    L.Add('cap ' + P.f10.Caption() + ' v0 ' + P.f10.Value());
                    asserterror begin P.f10.SetValue(3); Error('ok'); end; L.Err('S(3)'); L.Add('v ' + P.f10.Value());
                end;
            11:
                begin
                    L.Add('cap ' + P.c01.Caption() + ' v0 ' + P.c01.Value());
                    asserterror begin P.c01.SetValue('Beta'); Error('ok'); end; L.Err('S(Beta)'); L.Add('v ' + P.c01.Value());
                    asserterror begin P.c01.AssertEquals('Beta'); Error('ok'); end; L.Err('A(Beta)');
                    asserterror begin P.c01.AssertEquals('Dos'); Error('ok'); end; L.Err('A(Dos)');
                    asserterror begin P.c01.SetValue('Tres'); Error('ok'); end; L.Err('S(Tres)'); L.Add('v ' + P.c01.Value());
                    asserterror begin P.c01.AssertEquals('Gamma'); Error('ok'); end; L.Err('A(Gamma)');
                    asserterror begin P.c01.SetValue('Zzz'); Error('ok'); end; L.Err('S(Zzz)'); L.Add('v ' + P.c01.Value());
                    asserterror begin P.c01.SetValue(1); Error('ok'); end; L.Err('S(1)'); L.Add('v ' + P.c01.Value());
                    asserterror begin P.c01.AssertEquals(1); Error('ok'); end; L.Err('A(1)');
                end;
            12:
                begin
                    L.Add('cap ' + P.c02.Caption() + ' v0 ' + P.c02.Value());
                    asserterror begin P.c02.SetValue('Why'); Error('ok'); end; L.Err('S(Why)'); L.Add('v ' + P.c02.Value());
                    asserterror begin P.c02.AssertEquals('Dos'); Error('ok'); end; L.Err('A(Dos)');
                    asserterror begin P.c02.SetValue('Dos'); Error('ok'); end; L.Err('S(Dos)'); L.Add('v ' + P.c02.Value());
                end;
            13:
                begin
                    L.Add('cap ' + P.c10.Caption() + ' v0 ' + P.c10.Value());
                    asserterror begin P.c10.SetValue(3); Error('ok'); end; L.Err('S(3)'); L.Add('v ' + P.c10.Value());
                end;
            14:
                begin
                    L.Add('cap ' + P.v01.Caption() + ' v0 ' + P.v01.Value());
                    asserterror begin P.v01.SetValue('Beta'); Error('ok'); end; L.Err('S(Beta)'); L.Add('v ' + P.v01.Value());
                    asserterror begin P.v01.AssertEquals('Beta'); Error('ok'); end; L.Err('A(Beta)');
                    asserterror begin P.v01.AssertEquals('Dos'); Error('ok'); end; L.Err('A(Dos)');
                    asserterror begin P.v01.SetValue('Tres'); Error('ok'); end; L.Err('S(Tres)'); L.Add('v ' + P.v01.Value());
                    asserterror begin P.v01.AssertEquals('Gamma'); Error('ok'); end; L.Err('A(Gamma)');
                    asserterror begin P.v01.SetValue('Zzz'); Error('ok'); end; L.Err('S(Zzz)'); L.Add('v ' + P.v01.Value());
                    asserterror begin P.v01.SetValue(1); Error('ok'); end; L.Err('S(1)'); L.Add('v ' + P.v01.Value());
                    asserterror begin P.v01.AssertEquals(1); Error('ok'); end; L.Err('A(1)');
                end;
            15:
                begin
                    L.Add('cap ' + P.v02.Caption() + ' v0 ' + P.v02.Value());
                    asserterror begin P.v02.SetValue(7); Error('ok'); end; L.Err('S(7)'); L.Add('v ' + P.v02.Value());
                    asserterror begin P.v02.SetValue(3); Error('ok'); end; L.Err('S(3)'); L.Add('v ' + P.v02.Value());
                    asserterror begin P.v02.SetValue(12); Error('ok'); end; L.Err('S(12)'); L.Add('v ' + P.v02.Value());
                    asserterror begin P.v02.AssertEquals(7); Error('ok'); end; L.Err('A(7)');
                end;
            16:
                begin
                    L.Add('cap ' + P.v03.Caption() + ' v0 ' + P.v03.Value());
                    asserterror begin P.v03.SetValue(1.23456); Error('ok'); end; L.Err('S(1.23456)'); L.Add('v ' + P.v03.Value());
                    asserterror begin P.v03.AssertEquals(1.23456); Error('ok'); end; L.Err('A(1.23456)');
                    asserterror begin P.v03.AssertEquals(1); Error('ok'); end; L.Err('A(1)');
                end;
            17:
                begin
                    L.Add('cap ' + P.v04.Caption() + ' v0 ' + P.v04.Value());
                    asserterror begin P.v04.SetValue(1.23456); Error('ok'); end; L.Err('S(1.23456)'); L.Add('v ' + P.v04.Value());
                    asserterror begin P.v04.AssertEquals(1.23456); Error('ok'); end; L.Err('A(1.23456)');
                    asserterror begin P.v04.AssertEquals(1.235); Error('ok'); end; L.Err('A(1.235)');
                    asserterror begin P.v04.SetValue(2); Error('ok'); end; L.Err('S(2)'); L.Add('v ' + P.v04.Value());
                    asserterror begin P.v04.AssertEquals('2'); Error('ok'); end; L.Err('A(2)');
                end;
            18:
                begin
                    L.Add('cap ' + P.v05.Caption() + ' v0 ' + P.v05.Value());
                    asserterror begin P.v05.SetValue(5); Error('ok'); end; L.Err('S(5)'); L.Add('v ' + P.v05.Value());
                    asserterror begin P.v05.SetValue(0); Error('ok'); end; L.Err('S(0)'); L.Add('v ' + P.v05.Value());
                    asserterror begin P.v05.AssertEquals(0); Error('ok'); end; L.Err('A(0)');
                    asserterror begin P.v05.AssertEquals(''); Error('ok'); end; L.Err('A()');
                end;
            19:
                begin
                    L.Add('cap ' + P.v06.Caption() + ' v0 ' + P.v06.Value());
                    asserterror begin P.v06.SetValue('A'); Error('ok'); end; L.Err('S(A)'); L.Add('v ' + P.v06.Value());
                    asserterror begin P.v06.SetValue(''); Error('ok'); end; L.Err('S()'); L.Add('v ' + P.v06.Value());
                    asserterror begin P.v06.AssertEquals(''); Error('ok'); end; L.Err('A()');
                end;
            20:
                begin
                    L.Add('cap ' + P.v07.Caption() + ' v0 ' + P.v07.Value());
                    asserterror begin P.v07.SetValue('K1'); Error('ok'); end; L.Err('S(K1)'); L.Add('v ' + P.v07.Value());
                    asserterror begin P.v07.SetValue('ZZ'); Error('ok'); end; L.Err('S(ZZ)'); L.Add('v ' + P.v07.Value());
                    asserterror begin P.v07.AssertEquals('ZZ'); Error('ok'); end; L.Err('A(ZZ)');
                end;
            21:
                begin
                    L.Add('cap ' + P.v10.Caption() + ' v0 ' + P.v10.Value());
                    asserterror begin P.v10.SetValue(3); Error('ok'); end; L.Err('S(3)'); L.Add('v ' + P.v10.Value());
                end;
            22:
                begin
                    L.Add('cap ' + P.v12.Caption() + ' v0 ' + P.v12.Value());
                    asserterror begin P.v12.SetValue('Beta'); Error('ok'); end; L.Err('S(Beta)'); L.Add('v ' + P.v12.Value());
                    asserterror begin P.v12.AssertEquals('Beta'); Error('ok'); end; L.Err('A(Beta)');
                    asserterror begin P.v12.AssertEquals('Dos'); Error('ok'); end; L.Err('A(Dos)');
                    asserterror begin P.v12.SetValue('Tres'); Error('ok'); end; L.Err('S(Tres)'); L.Add('v ' + P.v12.Value());
                    asserterror begin P.v12.AssertEquals('Gamma'); Error('ok'); end; L.Err('A(Gamma)');
                    asserterror begin P.v12.SetValue('Zzz'); Error('ok'); end; L.Err('S(Zzz)'); L.Add('v ' + P.v12.Value());
                    asserterror begin P.v12.SetValue(1); Error('ok'); end; L.Err('S(1)'); L.Add('v ' + P.v12.Value());
                    asserterror begin P.v12.AssertEquals(1); Error('ok'); end; L.Err('A(1)');
                end;
        end;
        P.OK().Invoke();
    end;
}
