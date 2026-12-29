// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: cross-app fixtures tests/al-language-xapp-<a|b|c|d|l|q|r|z>/R10582X<app>OtherAppDataItems.al (tables, log and reports
//   in xapp-a; report extensions 66802 to 66897 in the others) and reportextension 66898 "RXI D I20" below (ids 66802 to 66898).
// Area: data items and triggers that a report extension adds to a data item of another app's extension, and the order of the
//   extensions across apps that depend on each other (al-runner issue 10582). Apps: C depends on D, L on R, Z on C, L and V;
//   Z has the lowest app id and Q, D the highest. This app (the main test app) depends on B, C and D.
// BC versions: values measured on 28.5 with a standalone app (local observation); the corpus CI run confirms all versions. The
//   owner of cell I19 sits behind an app that propagates its dependencies; that shape is measured first by the CI run.
// Each test compares the trace of the triggers (T) and, where a dataset is written, the dataset (X) as one text.
//   Trace letters: a b c d e f = OnBeforePreDataItem, OnAfterPreDataItem, OnBeforeAfterGetRecord, OnAfterAfterGetRecord,
//   OnBeforePostDataItem, OnAfterPostDataItem of the consumer's modify; o = the triggers of the extension that adds the data item.
// Not measured: the order of items in the request page parameters text when items are added by addfirst, addbefore, addafter or
//   addlast of a middle item; an explicit DataItemLinkReference to the direct parent; Print; RunRequestPage without Execute;
//   WordXmlPart; SaveAs of a variable as Word, Excel, Pdf or with parameters; a Base Application report.
reportextension 66898 "RXI D I20" extends "RXI I20"
{
    dataset
    {
        add(Itm) { column(C3; 3) { } }
        modify(Itm) { trigger OnBeforeAfterGetRecord() begin T.Add('D'); end; }
        add(Nest) { column(C4; 4) { } }
        modify(Nest) { trigger OnBeforeAfterGetRecord() begin T.Add('Dn'); end; }
    }

    var
        T: Codeunit "RXI Log";
}

