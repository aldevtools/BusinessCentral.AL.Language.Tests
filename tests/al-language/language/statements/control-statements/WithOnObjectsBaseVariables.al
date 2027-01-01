// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures used: WithOnObjectsThisFixtures.al, the objects below, test codeunit 86115, Library Assert
// Probe: measured on a BC 28.5 service tier with a standalone app; every expected value is what that tier produced.
// Facts: a protected variable of the base page or report works as a "with" subject in a page extension or report
// extension, and a member of it wins over a local of the extension procedure.
// Not measured: a base variable of another app; other BC versions.
page 86111 "WOBBasePage"
{
    layout
    {
        area(Content)
        {
        }
    }

    protected var
        BList: List of [Integer];
        BPage: Page "WOBThisPage";
        BCu: Codeunit "WOBThisOuter";
        BTP: TestPage "WOBThisPage";
        BIface: Interface "WOBElem";
        BRec: Record "WOBThisRow";
        BText: Text;
        BJson: JsonObject;
}

pageextension 86110 "WOBBasePageExt" extends "WOBBasePage"
{
    procedure XList(): Text
    var
        Count: Integer;
        R: Integer;
    begin
        Count := 99;
        with BList do begin
            Add(5);
            Add(6);
            R := Count;
        end;
        exit(Format(R) + '/' + Format(BList.Count()) + '/' + Format(Count));
    end;

    procedure XPage(): Text
    begin
        with BPage do
            SetNum(4);
        exit(Format(BPage.GetNum()));
    end;

    procedure XCu(): Text
    var
        R: Integer;
    begin
        with BCu do begin
            SetNum(8);
            R := GetNum();
        end;
        exit(Format(R) + '/' + Format(BCu.GetNum()));
    end;

    procedure XTestPage(): Text
    var
        R: Text;
    begin
        with BTP do begin
            OpenEdit();
            NameCtl.SetValue('typed');
            R := NameCtl.Value();
            Close();
        end;
        exit(R);
    end;

    procedure XIface(): Text
    var
        Impl: Codeunit "WOBElemImpl";
    begin
        BIface := Impl;
        with BIface do
            SetNum(3);
        exit(Format(Impl.GetNum()));
    end;

    procedure XRecord(): Text
    begin
        with BRec do
            Name := 'rec';
        exit(BRec.Name);
    end;

    procedure XText(): Text
    var
        R: Text;
    begin
        BText := 'abc';
        with BText do
            R := ToUpper();
        exit(R);
    end;

    procedure XJson(): Text
    begin
        with BJson do
            Add('k', 1);
        exit(Format(BJson.Contains('k')));
    end;
}

report 86111 "WOBBaseReport"
{
    ProcessingOnly = true;

    protected var
        BList: List of [Integer];
        BPage: Page "WOBThisPage";
        BCu: Codeunit "WOBThisOuter";
        BTP: TestPage "WOBThisPage";
}

reportextension 86110 "WOBBaseReportExt" extends "WOBBaseReport"
{
    procedure XList(): Text
    var
        Count: Integer;
        R: Integer;
    begin
        Count := 99;
        with BList do begin
            Add(5);
            Add(6);
            R := Count;
        end;
        exit(Format(R) + '/' + Format(BList.Count()) + '/' + Format(Count));
    end;

    procedure XPage(): Text
    begin
        with BPage do
            SetNum(4);
        exit(Format(BPage.GetNum()));
    end;

    procedure XCu(): Text
    var
        R: Integer;
    begin
        with BCu do begin
            SetNum(8);
            R := GetNum();
        end;
        exit(Format(R) + '/' + Format(BCu.GetNum()));
    end;

    procedure XTestPage(): Text
    var
        R: Text;
    begin
        with BTP do begin
            OpenEdit();
            NameCtl.SetValue('typed');
            R := NameCtl.Value();
            Close();
        end;
        exit(R);
    end;
}

codeunit 86115 "WOBBaseVars"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure V01_PageExtensionList()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('2/2/99', P.XList(), 'V01');
    end;

    [Test]
    procedure V02_PageExtensionPage()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('4', P.XPage(), 'V02');
    end;

    [Test]
    procedure V03_PageExtensionCodeunit()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('8/8', P.XCu(), 'V03');
    end;

    [Test]
    procedure V04_PageExtensionTestPage()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('typed', P.XTestPage(), 'V04');
    end;

    [Test]
    procedure V05_PageExtensionInterface()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('3', P.XIface(), 'V05');
    end;

    [Test]
    procedure V06_PageExtensionRecord()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('rec', P.XRecord(), 'V06');
    end;

    [Test]
    procedure V07_PageExtensionText()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('ABC', P.XText(), 'V07');
    end;

    [Test]
    procedure V08_PageExtensionJsonObject()
    var
        P: Page "WOBBasePage";
    begin
        Assert.AreEqual('Yes', P.XJson(), 'V08');
    end;

    [Test]
    procedure V09_ReportExtensionList()
    var
        R: Report "WOBBaseReport";
    begin
        Assert.AreEqual('2/2/99', R.XList(), 'V09');
    end;

    [Test]
    procedure V10_ReportExtensionPage()
    var
        R: Report "WOBBaseReport";
    begin
        Assert.AreEqual('4', R.XPage(), 'V10');
    end;

    [Test]
    procedure V11_ReportExtensionCodeunit()
    var
        R: Report "WOBBaseReport";
    begin
        Assert.AreEqual('8/8', R.XCu(), 'V11');
    end;

    [Test]
    procedure V12_ReportExtensionTestPage()
    var
        R: Report "WOBBaseReport";
    begin
        Assert.AreEqual('typed', R.XTestPage(), 'V12');
    end;
}
