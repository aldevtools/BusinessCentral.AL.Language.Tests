// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: reports "RXI A .." of tests/al-language-xapp-a/R10582XaReportExtPageLinkOrder.al, their extensions in XApp D
//   (first extension), XApp C (second, depends on D) and XApp Q (independent of D), codeunit "RXI A Log" of XApp A.
// Area: TestRequestPage.SaveAsXml on the request page of a report with extensions of other apps: every extension takes part,
//   also one that has no requestpage section (al-runner issue 10582). OnPrem app: the data file is read with the File type.
// BC versions: values measured on 28.5 with a standalone app (local observation); the corpus CI run confirms all versions.
// Each test compares the trace of the triggers (T: openN = OnOpenPage, preN = OnPreReport, iN = the added data item of
// extension N) and the rows of the data file that follow the schema.
// Not measured: a filtered or changed request page.
codeunit 98307 "RXI Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RXI A Log";

    [Test]
    [HandlerFunctions('HLoNN')]
    procedure A_LoNN()
    var
        R: Report "RXI A LoNN";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('pre1 pre2 i1 i2 '), Done(), 'second extension has the lower object id, no requestpage sections');
    end;

    [Test]
    [HandlerFunctions('HLoBN')]
    procedure A_LoBN()
    var
        R: Report "RXI A LoBN";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('open1 pre1 pre2 i1 i2 '), Done(), 'lower id, requestpage section in the first only');
    end;

    [Test]
    [HandlerFunctions('HLoDN')]
    procedure A_LoDN()
    var
        R: Report "RXI A LoDN";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('open2 pre1 pre2 i1 i2 '), Done(), 'lower id, requestpage section in the second only');
    end;

    [Test]
    [HandlerFunctions('HLoBB')]
    procedure A_LoBB()
    var
        R: Report "RXI A LoBB";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('open1 open2 pre1 pre2 i1 i2 '), Done(), 'lower id, requestpage section in both');
    end;

    [Test]
    [HandlerFunctions('HHiNN')]
    procedure A_HiNN()
    var
        R: Report "RXI A HiNN";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('pre1 pre2 i1 i2 '), Done(), 'second extension has the higher object id, no requestpage sections');
    end;

    [Test]
    [HandlerFunctions('HHiBN')]
    procedure A_HiBN()
    var
        R: Report "RXI A HiBN";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('open1 pre1 pre2 i1 i2 '), Done(), 'higher id, requestpage section in the first only');
    end;

    [Test]
    [HandlerFunctions('HHiDN')]
    procedure A_HiDN()
    var
        R: Report "RXI A HiDN";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('open2 pre1 pre2 i1 i2 '), Done(), 'higher id, requestpage section in the second only');
    end;

    [Test]
    [HandlerFunctions('HHiBB')]
    procedure A_HiBB()
    var
        R: Report "RXI A HiBB";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('open1 open2 pre1 pre2 i1 i2 '), Done(), 'higher id, requestpage section in both');
    end;

    [Test]
    [HandlerFunctions('HInd')]
    procedure A_IndependentNN()
    var
        R: Report "RXI A Ind";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual(Both('pre1 pre2 i1 i2 '), Done(), 'two apps that do not depend on each other');
    end;

    [Test]
    [HandlerFunctions('HOne')]
    procedure A_OneNoPage()
    var
        R: Report "RXI A One";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual('T:pre1 i1  X:<Result><H>1</H><C1>11</C1><N1>1</N1></Result></DataSet>', Done(), 'one extension without a requestpage section');
    end;

    [Test]
    [HandlerFunctions('HOneP')]
    procedure A_OneWithPage()
    var
        R: Report "RXI A OneP";
    begin
        Log.Take();
        R.RunModal();
        Assert.AreEqual('T:open1 pre1 i1  X:<Result><H>1</H><C1>11</C1><N1>1</N1></Result></DataSet>', Done(), 'one extension with a requestpage section');
    end;

    local procedure Both(Trace: Text): Text
    begin
        exit('T:' + Trace + ' X:<Result><H>1</H><C1>11</C1><C2>22</C2><N1>1</N1></Result><Result><H>1</H><C1>11</C1><C2>22</C2><N2>1</N2></Result></DataSet>');
    end;

    local procedure Done(): Text
    var
        DataFile: File;
        Source: InStream;
        Line: Text;
        All: Text;
        Trace: Text;
    begin
        Trace := Log.Take();
        DataFile.Open(DataPath(), TextEncoding::UTF8);
        DataFile.CreateInStream(Source);
        while not Source.EOS() do begin
            Source.ReadText(Line);
            All += DelChr(Line, '<>', ' ');
        end;
        DataFile.Close();
        File.Erase(DataPath());
        exit('T:' + Trace + ' X:' + CopyStr(All, StrPos(All, '</xs:schema>') + StrLen('</xs:schema>')));
    end;

    local procedure DataPath(): Text
    begin
        exit(TemporaryPath() + 'rxi-data.xml');
    end;

    local procedure ParamPath(): Text
    begin
        exit(TemporaryPath() + 'rxi-params.xml');
    end;

    [RequestPageHandler]
    procedure HLoNN(var P: TestRequestPage "RXI A LoNN")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HLoBN(var P: TestRequestPage "RXI A LoBN")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HLoDN(var P: TestRequestPage "RXI A LoDN")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HLoBB(var P: TestRequestPage "RXI A LoBB")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HHiNN(var P: TestRequestPage "RXI A HiNN")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HHiBN(var P: TestRequestPage "RXI A HiBN")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HHiDN(var P: TestRequestPage "RXI A HiDN")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HHiBB(var P: TestRequestPage "RXI A HiBB")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HInd(var P: TestRequestPage "RXI A Ind")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HOne(var P: TestRequestPage "RXI A One")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;

    [RequestPageHandler]
    procedure HOneP(var P: TestRequestPage "RXI A OneP")
    begin
        P.SaveAsXml(ParamPath(), DataPath());
    end;
}
