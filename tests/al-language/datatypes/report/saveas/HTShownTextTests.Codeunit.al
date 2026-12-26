// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testpages
// Scope: in-scope
// Fixtures used: HtShownFixtures.al; "HT Row" and "HT Word Rpt" of HtFixtures.al for the rendered body; "HT Static Rpt" of HtStaticFixtures.al for a longer one
// What the value of a test page field is for a rendered report body and for a text with line breaks, by control property,
// value source, page type and reader. A text is nine texts with CR (13) and LF (10) in them; each observed string has one
// letter per text: u = the text itself, s = each run of CR and LF as one space, t = that with the outer spaces trimmed,
// e = empty, b = ten bullets.
// BC versions: 27 - 29

codeunit 85702 "HT Shown Text Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Held: Codeunit "HT Shown Text";
        Letters: Dictionary of [Text, Text];
        RequestMode: Text;

    // A plain and a MultiLine control give a rendered body unchanged; HideValue empties it.
    [Test]
    procedure ShownBody_ControlProperties_Unchanged()
    var
        Observer: Codeunit "Probe Observer";
        BodyPage: TestPage "HT Shown Card";
    begin
        Clear(Letters);
        Held.SetText(RenderBody(2));
        BodyPage.OpenView();
        Put('PBare', BodyPage.PBare.Value());
        Put('PAbTxt', BodyPage.PAbTxt.Value());
        Put('PAssistY', BodyPage.PAssistY.Value());
        Put('PAssistN', BodyPage.PAssistN.Value());
        Put('PCapt', BodyPage.PCapt.Value());
        Put('PCapCls', BodyPage.PCapCls.Value());
        Put('PColSp', BodyPage.PColSp.Value());
        Put('PRowSp', BodyPage.PRowSp.Value());
        Put('PDescr', BodyPage.PDescr.Value());
        Put('PDrillY', BodyPage.PDrillY.Value());
        Put('PDrillN', BodyPage.PDrillN.Value());
        Put('PEditN', BodyPage.PEditN.Value());
        Put('PEditY', BodyPage.PEditY.Value());
        Put('PEditXN', BodyPage.PEditXN.Value());
        Put('PEditXY', BodyPage.PEditXY.Value());
        Put('PEnabN', BodyPage.PEnabN.Value());
        Put('PEnabY', BodyPage.PEnabY.Value());
        Put('PEnabXN', BodyPage.PEnabXN.Value());
        Put('PHideN', BodyPage.PHideN.Value());
        Put('PHideXN', BodyPage.PHideXN.Value());
        Put('PImpP', BodyPage.PImpP.Value());
        Put('PImpA', BodyPage.PImpA.Value());
        Put('PImpS', BodyPage.PImpS.Value());
        Put('PInstr', BodyPage.PInstr.Value());
        Put('PLookY', BodyPage.PLookY.Value());
        Put('PLookN', BodyPage.PLookN.Value());
        Put('PMultiN', BodyPage.PMultiN.Value());
        Put('PNotBl', BodyPage.PNotBl.Value());
        Put('PQuickN', BodyPage.PQuickN.Value());
        Put('PNoCap', BodyPage.PNoCap.Value());
        Put('PMand', BodyPage.PMand.Value());
        Put('PTip', BodyPage.PTip.Value());
        Put('PVisY', BodyPage.PVisY.Value());
        Put('PVisXY', BodyPage.PVisXY.Value());
        Put('PVisXN', BodyPage.PVisXN.Value());
        Put('PXNone', BodyPage.PXNone.Value());
        Put('PXUrl', BodyPage.PXUrl.Value());
        Put('PXMail', BodyPage.PXMail.Value());
        Put('MBare', BodyPage.MBare.Value());
        Put('MEditN', BodyPage.MEditN.Value());
        Put('MEnabN', BodyPage.MEnabN.Value());
        Put('MImpA', BodyPage.MImpA.Value());
        Put('MNoCap', BodyPage.MNoCap.Value());
        Put('MXNone', BodyPage.MXNone.Value());
        Put('MXUrl', BodyPage.MXUrl.Value());
        Put('MXMail', BodyPage.MXMail.Value());
        Put('MXRich', BodyPage.MXRich.Value());
        Put('PHideY', BodyPage.PHideY.Value());
        Put('MHideY', BodyPage.MHideY.Value());
        BodyPage.Close();
        Check(Observer, 'PBare', 'u');
        Check(Observer, 'PAbTxt', 'u');
        Check(Observer, 'PAssistY', 'u');
        Check(Observer, 'PAssistN', 'u');
        Check(Observer, 'PCapt', 'u');
        Check(Observer, 'PCapCls', 'u');
        Check(Observer, 'PColSp', 'u');
        Check(Observer, 'PRowSp', 'u');
        Check(Observer, 'PDescr', 'u');
        Check(Observer, 'PDrillY', 'u');
        Check(Observer, 'PDrillN', 'u');
        Check(Observer, 'PEditN', 'u');
        Check(Observer, 'PEditY', 'u');
        Check(Observer, 'PEditXN', 'u');
        Check(Observer, 'PEditXY', 'u');
        Check(Observer, 'PEnabN', 'u');
        Check(Observer, 'PEnabY', 'u');
        Check(Observer, 'PEnabXN', 'u');
        Check(Observer, 'PHideN', 'u');
        Check(Observer, 'PHideXN', 'u');
        Check(Observer, 'PImpP', 'u');
        Check(Observer, 'PImpA', 'u');
        Check(Observer, 'PImpS', 'u');
        Check(Observer, 'PInstr', 'u');
        Check(Observer, 'PLookY', 'u');
        Check(Observer, 'PLookN', 'u');
        Check(Observer, 'PMultiN', 'u');
        Check(Observer, 'PNotBl', 'u');
        Check(Observer, 'PQuickN', 'u');
        Check(Observer, 'PNoCap', 'u');
        Check(Observer, 'PMand', 'u');
        Check(Observer, 'PTip', 'u');
        Check(Observer, 'PVisY', 'u');
        Check(Observer, 'PVisXY', 'u');
        Check(Observer, 'PVisXN', 'u');
        Check(Observer, 'PXNone', 'u');
        Check(Observer, 'PXUrl', 'u');
        Check(Observer, 'PXMail', 'u');
        Check(Observer, 'MBare', 'u');
        Check(Observer, 'MEditN', 'u');
        Check(Observer, 'MEnabN', 'u');
        Check(Observer, 'MImpA', 'u');
        Check(Observer, 'MNoCap', 'u');
        Check(Observer, 'MXNone', 'u');
        Check(Observer, 'MXUrl', 'u');
        Check(Observer, 'MXMail', 'u');
        Check(Observer, 'MXRich', 'u');
        Check(Observer, 'PHideY', 'e');
        Check(Observer, 'MHideY', 'e');
        Observer.Verify();
    end;

    // Style, StyleExpr, Width, ExtendedDatatype = PhoneNo and an OnValidate trigger leave a rendered body unchanged.
    [Test]
    procedure ShownBody_StyleWidthPhoneNo_Unchanged()
    var
        Observer: Codeunit "Probe Observer";
        BodyPage: TestPage "HT Shown Card";
    begin
        Clear(Letters);
        Held.SetText(RenderBody(2));
        BodyPage.OpenView();
        Put('PStyS', BodyPage.PStyS.Value());
        Put('PStyA', BodyPage.PStyA.Value());
        Put('PStyXF', BodyPage.PStyXF.Value());
        Put('PStyV', BodyPage.PStyV.Value());
        Put('PWid', BodyPage.PWid.Value());
        Put('PWid1', BodyPage.PWid1.Value());
        Put('PXPhone', BodyPage.PXPhone.Value());
        Put('POnVal', BodyPage.POnVal.Value());
        Put('MStyS', BodyPage.MStyS.Value());
        Put('MStyV', BodyPage.MStyV.Value());
        Put('MWid', BodyPage.MWid.Value());
        BodyPage.Close();
        Check(Observer, 'PStyS', 'u');
        Check(Observer, 'PStyA', 'u');
        Check(Observer, 'PStyXF', 'u');
        Check(Observer, 'PStyV', 'u');
        Check(Observer, 'PWid', 'u');
        Check(Observer, 'PWid1', 'u');
        Check(Observer, 'PXPhone', 'u');
        Check(Observer, 'POnVal', 'u');
        Check(Observer, 'MStyS', 'u');
        Check(Observer, 'MStyV', 'u');
        Check(Observer, 'MWid', 'u');
        Observer.Verify();
    end;

    // A rendered body after a text and CR LF: a plain control shows the break as one space, a MultiLine control keeps it.
    [Test]
    procedure ShownBody_AfterALineBreak()
    var
        Observer: Codeunit "Probe Observer";
        BodyPage: TestPage "HT Shown Card";
    begin
        Clear(Letters);
        Held.SetText('ABC' + Ch(13) + Ch(10) + RenderBody(2));
        BodyPage.OpenView();
        Put('PBare', BodyPage.PBare.Value());
        Put('PAbTxt', BodyPage.PAbTxt.Value());
        Put('PAssistY', BodyPage.PAssistY.Value());
        Put('PAssistN', BodyPage.PAssistN.Value());
        Put('PCapt', BodyPage.PCapt.Value());
        Put('PCapCls', BodyPage.PCapCls.Value());
        Put('PColSp', BodyPage.PColSp.Value());
        Put('PRowSp', BodyPage.PRowSp.Value());
        Put('PDescr', BodyPage.PDescr.Value());
        Put('PDrillY', BodyPage.PDrillY.Value());
        Put('PDrillN', BodyPage.PDrillN.Value());
        Put('PEditN', BodyPage.PEditN.Value());
        Put('PEditY', BodyPage.PEditY.Value());
        Put('PEditXN', BodyPage.PEditXN.Value());
        Put('PEditXY', BodyPage.PEditXY.Value());
        Put('PEnabN', BodyPage.PEnabN.Value());
        Put('PEnabY', BodyPage.PEnabY.Value());
        Put('PEnabXN', BodyPage.PEnabXN.Value());
        Put('PHideN', BodyPage.PHideN.Value());
        Put('PHideXN', BodyPage.PHideXN.Value());
        Put('PImpP', BodyPage.PImpP.Value());
        Put('PImpA', BodyPage.PImpA.Value());
        Put('PImpS', BodyPage.PImpS.Value());
        Put('PInstr', BodyPage.PInstr.Value());
        Put('PLookY', BodyPage.PLookY.Value());
        Put('PLookN', BodyPage.PLookN.Value());
        Put('PMultiN', BodyPage.PMultiN.Value());
        Put('PNotBl', BodyPage.PNotBl.Value());
        Put('PQuickN', BodyPage.PQuickN.Value());
        Put('PNoCap', BodyPage.PNoCap.Value());
        Put('PMand', BodyPage.PMand.Value());
        Put('PTip', BodyPage.PTip.Value());
        Put('PVisY', BodyPage.PVisY.Value());
        Put('PVisXY', BodyPage.PVisXY.Value());
        Put('PVisXN', BodyPage.PVisXN.Value());
        Put('PXNone', BodyPage.PXNone.Value());
        Put('PXUrl', BodyPage.PXUrl.Value());
        Put('PXMail', BodyPage.PXMail.Value());
        Put('PStyS', BodyPage.PStyS.Value());
        Put('PStyA', BodyPage.PStyA.Value());
        Put('PStyXF', BodyPage.PStyXF.Value());
        Put('PStyV', BodyPage.PStyV.Value());
        Put('PWid', BodyPage.PWid.Value());
        Put('PWid1', BodyPage.PWid1.Value());
        Put('PXPhone', BodyPage.PXPhone.Value());
        Put('POnVal', BodyPage.POnVal.Value());
        Put('MBare', BodyPage.MBare.Value());
        Put('MEditN', BodyPage.MEditN.Value());
        Put('MEnabN', BodyPage.MEnabN.Value());
        Put('MImpA', BodyPage.MImpA.Value());
        Put('MNoCap', BodyPage.MNoCap.Value());
        Put('MXNone', BodyPage.MXNone.Value());
        Put('MXUrl', BodyPage.MXUrl.Value());
        Put('MXMail', BodyPage.MXMail.Value());
        Put('MXRich', BodyPage.MXRich.Value());
        Put('MStyS', BodyPage.MStyS.Value());
        Put('MStyV', BodyPage.MStyV.Value());
        Put('MWid', BodyPage.MWid.Value());
        Put('PXMask', BodyPage.PXMask.Value());
        Put('MXMask', BodyPage.MXMask.Value());
        Put('PHideY', BodyPage.PHideY.Value());
        Put('MHideY', BodyPage.MHideY.Value());
        BodyPage.Close();
        Check(Observer, 'PBare', 's');
        Check(Observer, 'PAbTxt', 's');
        Check(Observer, 'PAssistY', 's');
        Check(Observer, 'PAssistN', 's');
        Check(Observer, 'PCapt', 's');
        Check(Observer, 'PCapCls', 's');
        Check(Observer, 'PColSp', 's');
        Check(Observer, 'PRowSp', 's');
        Check(Observer, 'PDescr', 's');
        Check(Observer, 'PDrillY', 's');
        Check(Observer, 'PDrillN', 's');
        Check(Observer, 'PEditN', 's');
        Check(Observer, 'PEditY', 's');
        Check(Observer, 'PEditXN', 's');
        Check(Observer, 'PEditXY', 's');
        Check(Observer, 'PEnabN', 's');
        Check(Observer, 'PEnabY', 's');
        Check(Observer, 'PEnabXN', 's');
        Check(Observer, 'PHideN', 's');
        Check(Observer, 'PHideXN', 's');
        Check(Observer, 'PImpP', 's');
        Check(Observer, 'PImpA', 's');
        Check(Observer, 'PImpS', 's');
        Check(Observer, 'PInstr', 's');
        Check(Observer, 'PLookY', 's');
        Check(Observer, 'PLookN', 's');
        Check(Observer, 'PMultiN', 's');
        Check(Observer, 'PNotBl', 's');
        Check(Observer, 'PQuickN', 's');
        Check(Observer, 'PNoCap', 's');
        Check(Observer, 'PMand', 's');
        Check(Observer, 'PTip', 's');
        Check(Observer, 'PVisY', 's');
        Check(Observer, 'PVisXY', 's');
        Check(Observer, 'PVisXN', 's');
        Check(Observer, 'PXNone', 's');
        Check(Observer, 'PXUrl', 's');
        Check(Observer, 'PXMail', 's');
        Check(Observer, 'PStyS', 's');
        Check(Observer, 'PStyA', 's');
        Check(Observer, 'PStyXF', 's');
        Check(Observer, 'PStyV', 's');
        Check(Observer, 'PWid', 's');
        Check(Observer, 'PWid1', 's');
        Check(Observer, 'PXPhone', 's');
        Check(Observer, 'POnVal', 's');
        Check(Observer, 'MBare', 'u');
        Check(Observer, 'MEditN', 'u');
        Check(Observer, 'MEnabN', 'u');
        Check(Observer, 'MImpA', 'u');
        Check(Observer, 'MNoCap', 'u');
        Check(Observer, 'MXNone', 'u');
        Check(Observer, 'MXUrl', 'u');
        Check(Observer, 'MXMail', 'u');
        Check(Observer, 'MXRich', 'u');
        Check(Observer, 'MStyS', 'u');
        Check(Observer, 'MStyV', 'u');
        Check(Observer, 'MWid', 'u');
        Check(Observer, 'PXMask', 'b');
        Check(Observer, 'MXMask', 'b');
        Check(Observer, 'PHideY', 'e');
        Check(Observer, 'MHideY', 'e');
        Observer.Verify();
    end;

    // ExtendedDatatype = Masked shows ten bullets for a short and for a long rendered body.
    // Cell on BC 28.5: ShownBody_Masked_ShortAndLong, run in a standalone app.
    [Test]
    procedure ShownBody_Masked_ShortAndLong()
    var
        Observer: Codeunit "Probe Observer";
        BodyPage: TestPage "HT Shown Card";
        Lengths: array[2] of Integer;
    begin
        Clear(Letters);
        Held.SetText(RenderBody(1));
        Lengths[1] := StrLen(Held.GetText());
        BodyPage.OpenView();
        Put('short PXMask', BodyPage.PXMask.Value());
        Put('short MXMask', BodyPage.MXMask.Value());
        BodyPage.Close();
        Held.SetText(RenderStatic());
        Lengths[2] := StrLen(Held.GetText());
        BodyPage.OpenView();
        Put('long PXMask', BodyPage.PXMask.Value());
        Put('long MXMask', BodyPage.MXMask.Value());
        BodyPage.Close();
        Observer.Observe('long body is longer', Format(Lengths[2] > Lengths[1]));
        Observer.Expect('long body is longer', 'Yes');
        Check(Observer, 'short PXMask', 'b');
        Check(Observer, 'short MXMask', 'b');
        Check(Observer, 'long PXMask', 'b');
        Check(Observer, 'long MXMask', 'b');
        Observer.Verify();
    end;

    // A request page field gives a rendered body unchanged; HideValue empties it and Masked shows ten bullets.
    [Test]
    [HandlerFunctions('ShownRequestHandler')]
    procedure ShownBody_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clear(Letters);
        RequestMode := 'body';
        Held.SetText(RenderBody(2));
        Commit();
        Report.Run(Report::"HT Shown Request", true);
        Check(Observer, 'PBare', 'u');
        Check(Observer, 'PCapt', 'u');
        Check(Observer, 'PEditN', 'u');
        Check(Observer, 'PMultiN', 'u');
        Check(Observer, 'PXUrl', 'u');
        Check(Observer, 'MBare', 'u');
        Check(Observer, 'MEditN', 'u');
        Check(Observer, 'MXRich', 'u');
        Check(Observer, 'SFunc', 'u');
        Check(Observer, 'PHideY', 'e');
        Check(Observer, 'MHideY', 'e');
        Check(Observer, 'PXMask', 'b');
        Check(Observer, 'MXMask', 'b');
        Observer.Verify();
    end;

    // Style and Width leave a rendered body on a request page unchanged.
    [Test]
    [HandlerFunctions('ShownRequestHandler')]
    procedure ShownBody_RequestPage_StyleWidth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clear(Letters);
        RequestMode := 'bodystyled';
        Held.SetText(RenderBody(2));
        Commit();
        Report.Run(Report::"HT Shown Request", true);
        Check(Observer, 'PStyS', 'u');
        Check(Observer, 'PWid', 'u');
        Observer.Verify();
    end;

    // Which properties of a field over a Text variable keep the line breaks: only MultiLine = true.
    [Test]
    procedure ShownBreaks_ControlProperties()
    var
        Observer: Codeunit "Probe Observer";
        BodyPage: TestPage "HT Shown Card";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            Held.SetText(Txt(I));
            BodyPage.OpenView();
            Put('PBare', BodyPage.PBare.Value());
            Put('PAbTxt', BodyPage.PAbTxt.Value());
            Put('PAssistY', BodyPage.PAssistY.Value());
            Put('PAssistN', BodyPage.PAssistN.Value());
            Put('PCapt', BodyPage.PCapt.Value());
            Put('PCapCls', BodyPage.PCapCls.Value());
            Put('PColSp', BodyPage.PColSp.Value());
            Put('PRowSp', BodyPage.PRowSp.Value());
            Put('PDescr', BodyPage.PDescr.Value());
            Put('PDrillY', BodyPage.PDrillY.Value());
            Put('PDrillN', BodyPage.PDrillN.Value());
            Put('PEditN', BodyPage.PEditN.Value());
            Put('PEditY', BodyPage.PEditY.Value());
            Put('PEditXN', BodyPage.PEditXN.Value());
            Put('PEditXY', BodyPage.PEditXY.Value());
            Put('PEnabN', BodyPage.PEnabN.Value());
            Put('PEnabY', BodyPage.PEnabY.Value());
            Put('PEnabXN', BodyPage.PEnabXN.Value());
            Put('PHideN', BodyPage.PHideN.Value());
            Put('PHideXN', BodyPage.PHideXN.Value());
            Put('PImpP', BodyPage.PImpP.Value());
            Put('PImpA', BodyPage.PImpA.Value());
            Put('PImpS', BodyPage.PImpS.Value());
            Put('PInstr', BodyPage.PInstr.Value());
            Put('PLookY', BodyPage.PLookY.Value());
            Put('PLookN', BodyPage.PLookN.Value());
            Put('PMultiN', BodyPage.PMultiN.Value());
            Put('PNotBl', BodyPage.PNotBl.Value());
            Put('PQuickN', BodyPage.PQuickN.Value());
            Put('PNoCap', BodyPage.PNoCap.Value());
            Put('PMand', BodyPage.PMand.Value());
            Put('PTip', BodyPage.PTip.Value());
            Put('PVisY', BodyPage.PVisY.Value());
            Put('PVisXY', BodyPage.PVisXY.Value());
            Put('PVisXN', BodyPage.PVisXN.Value());
            Put('PXNone', BodyPage.PXNone.Value());
            Put('PXUrl', BodyPage.PXUrl.Value());
            Put('PXMail', BodyPage.PXMail.Value());
            Put('PStyS', BodyPage.PStyS.Value());
            Put('PStyA', BodyPage.PStyA.Value());
            Put('PStyXF', BodyPage.PStyXF.Value());
            Put('PStyV', BodyPage.PStyV.Value());
            Put('PWid', BodyPage.PWid.Value());
            Put('PWid1', BodyPage.PWid1.Value());
            Put('PXPhone', BodyPage.PXPhone.Value());
            Put('POnVal', BodyPage.POnVal.Value());
            Put('MBare', BodyPage.MBare.Value());
            Put('MEditN', BodyPage.MEditN.Value());
            Put('MEnabN', BodyPage.MEnabN.Value());
            Put('MImpA', BodyPage.MImpA.Value());
            Put('MNoCap', BodyPage.MNoCap.Value());
            Put('MXNone', BodyPage.MXNone.Value());
            Put('MXUrl', BodyPage.MXUrl.Value());
            Put('MXMail', BodyPage.MXMail.Value());
            Put('MXRich', BodyPage.MXRich.Value());
            Put('MStyS', BodyPage.MStyS.Value());
            Put('MStyV', BodyPage.MStyV.Value());
            Put('MWid', BodyPage.MWid.Value());
            Put('PHideY', BodyPage.PHideY.Value());
            Put('MHideY', BodyPage.MHideY.Value());
            Put('PXMask', BodyPage.PXMask.Value());
            Put('MXMask', BodyPage.MXMask.Value());
            BodyPage.Close();
            BodyPage.OpenEdit();
            Put('edit PBare', BodyPage.PBare.Value());
            Put('edit MBare', BodyPage.MBare.Value());
            Put('edit PHideY', BodyPage.PHideY.Value());
            Put('edit PXMask', BodyPage.PXMask.Value());
            BodyPage.Close();
        end;
        Check(Observer, 'PBare', 'sssssssss');
        Check(Observer, 'PAbTxt', 'sssssssss');
        Check(Observer, 'PAssistY', 'sssssssss');
        Check(Observer, 'PAssistN', 'sssssssss');
        Check(Observer, 'PCapt', 'sssssssss');
        Check(Observer, 'PCapCls', 'sssssssss');
        Check(Observer, 'PColSp', 'sssssssss');
        Check(Observer, 'PRowSp', 'sssssssss');
        Check(Observer, 'PDescr', 'sssssssss');
        Check(Observer, 'PDrillY', 'sssssssss');
        Check(Observer, 'PDrillN', 'sssssssss');
        Check(Observer, 'PEditN', 'sssssssss');
        Check(Observer, 'PEditY', 'sssssssss');
        Check(Observer, 'PEditXN', 'sssssssss');
        Check(Observer, 'PEditXY', 'sssssssss');
        Check(Observer, 'PEnabN', 'sssssssss');
        Check(Observer, 'PEnabY', 'sssssssss');
        Check(Observer, 'PEnabXN', 'sssssssss');
        Check(Observer, 'PHideN', 'sssssssss');
        Check(Observer, 'PHideXN', 'sssssssss');
        Check(Observer, 'PImpP', 'sssssssss');
        Check(Observer, 'PImpA', 'sssssssss');
        Check(Observer, 'PImpS', 'sssssssss');
        Check(Observer, 'PInstr', 'sssssssss');
        Check(Observer, 'PLookY', 'sssssssss');
        Check(Observer, 'PLookN', 'sssssssss');
        Check(Observer, 'PMultiN', 'sssssssss');
        Check(Observer, 'PNotBl', 'sssssssss');
        Check(Observer, 'PQuickN', 'sssssssss');
        Check(Observer, 'PNoCap', 'sssssssss');
        Check(Observer, 'PMand', 'sssssssss');
        Check(Observer, 'PTip', 'sssssssss');
        Check(Observer, 'PVisY', 'sssssssss');
        Check(Observer, 'PVisXY', 'sssssssss');
        Check(Observer, 'PVisXN', 'sssssssss');
        Check(Observer, 'PXNone', 'sssssssss');
        Check(Observer, 'PXUrl', 'sssssssss');
        Check(Observer, 'PXMail', 'sssssssss');
        Check(Observer, 'PStyS', 'sssssssss');
        Check(Observer, 'PStyA', 'sssssssss');
        Check(Observer, 'PStyXF', 'sssssssss');
        Check(Observer, 'PStyV', 'sssssssss');
        Check(Observer, 'PWid', 'sssssssss');
        Check(Observer, 'PWid1', 'sssssssss');
        Check(Observer, 'PXPhone', 'sssssssss');
        Check(Observer, 'POnVal', 'sssssssss');
        Check(Observer, 'MBare', 'uuuuuuuuu');
        Check(Observer, 'MEditN', 'uuuuuuuuu');
        Check(Observer, 'MEnabN', 'uuuuuuuuu');
        Check(Observer, 'MImpA', 'uuuuuuuuu');
        Check(Observer, 'MNoCap', 'uuuuuuuuu');
        Check(Observer, 'MXNone', 'uuuuuuuuu');
        Check(Observer, 'MXUrl', 'uuuuuuuuu');
        Check(Observer, 'MXMail', 'uuuuuuuuu');
        Check(Observer, 'MXRich', 'uuuuuuuuu');
        Check(Observer, 'MStyS', 'uuuuuuuuu');
        Check(Observer, 'MStyV', 'uuuuuuuuu');
        Check(Observer, 'MWid', 'uuuuuuuuu');
        Check(Observer, 'PHideY', 'eeeeeeeee');
        Check(Observer, 'MHideY', 'eeeeeeeee');
        Check(Observer, 'PXMask', 'bbbbbbbbb');
        Check(Observer, 'MXMask', 'bbbbbbbbb');
        Check(Observer, 'edit PBare', 'sssssssss');
        Check(Observer, 'edit MBare', 'uuuuuuuuu');
        Check(Observer, 'edit PHideY', 'eeeeeeeee');
        Check(Observer, 'edit PXMask', 'bbbbbbbbb');
        Observer.Verify();
    end;

    // By value source: variable, array element, table field, call of an own procedure, expression; Text and Code.
    [Test]
    procedure ShownBreaks_ValueSources()
    var
        Observer: Codeunit "Probe Observer";
        SrcPage: TestPage "HT Shown Src";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            SrcPage.OpenView();
            Put('SVar', SrcPage.SVar.Value());
            Put('SSized', SrcPage.SSized.Value());
            Put('SCode', SrcPage.SCode.Value());
            Put('SField', SrcPage.SField.Value());
            Put('SFldCode', SrcPage.SFldCode.Value());
            Put('SFunc', SrcPage.SFunc.Value());
            Put('SArr', SrcPage.SArr.Value());
            Put('SExpr', SrcPage.SExpr.Value());
            Put('SCopy', SrcPage.SCopy.Value());
            Put('SSizedM', SrcPage.SSizedM.Value());
            Put('SFieldM', SrcPage.SFieldM.Value());
            Put('SFuncM', SrcPage.SFuncM.Value());
            Put('SCodeM', SrcPage.SCodeM.Value());
            Put('SFldUrl', SrcPage.SFldUrl.Value());
            Put('SFldEditN', SrcPage.SFldEditN.Value());
            Put('SFldMultiN', SrcPage.SFldMultiN.Value());
            Put('SFldStyS', SrcPage.SFldStyS.Value());
            Put('SFldWid', SrcPage.SFldWid.Value());
            SrcPage.Close();
            SrcPage.OpenEdit();
            Put('edit SVar', SrcPage.SVar.Value());
            Put('edit SSized', SrcPage.SSized.Value());
            Put('edit SCode', SrcPage.SCode.Value());
            Put('edit SField', SrcPage.SField.Value());
            Put('edit SFldCode', SrcPage.SFldCode.Value());
            Put('edit SFunc', SrcPage.SFunc.Value());
            Put('edit SArr', SrcPage.SArr.Value());
            Put('edit SExpr', SrcPage.SExpr.Value());
            Put('edit SCopy', SrcPage.SCopy.Value());
            Put('edit SSizedM', SrcPage.SSizedM.Value());
            Put('edit SFieldM', SrcPage.SFieldM.Value());
            Put('edit SFuncM', SrcPage.SFuncM.Value());
            Put('edit SCodeM', SrcPage.SCodeM.Value());
            Put('edit SFldUrl', SrcPage.SFldUrl.Value());
            Put('edit SFldEditN', SrcPage.SFldEditN.Value());
            Put('edit SFldMultiN', SrcPage.SFldMultiN.Value());
            Put('edit SFldStyS', SrcPage.SFldStyS.Value());
            Put('edit SFldWid', SrcPage.SFldWid.Value());
            SrcPage.Close();
        end;
        Check(Observer, 'SVar', 'sssssssss');
        Check(Observer, 'SSized', 'sssssssss');
        Check(Observer, 'SCode', 'sssssttts');
        Check(Observer, 'SField', 'sssssssss');
        Check(Observer, 'SFldCode', 'sssssttts');
        Check(Observer, 'SFunc', 'sssssssss');
        Check(Observer, 'SArr', 'sssssssss');
        Check(Observer, 'SExpr', 'uuuuuuuuu');
        Check(Observer, 'SCopy', 'uuuuuuuuu');
        Check(Observer, 'SSizedM', 'uuuuuuuuu');
        Check(Observer, 'SFieldM', 'uuuuuuuuu');
        Check(Observer, 'SFuncM', 'uuuuuuuuu');
        Check(Observer, 'SCodeM', 'uuuuutttu');
        Check(Observer, 'SFldUrl', 'sssssssss');
        Check(Observer, 'SFldEditN', 'sssssssss');
        Check(Observer, 'SFldMultiN', 'sssssssss');
        Check(Observer, 'SFldStyS', 'sssssssss');
        Check(Observer, 'SFldWid', 'sssssssss');
        Check(Observer, 'edit SVar', 'sssssssss');
        Check(Observer, 'edit SSized', 'sssssssss');
        Check(Observer, 'edit SCode', 'sssssttts');
        Check(Observer, 'edit SField', 'sssssssss');
        Check(Observer, 'edit SFldCode', 'sssssttts');
        Check(Observer, 'edit SFunc', 'sssssssss');
        Check(Observer, 'edit SArr', 'sssssssss');
        Check(Observer, 'edit SExpr', 'uuuuuuuuu');
        Check(Observer, 'edit SCopy', 'uuuuuuuuu');
        Check(Observer, 'edit SSizedM', 'uuuuuuuuu');
        Check(Observer, 'edit SFieldM', 'uuuuuuuuu');
        Check(Observer, 'edit SFuncM', 'uuuuuuuuu');
        Check(Observer, 'edit SCodeM', 'uuuuutttu');
        Check(Observer, 'edit SFldUrl', 'sssssssss');
        Check(Observer, 'edit SFldEditN', 'sssssssss');
        Check(Observer, 'edit SFldMultiN', 'sssssssss');
        Check(Observer, 'edit SFldStyS', 'sssssssss');
        Check(Observer, 'edit SFldWid', 'sssssssss');
        Observer.Verify();
    end;

    // AssertEquals compares with the shown text: on a plain control the raw text fails and the spaced text passes.
    // Y = passes, N = AssertEquals fails.
    [Test]
    procedure ShownBreaks_AssertEquals()
    var
        Observer: Codeunit "Probe Observer";
        SrcPage: TestPage "HT Shown Src";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            SrcPage.OpenView();
            ClearLastError();
            asserterror begin
                SrcPage.SVar.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw SVar');
            ClearLastError();
            asserterror begin
                SrcPage.SVar.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced SVar');
            ClearLastError();
            asserterror begin
                SrcPage.SSized.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw SSized');
            ClearLastError();
            asserterror begin
                SrcPage.SSized.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced SSized');
            ClearLastError();
            asserterror begin
                SrcPage.SField.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw SField');
            ClearLastError();
            asserterror begin
                SrcPage.SField.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced SField');
            ClearLastError();
            asserterror begin
                SrcPage.SFunc.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw SFunc');
            ClearLastError();
            asserterror begin
                SrcPage.SFunc.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced SFunc');
            ClearLastError();
            asserterror begin
                SrcPage.SFieldM.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw SFieldM');
            ClearLastError();
            asserterror begin
                SrcPage.SFieldM.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced SFieldM');
            ClearLastError();
            asserterror begin
                SrcPage.SSizedM.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw SSizedM');
            ClearLastError();
            asserterror begin
                SrcPage.SSizedM.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced SSizedM');
            SrcPage.Close();
        end;
        Check(Observer, 'raw SVar', 'NNNNNNNNN');
        Check(Observer, 'spaced SVar', 'YYYYYYYYY');
        Check(Observer, 'raw SSized', 'NNNNNNNNN');
        Check(Observer, 'spaced SSized', 'YYYYYYYYY');
        Check(Observer, 'raw SField', 'NNNNNNNNN');
        Check(Observer, 'spaced SField', 'YYYYYYYYY');
        Check(Observer, 'raw SFunc', 'NNNNNNNNN');
        Check(Observer, 'spaced SFunc', 'YYYYYYYYY');
        Check(Observer, 'raw SFieldM', 'YYYYYYYYY');
        Check(Observer, 'spaced SFieldM', 'NNNNNNNNN');
        Check(Observer, 'raw SSizedM', 'YYYYYYYYY');
        Check(Observer, 'spaced SSizedM', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // SetValue gives the variable the text with its breaks; only what a plain control shows has spaces.
    [Test]
    procedure ShownBreaks_SetValue()
    var
        Observer: Codeunit "Probe Observer";
        SetPage: TestPage "HT Shown Set";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            Held.SetText(Txt(I));
            SetPage.OpenEdit();
            SetPage.SetPlain.SetValue(Txt(I));
            Put('SetPlain shown', SetPage.SetPlain.Value());
            Put('SetPlain variable', Held.GetWritten());
            SetPage.SetMulti.SetValue(Txt(I));
            Put('SetMulti shown', SetPage.SetMulti.Value());
            Put('SetMulti variable', Held.GetWritten());
            SetPage.SetSized.SetValue(Txt(I));
            Put('SetSized shown', SetPage.SetSized.Value());
            Put('SetSized variable', Held.GetWritten());
            SetPage.Close();
        end;
        Check(Observer, 'SetPlain shown', 'sssssssss');
        Check(Observer, 'SetPlain variable', 'uuuuuuuuu');
        Check(Observer, 'SetMulti shown', 'uuuuuuuuu');
        Check(Observer, 'SetMulti variable', 'uuuuuuuuu');
        Check(Observer, 'SetSized shown', 'sssssssss');
        Check(Observer, 'SetSized variable', 'uuuuuuuuu');
        Observer.Verify();
    end;

    // Line breaks on a request page.
    [Test]
    [HandlerFunctions('ShownRequestHandler')]
    procedure ShownBreaks_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Clear(Letters);
        RequestMode := 'breaks';
        for I := 1 to 9 do begin
            Held.SetText(Txt(I));
            Commit();
            Report.Run(Report::"HT Shown Request", true);
        end;
        Check(Observer, 'PBare', 'sssssssss');
        Check(Observer, 'PCapt', 'sssssssss');
        Check(Observer, 'PEditN', 'sssssssss');
        Check(Observer, 'PMultiN', 'sssssssss');
        Check(Observer, 'PXUrl', 'sssssssss');
        Check(Observer, 'PStyS', 'sssssssss');
        Check(Observer, 'PWid', 'sssssssss');
        Check(Observer, 'SSized', 'sssssssss');
        Check(Observer, 'SFunc', 'sssssssss');
        Check(Observer, 'MBare', 'uuuuuuuuu');
        Check(Observer, 'MEditN', 'uuuuuuuuu');
        Check(Observer, 'MXRich', 'uuuuuuuuu');
        Check(Observer, 'PHideY', 'eeeeeeeee');
        Check(Observer, 'MHideY', 'eeeeeeeee');
        Check(Observer, 'PXMask', 'bbbbbbbbb');
        Check(Observer, 'MXMask', 'bbbbbbbbb');
        Observer.Verify();
    end;

    // The same six controls on: GroupCard.
    [Test]
    procedure ShownBreaks_Place_GroupCard()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group Card";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // A page with no PageType property, a plain field over a Text variable and over a table field.
    // Cells on BC 28.5: None_Plain_* and None_FromTable_* for LF, CR LF and two LF, run in a standalone app.
    [Test]
    procedure ShownBreaks_Place_NoPageType()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown No Page Type";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('T', PlacePage.T.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Observer.Verify();
    end;

    // The same six controls on: GroupDocument.
    [Test]
    procedure ShownBreaks_Place_GroupDocument()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group Document";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: GroupListPlus.
    [Test]
    procedure ShownBreaks_Place_GroupListPlus()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group ListPlus";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: GroupStandardDialog.
    [Test]
    procedure ShownBreaks_Place_GroupStandardDialog()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group StandardDialog";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: GroupConfirmationDialog.
    [Test]
    procedure ShownBreaks_Place_GroupConfirmationDialog()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group ConfirmationDia";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: GroupNavigatePage.
    [Test]
    procedure ShownBreaks_Place_GroupNavigatePage()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group NavigatePage";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: GroupWorksheet.
    [Test]
    procedure ShownBreaks_Place_GroupWorksheet()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group Worksheet";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: GroupList.
    [Test]
    procedure ShownBreaks_Place_GroupList()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Group List";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: RepeaterCard.
    [Test]
    procedure ShownBreaks_Place_RepeaterCard()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Rep Card";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            PlacePage.First();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: RepeaterDocument.
    [Test]
    procedure ShownBreaks_Place_RepeaterDocument()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Rep Document";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            PlacePage.First();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: RepeaterListPlus.
    [Test]
    procedure ShownBreaks_Place_RepeaterListPlus()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Rep ListPlus";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            PlacePage.First();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: RepeaterWorksheet.
    [Test]
    procedure ShownBreaks_Place_RepeaterWorksheet()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Rep Worksheet";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            PlacePage.First();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: RepeaterList.
    [Test]
    procedure ShownBreaks_Place_RepeaterList()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Rep List";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            PlacePage.First();
            Put('P', PlacePage.P.Value());
            Put('M', PlacePage.M.Value());
            Put('T', PlacePage.T.Value());
            Put('C', PlacePage.C.Value());
            Put('A', PlacePage.A.Value());
            Put('X', PlacePage.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: PartCardPart.
    [Test]
    procedure ShownBreaks_Place_PartCardPart()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Host CardPart";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            Put('P', PlacePage.Sub.P.Value());
            Put('M', PlacePage.Sub.M.Value());
            Put('T', PlacePage.Sub.T.Value());
            Put('C', PlacePage.Sub.C.Value());
            Put('A', PlacePage.Sub.A.Value());
            Put('X', PlacePage.Sub.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.Sub.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // The same six controls on: PartListPart.
    [Test]
    procedure ShownBreaks_Place_PartListPart()
    var
        Observer: Codeunit "Probe Observer";
        PlacePage: TestPage "HT Shown Host ListPart";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            PlacePage.OpenEdit();
            PlacePage.Sub.First();
            Put('P', PlacePage.Sub.P.Value());
            Put('M', PlacePage.Sub.M.Value());
            Put('T', PlacePage.Sub.T.Value());
            Put('C', PlacePage.Sub.C.Value());
            Put('A', PlacePage.Sub.A.Value());
            Put('X', PlacePage.Sub.X.Value());
            ClearLastError();
            asserterror begin
                PlacePage.Sub.P.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw P');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.P.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced P');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.M.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw M');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.M.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced M');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.T.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw T');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.T.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced T');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.C.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw C');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.C.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced C');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.A.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw A');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.A.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced A');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.X.AssertEquals(Txt(I));
                Error('PASSED');
            end;
            PutEquals('raw X');
            ClearLastError();
            asserterror begin
                PlacePage.Sub.X.AssertEquals(Spaced(Txt(I)));
                Error('PASSED');
            end;
            PutEquals('spaced X');
            PlacePage.Close();
        end;
        Check(Observer, 'P', 'sssssssss');
        Check(Observer, 'M', 'uuuuuuuuu');
        Check(Observer, 'T', 'sssssssss');
        Check(Observer, 'C', 'sssssttts');
        Check(Observer, 'A', 'sssssssss');
        Check(Observer, 'X', 'uuuuuuuuu');
        Check(Observer, 'raw P', 'NNNNNNNNN');
        Check(Observer, 'spaced P', 'YYYYYYYYY');
        Check(Observer, 'raw M', 'YYYYYYYYY');
        Check(Observer, 'spaced M', 'NNNNNNNNN');
        Check(Observer, 'raw T', 'NNNNNNNNN');
        Check(Observer, 'spaced T', 'YYYYYYYYY');
        Check(Observer, 'raw C', 'NNNNNNNNN');
        Check(Observer, 'spaced C', 'YYYYYNNNY');
        Check(Observer, 'raw A', 'NNNNNNNNN');
        Check(Observer, 'spaced A', 'YYYYYYYYY');
        Check(Observer, 'raw X', 'YYYYYYYYY');
        Check(Observer, 'spaced X', 'NNNNNNNNN');
        Observer.Verify();
    end;

    // Controls a page extension adds to a card and to a repeater.
    [Test]
    procedure ShownBreaks_PageExtension()
    var
        Observer: Codeunit "Probe Observer";
        BodyPage: TestPage "HT Shown Card";
        ListPage: TestPage "HT Shown Rep List";
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            Held.SetText(Txt(I));
            BodyPage.OpenView();
            Put('ExtP', BodyPage.ExtP.Value());
            Put('ExtM', BodyPage.ExtM.Value());
            Put('ExtEditN', BodyPage.ExtEditN.Value());
            BodyPage.Close();
            SetRow(I);
            ListPage.OpenView();
            ListPage.First();
            Put('list ExtP', ListPage.ExtP.Value());
            Put('list ExtM', ListPage.ExtM.Value());
            ListPage.Close();
        end;
        Check(Observer, 'ExtP', 'sssssssss');
        Check(Observer, 'ExtM', 'uuuuuuuuu');
        Check(Observer, 'ExtEditN', 'sssssssss');
        Check(Observer, 'list ExtP', 'sssssssss');
        Check(Observer, 'list ExtM', 'uuuuuuuuu');
        Observer.Verify();
    end;

    // A Code value has no CR or LF at its ends.
    [Test]
    procedure ShownBreaks_CodeLength()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "HT Shown Row";
        Cod: Code[100];
        Lengths: Text;
        I: Integer;
    begin
        Clear(Letters);
        for I := 1 to 9 do begin
            SetRow(I);
            Row.Get(1);
            Cod := CopyStr(Txt(I), 1, 100);
            Lengths += Format(StrLen(Txt(I))) + '/' + Format(StrLen(Cod)) + '/' + Format(StrLen(Row.Cod)) + ' ';
        end;
        Observer.Observe('text/variable/field', Lengths);
        Observer.Expect('text/variable/field', '7/7/7 6/6/6 6/6/6 7/7/7 9/9/9 4/3/3 4/3/3 5/3/3 6/6/6 ');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ShownRequestHandler(var RequestPage: TestRequestPage "HT Shown Request")
    begin
        case RequestMode of
            'body':
                begin
                    Put('PBare', RequestPage.PBare.Value());
                    Put('PCapt', RequestPage.PCapt.Value());
                    Put('PEditN', RequestPage.PEditN.Value());
                    Put('PMultiN', RequestPage.PMultiN.Value());
                    Put('PXUrl', RequestPage.PXUrl.Value());
                    Put('MBare', RequestPage.MBare.Value());
                    Put('MEditN', RequestPage.MEditN.Value());
                    Put('MXRich', RequestPage.MXRich.Value());
                    Put('PHideY', RequestPage.PHideY.Value());
                    Put('MHideY', RequestPage.MHideY.Value());
                    Put('PXMask', RequestPage.PXMask.Value());
                    Put('MXMask', RequestPage.MXMask.Value());
                    Put('SFunc', RequestPage.SFunc.Value());
                end;
            'bodystyled':
                begin
                    Put('PStyS', RequestPage.PStyS.Value());
                    Put('PWid', RequestPage.PWid.Value());
                end;
            else begin
                Put('PBare', RequestPage.PBare.Value());
                Put('PCapt', RequestPage.PCapt.Value());
                Put('PEditN', RequestPage.PEditN.Value());
                Put('PMultiN', RequestPage.PMultiN.Value());
                Put('PXUrl', RequestPage.PXUrl.Value());
                Put('MBare', RequestPage.MBare.Value());
                Put('MEditN', RequestPage.MEditN.Value());
                Put('MXRich', RequestPage.MXRich.Value());
                Put('PHideY', RequestPage.PHideY.Value());
                Put('MHideY', RequestPage.MHideY.Value());
                Put('PXMask', RequestPage.PXMask.Value());
                Put('MXMask', RequestPage.MXMask.Value());
                Put('SSized', RequestPage.SSized.Value());
                Put('SFunc', RequestPage.SFunc.Value());
                Put('PStyS', RequestPage.PStyS.Value());
                Put('PWid', RequestPage.PWid.Value());
            end;
        end;
        RequestPage.Cancel().Invoke();
    end;

    local procedure RenderBody(Rows: Integer): Text
    var
        Row: Record "HT Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Body: Text;
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row.Id := I;
            Row.Txt := 'HTROW' + Format(I);
            Row.Insert();
        end;
        Commit();
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"HT Word Rpt", '', ReportFormat::Html, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Body);
        if Body = '' then
            Error('the report body was not saved');
        exit(Body);
    end;

    // The body of the hand-built layout HtMain.docx, a longer text than the one of the generated layout of HT Word Rpt.
    local procedure RenderStatic(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Body: Text;
    begin
        Commit();
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"HT Static Rpt", '', ReportFormat::Html, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Body);
        if Body = '' then
            Error('the report body was not saved');
        exit(Body);
    end;

    local procedure Ch(Code: Integer): Text
    var
        C: Char;
    begin
        C := Code;
        exit(Format(C));
    end;

    local procedure Txt(I: Integer): Text
    begin
        case I of
            1:
                exit('ABC' + Ch(13) + Ch(10) + 'ZZ');
            2:
                exit('ABC' + Ch(10) + 'ZZ');
            3:
                exit('ABC' + Ch(13) + 'ZZ');
            4:
                exit('ABC' + Ch(10) + Ch(10) + 'ZZ');
            5:
                exit('ABC' + Ch(13) + Ch(10) + Ch(13) + Ch(10) + 'ZZ');
            6:
                exit('ABC' + Ch(10));
            7:
                exit(Ch(10) + 'ABC');
            8:
                exit('ABC' + Ch(13) + Ch(10));
            9:
                exit('A' + Ch(10) + 'B' + Ch(13) + Ch(10) + 'C');
        end;
    end;

    local procedure SetRow(I: Integer)
    var
        Row: Record "HT Shown Row";
    begin
        Held.SetText(Txt(I));
        Row.DeleteAll();
        Row.Id := 1;
        Row.Txt := CopyStr(Txt(I), 1, 250);
        Row.Cod := CopyStr(Txt(I), 1, 100);
        Row.Url := Row.Txt;
        Row.Insert();
        Commit();
    end;

    local procedure Spaced(Value: Text) Result: Text
    var
        I: Integer;
        InRun: Boolean;
    begin
        for I := 1 to StrLen(Value) do
            if Value[I] in [10, 13] then begin
                if not InRun then
                    Result += ' ';
                InRun := true;
            end else begin
                Result += Format(Value[I]);
                InRun := false;
            end;
    end;

    local procedure Letter(Shown: Text): Text
    var
        Value: Text;
        Bullets: Text;
    begin
        Value := Held.GetText();
        Bullets := PadStr('', 10, Ch(8226));
        if Shown = Value then
            exit('u');
        if Shown = Spaced(Value) then
            exit('s');
        if Shown = DelChr(Spaced(Value), '<>', ' ') then
            exit('t');
        if Shown = '' then
            exit('e');
        if Shown = Bullets then
            exit('b');
        exit('?');
    end;

    local procedure Add(Name: Text; Value: Text)
    var
        Old: Text;
    begin
        if Letters.Get(Name, Old) then;
        Letters.Set(Name, Old + Value);
    end;

    local procedure Put(Name: Text; Shown: Text)
    begin
        Add(Name, Letter(Shown));
    end;

    local procedure PutEquals(Name: Text)
    begin
        if GetLastErrorText() = 'PASSED' then
            Add(Name, 'Y')
        else
            if StrPos(GetLastErrorText(), 'AssertEquals for Field') = 1 then
                Add(Name, 'N')
            else
                Add(Name, '?');
    end;

    local procedure Check(var Observer: Codeunit "Probe Observer"; Name: Text; Expected: Text)
    var
        Got: Text;
    begin
        if Letters.Get(Name, Got) then;
        Observer.Observe(Name, Got);
        Observer.Expect(Name, Expected);
    end;
}