codeunit 66825 "RXI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RXI Log";

    // Order of the extensions: one report for each set of extending apps.
    [Test]
    procedure O1_TwoChainsDiamondAndIndependent()
    begin
        Assert.AreEqual('T:P1 P2 Q1 Q2 D I  X:P1l=P1 P2l=P2 Q1l=Q1 Q2l=Q2 Dl=D Il=I Head{ H=1 P1c=1 P2c=1 Q1c=1 Q2c=1 Dc=1 Ic=1 P1i{ P1n=1 } P2i{ P2n=1 } Q1i{ Q1n=1 } Q2i{ Q2n=1 } Di{ Dn=1 } Ii{ Inr=1 } } ', Save(Report::"RXI O1"), 'two chains, a dependent app of both and an independent app');
    end;

    [Test]
    procedure O2_TwoChains()
    begin
        Assert.AreEqual('T:P1 P2 Q1 Q2  X:Head{ H=1 P1c=1 P2c=1 Q1c=1 Q2c=1 } ', Save(Report::"RXI O2"), 'two chains');
    end;

    [Test]
    procedure O3_EndsOfTwoChains()
    begin
        Assert.AreEqual('T:P2 Q2  X:Head{ H=1 P2c=1 Q2c=1 } ', Save(Report::"RXI O3"), 'the dependent ends of two chains');
    end;

    [Test]
    procedure O4_StartOfOneEndOfTheOther()
    begin
        Assert.AreEqual('T:Q2 P1  X:Head{ H=1 Q2c=1 P1c=1 } ', Save(Report::"RXI O4"), 'the start of one chain, the end of the other');
    end;

    [Test]
    procedure O5_EndOfAChainAndIndependent()
    begin
        Assert.AreEqual('T:P2 I  X:Head{ H=1 P2c=1 Ic=1 } ', Save(Report::"RXI O5"), 'the end of a chain and an independent app');
    end;

    [Test]
    procedure O6_ChainAndIndependent()
    begin
        Assert.AreEqual('T:P1 P2 I  X:Head{ H=1 P1c=1 P2c=1 Ic=1 } ', Save(Report::"RXI O6"), 'a chain and an independent app');
    end;

    [Test]
    procedure O7_EndOfOneStartOfTheOther()
    begin
        Assert.AreEqual('T:P2 Q1  X:Head{ H=1 P2c=1 Q1c=1 } ', Save(Report::"RXI O7"), 'the end of one chain, the start of the other');
    end;

    [Test]
    procedure O8_StartsAndDependentOfBoth()
    begin
        Assert.AreEqual('T:P1 Q1 D  X:Head{ H=1 P1c=1 Q1c=1 Dc=1 } ', Save(Report::"RXI O8"), 'two chain starts and a dependent of both chains');
    end;

    [Test]
    procedure O9_DependentAndIndependent()
    begin
        Assert.AreEqual('T:D I  X:Head{ H=1 Dc=1 Ic=1 } ', Save(Report::"RXI O9"), 'a dependent app and an independent app');
    end;

    // A data item that one extension adds (the owner) and another one modifies (the consumer).
    [Test]
    procedure I01_AddLastTop()
    begin
        Assert.AreEqual('T:L a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f  X:Head{ H=1 Line{ L=1 } Itm{ N=1 C=10 } Itm{ N=2 C=20 } } Head{ H=2 Line{ L=1 } Itm{ N=1 C=10 } Itm{ N=2 C=20 } } ', Save(Report::"RXI I1"), 'the owner adds the item with addlast on the top item');
    end;

    [Test]
    procedure I02_AddFirstTop()
    begin
        Assert.AreEqual('T:a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f L  X:Head{ H=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } Line{ L=1 } } Head{ H=2 Itm{ N=1 C=10 } Itm{ N=2 C=20 } Line{ L=1 } } ', Save(Report::"RXI I2"), 'the owner adds the item with addfirst on the top item');
    end;

    [Test]
    procedure I03_AddBeforeNested()
    begin
        Assert.AreEqual('T:a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f L  X:Head{ H=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } Line{ L=1 } } Head{ H=2 Itm{ N=1 C=10 } Itm{ N=2 C=20 } Line{ L=1 } } ', Save(Report::"RXI I3"), 'the owner adds the item with addbefore on a nested item');
    end;

    [Test]
    procedure I04_AddAfterNested()
    begin
        Assert.AreEqual('T:L a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f  X:Head{ H=1 Line{ L=1 } Itm{ N=1 C=10 } Itm{ N=2 C=20 } } Head{ H=2 Line{ L=1 } Itm{ N=1 C=10 } Itm{ N=2 C=20 } } ', Save(Report::"RXI I4"), 'the owner adds the item with addafter on a nested item');
    end;

    [Test]
    procedure I05_AddLastNested()
    begin
        Assert.AreEqual('T:L a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f  X:Head{ H=1 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } Head{ H=2 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } ', Save(Report::"RXI I5"), 'the owner adds the item with addlast on a nested item');
    end;

    [Test]
    procedure I06_AddFirstNested()
    begin
        Assert.AreEqual('T:L a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f  X:Head{ H=1 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } Head{ H=2 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } ', Save(Report::"RXI I6"), 'the owner adds the item with addfirst on a nested item');
    end;

    [Test]
    procedure I07_NestedInOwnersItem()
    begin
        Assert.AreEqual('T:L a o< b c11 o1 d1 c12 o2 d2 e o> f a o< b c21 o1 d1 c22 o2 d2 e o> f L a o< b c11 o1 d1 c12 o2 d2 e o> f a o< b c21 o1 d1 c22 o2 d2 e o> f  X:Head{ H=1 Line{ L=1 } Itm{ N=1 CI=10 Sub{ S=1 C=10 } Sub{ S=2 C=20 } } Itm{ N=2 CI=20 Sub{ S=1 C=10 } Sub{ S=2 C=20 } } } Head{ H=2 Line{ L=1 } Itm{ N=1 CI=10 Sub{ S=1 C=10 } Sub{ S=2 C=20 } } Itm{ N=2 CI=20 Sub{ S=1 C=10 } Sub{ S=2 C=20 } } } ', Save(Report::"RXI I7"), 'the consumer modifies an item nested in the item the owner adds');
    end;

    [Test]
    procedure I08_ConsumerNestsUnderItem()
    begin
        Assert.AreEqual('T:L o1 nf s nl o2 nf s nl L o1 nf s nl o2 nf s nl  X:Head{ H=1 Line{ L=1 Itm{ N=1 NFirst{ NF=1 } Sub{ S=1 } NLast{ NL=1 } } Itm{ N=2 NFirst{ NF=2 } Sub{ S=1 } NLast{ NL=2 } } } } Head{ H=2 Line{ L=1 Itm{ N=1 NFirst{ NF=1 } Sub{ S=1 } NLast{ NL=1 } } Itm{ N=2 NFirst{ NF=2 } Sub{ S=1 } NLast{ NL=2 } } } } ', Save(Report::"RXI I8"), 'the consumer adds items under the item the owner adds');
    end;

    [Test]
    procedure I09_ConsumerBesideSiblingItem()
    begin
        Assert.AreEqual('T:L nb o na L nb o na  X:Head{ H=1 Line{ L=1 } NBefore{ NB=1 } Itm{ N=1 } NAfter{ NA=1 } } Head{ H=2 Line{ L=1 } NBefore{ NB=1 } Itm{ N=1 } NAfter{ NA=1 } } ', Save(Report::"RXI I9"), 'the consumer adds items before and after the added item, which has a sibling');
    end;

    [Test]
    procedure I10_ConsumerBesideLastItem()
    begin
        Assert.AreEqual('T:L nb o na L nb o na  X:Head{ H=1 Line{ L=1 } NBefore{ NB=1 } Itm{ N=1 } NAfter{ NA=1 } } Head{ H=2 Line{ L=1 } NBefore{ NB=1 } Itm{ N=1 } NAfter{ NA=1 } } ', Save(Report::"RXI I10"), 'the consumer adds items before and after the added item, which is last');
    end;

    [Test]
    procedure I11_TemporaryItem()
    begin
        Assert.AreEqual('T:L a0 o<0 b2 c7 o7 d7 c8 o8 d8 e fYes L a2 o<2 b2 c7 o7 d7 c8 o8 d8 e fYes  X:Head{ H=1 Line{ L=1 } Itm{ N=7 C=70 } Itm{ N=8 C=80 } } Head{ H=2 Line{ L=1 } Itm{ N=7 C=70 } Itm{ N=8 C=80 } } ', Save(Report::"RXI I11"), 'the added item is temporary');
    end;

    [Test]
    procedure I12_SkipBeforeRow()
    begin
        Assert.AreEqual('T:c1 c- o1 d s c2 o2 d c3 c- o3 d s  X:Head{ H=1 Line{ L=1 Itm{ N=1 Sub{ S=1 } } Itm{ N=3 Sub{ S=1 } } } } ', Save(Report::"RXI I12"), 'CurrReport.Skip in the consumer before trigger');
    end;

    [Test]
    procedure I13_SkipAfterRow()
    begin
        Assert.AreEqual('T:c o1 d1 d- s c o2 d2 c o3 d3 d- s  X:Head{ H=1 Line{ L=1 Itm{ N=1 Sub{ S=1 } } Itm{ N=3 Sub{ S=1 } } } } ', Save(Report::"RXI I13"), 'CurrReport.Skip in the consumer after trigger');
    end;

    [Test]
    procedure I14_BreakBeforePre()
    begin
        Assert.AreEqual('T:a o< b e o> f  X:Head{ H=1 Line{ L=1 } } ', Save(Report::"RXI I14"), 'CurrReport.Break in the consumer before the pre trigger');
    end;

    [Test]
    procedure I16_OwnerIsTheReportsApp()
    begin
        Assert.AreEqual('T:c1 o1 d1 c2 o2 d2 c1 o1 d1 c2 o2 d2  X:Head{ H=1 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } Head{ H=2 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } ', Save(Report::"RXI I16"), 'the owner is an extension in the app of the report');
    end;

    [Test]
    procedure I17_OwnerAndConsumerInOneApp()
    begin
        Assert.AreEqual('T:c1 o1 d1 c2 o2 d2 c1 o1 d1 c2 o2 d2  X:Head{ H=1 Line{ L=1 } Itm{ N=1 C=10 } Itm{ N=2 C=20 } } Head{ H=2 Line{ L=1 } Itm{ N=1 C=10 } Itm{ N=2 C=20 } } ', Save(Report::"RXI I17"), 'owner and consumer are two extensions of one app');
    end;

    [Test]
    procedure I18_TwoOwnersInOneApp()
    begin
        Assert.AreEqual('T:cA oA cB oB  X:Head{ H=1 Line{ L=1 ItmA{ NA=1 CA=10 } } ItmB{ NB=1 CB=10 } } ', Save(Report::"RXI I18"), 'two owner extensions of one app, one consumer');
    end;

    [Test]
    procedure I19_TransitiveOwner()
    begin
        Assert.AreEqual('T:c o d  X:Head{ H=1 Line{ L=1 Itm{ N=1 C=10 } } } ', Save(Report::"RXI I19"), 'the consumer reaches the owner through another app');
    end;

    [Test]
    procedure I20_ThreeLevels()
    begin
        Assert.AreEqual('T:P2 D o Dn n  X:Head{ H=1 Line{ L=1 Itm{ N=1 C2=2 C3=3 Nest{ E=1 C4=4 } } } } ', Save(Report::"RXI I20"), 'three extensions of three apps on one added item');
    end;

    [Test]
    procedure I22_LinkReferenceToGrandparent()
    var
        Doc: Record "RXI Doc";
    begin
        Doc.DeleteAll();
        Insert(1, 0);
        Insert(2, 0);
        Insert(11, 1);
        Insert(21, 2);
        Assert.AreEqual('T: X:Head{ H=1 Loop{ P=1 Fi{ FiN=11 } Be{ BeN=11 } Line{ L=11 Un{ UnN=11 } } Af{ AfN=11 } La{ LaN=11 } } Loop{ P=2 Fi{ FiN=11 } Be{ BeN=11 } Line{ L=11 Un{ UnN=11 } } Af{ AfN=11 } La{ LaN=11 } } } Head{ H=2 Loop{ P=1 Fi{ FiN=21 } Be{ BeN=21 } Line{ L=21 Un{ UnN=21 } } Af{ AfN=21 } La{ LaN=21 } } Loop{ P=2 Fi{ FiN=21 } Be{ BeN=21 } Line{ L=21 Un{ UnN=21 } } Af{ AfN=21 } La{ LaN=21 } } } ', Save(Report::"RXI I22"), 'the added items link to an ancestor above their parent');
    end;

    // The ways to start a report whose extension modifies another extension's item: I5 writes a dataset, I15 is processing only.
    [Test]
    procedure S01_SaveAsOfVariable()
    var
        Store: Record "RXI Doc" temporary;
        Rep: Report "RXI I5";
        Target: OutStream;
        Source: InStream;
        Trace: Text;
    begin
        Log.Take();
        Store.Data.CreateOutStream(Target, TextEncoding::UTF8);
        Rep.SaveAs('', ReportFormat::Xml, Target);
        Trace := Log.Take();
        Store.Data.CreateInStream(Source, TextEncoding::UTF8);
        Assert.AreEqual('T:L a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f  X:Head{ H=1 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } Head{ H=2 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } ', StrSubstNo('T:%1 X:%2', Trace, Dump(Source)), 'SaveAs on a report variable');
    end;

    [Test]
    procedure S02_RunModalNoPage()
    var
        Rep: Report "RXI I15";
    begin
        Log.Take();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'RunModal on a variable without a request page');
    end;

    [Test]
    procedure S03_RunNoPage()
    var
        Rep: Report "RXI I15";
    begin
        Log.Take();
        Rep.UseRequestPage(false);
        Rep.Run();
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'Run on a variable without a request page');
    end;

    [Test]
    procedure S04_StaticRunModalNoPage()
    begin
        Log.Take();
        Report.RunModal(Report::"RXI I15", false);
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'Report.RunModal without a request page');
    end;

    [Test]
    procedure S05_StaticRunNoPage()
    begin
        Log.Take();
        Report.Run(Report::"RXI I15", false);
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'Report.Run without a request page');
    end;

    [Test]
    [HandlerFunctions('PageOk')]
    procedure S06_RunModalPageFilterOnItem()
    var
        Rep: Report "RXI I15";
    begin
        Log.Take();
        Rep.RunModal();
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'RunModal on a variable, request page closed with OK');
    end;

    [Test]
    [HandlerFunctions('PageOk')]
    procedure S07_RunPageFilterOnItem()
    var
        Rep: Report "RXI I15";
    begin
        Log.Take();
        Rep.Run();
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'Run on a variable, request page closed with OK');
    end;

    [Test]
    [HandlerFunctions('PageOk')]
    procedure S08_StaticRunModalPage()
    begin
        Log.Take();
        Report.RunModal(Report::"RXI I15");
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'Report.RunModal, request page closed with OK');
    end;

    [Test]
    [HandlerFunctions('PageOk')]
    procedure S09_StaticRunPage()
    begin
        Log.Take();
        Report.Run(Report::"RXI I15");
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'Report.Run, request page closed with OK');
    end;

    [Test]
    [HandlerFunctions('PageCancel')]
    procedure S10_RunModalPageCancel()
    var
        Rep: Report "RXI I15";
    begin
        Log.Take();
        Rep.RunModal();
        Assert.AreEqual('T:', 'T:' + Log.Take(), 'request page closed with Cancel');
    end;

    [Test]
    procedure S11_Execute()
    begin
        Log.Take();
        Report.Execute(Report::"RXI I15", '');
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Log.Take(), 'Report.Execute without parameters');
    end;

    [Test]
    [HandlerFunctions('PageOk')]
    procedure S12_RunRequestPageThenExecute()
    var
        Parameters: Text;
        Trace: Text;
    begin
        Log.Take();
        Parameters := Report.RunRequestPage(Report::"RXI I15");
        Report.Execute(Report::"RXI I15", Parameters);
        Trace := Log.Take();
        Assert.AreEqual('T:L a b[] o1 d o2 d o3 d f ', 'T:' + Trace, 'Report.Execute with the parameters of the request page');
        Assert.AreEqual('<DataItems><DataItem name="Head">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Line">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Itm">VERSION(1) SORTING(Field1)</DataItem></DataItems>', DataItemsOf(Parameters), 'the added item in the parameters text');
    end;

    [Test]
    [HandlerFunctions('PageSaveXml')]
    procedure S13_RunModalPageSaveAsXml()
    var
        Rep: Report "RXI I5";
    begin
        Log.Take();
        Rep.RunModal();
        Assert.AreEqual('T:L a o< b c1 o1 d1 c2 o2 d2 e o> f L a o< b c1 o1 d1 c2 o2 d2 e o> f ', 'T:' + Log.Take(), 'request page closed with SaveAsXml');
    end;

    [Test]
    procedure S14_SaveAsWithRecordRef()
    var
        Store: Record "RXI Doc" temporary;
        Number: Record Integer;
        Ref: RecordRef;
        Target: OutStream;
        Source: InStream;
        Trace: Text;
    begin
        Log.Take();
        Number.SetRange(Number, 2);
        Ref.GetTable(Number);
        Store.Data.CreateOutStream(Target, TextEncoding::UTF8);
        Report.SaveAs(Report::"RXI I5", '', ReportFormat::Xml, Target, Ref);
        Trace := Log.Take();
        Store.Data.CreateInStream(Source, TextEncoding::UTF8);
        Assert.AreEqual('T:L a o< b c1 o1 d1 c2 o2 d2 e o> f  X:Head{ H=2 Line{ L=1 Itm{ N=1 C=10 } Itm{ N=2 C=20 } } } ', StrSubstNo('T:%1 X:%2', Trace, Dump(Source)), 'Report.SaveAs with a RecordRef filtered on the top item');
    end;

    [RequestPageHandler]
    procedure PageOk(var RequestPage: TestRequestPage "RXI I15")
    begin
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageCancel(var RequestPage: TestRequestPage "RXI I15")
    begin
        RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PageSaveXml(var RequestPage: TestRequestPage "RXI I5")
    begin
        RequestPage.SaveAsXml(TemporaryPath() + 'rxi-params.xml', TemporaryPath() + 'rxi-data.xml');
    end;

    local procedure Insert(No: Integer; HeadNo: Integer)
    var
        Doc: Record "RXI Doc";
    begin
        Doc.No := No;
        Doc.HeadNo := HeadNo;
        Doc.Insert();
    end;

    // The trace of the triggers and the dataset of one SaveAs.
    local procedure Save(ReportId: Integer) Result: Text
    var
        Store: Record "RXI Doc" temporary;
        Target: OutStream;
        Source: InStream;
    begin
        Log.Take();
        Store.Data.CreateOutStream(Target, TextEncoding::UTF8);
        if not Report.SaveAs(ReportId, '', ReportFormat::Xml, Target) then
            exit('false ' + GetLastErrorText() + ' T:' + Log.Take());
        Store.Data.CreateInStream(Source, TextEncoding::UTF8);
        Result := 'T:' + Log.Take() + ' X:' + Dump(Source);
    end;

    local procedure DataItemsOf(Parameters: Text): Text
    var
        Start: Integer;
        Stop: Integer;
    begin
        Start := StrPos(Parameters, '<DataItems>');
        Stop := StrPos(Parameters, '</DataItems>');
        if (Start = 0) or (Stop = 0) then
            exit(Parameters);
        exit(CopyStr(Parameters, Start, Stop + StrLen('</DataItems>') - Start));
    end;

    local procedure Dump(var Source: InStream) Result: Text
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom(Source, Doc);
        Doc.GetRoot(Root);
        Walk(Root, Result);
    end;

    local procedure Walk(Parent: XmlElement; var Result: Text)
    var
        Node: XmlNode;
        Element: XmlElement;
        Name: XmlAttribute;
    begin
        foreach Node in Parent.GetChildNodes() do
            if Node.IsXmlElement() then begin
                Element := Node.AsXmlElement();
                case Element.LocalName() of
                    'Column', 'Label':
                        begin
                            Element.Attributes().Get('name', Name);
                            Result += Name.Value() + '=' + Element.InnerText() + ' ';
                        end;
                    'DataItem':
                        begin
                            Element.Attributes().Get('name', Name);
                            Result += Name.Value() + '{ ';
                            Walk(Element, Result);
                            Result += '} ';
                        end;
                    else
                        Walk(Element, Result);
                end;
            end;
    end;
}
