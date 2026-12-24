// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-rdlclayout-property
// Scope: in-scope
// Fixtures used: own layout files in this folder (copies of corpus layouts; one file per layout property, because the compiler rewrites a layout file for every reference)
// Facts: reports without a dataset trigger and report extensions that set RDLCLayout, WordLayout or ExcelLayout, for the tests of LtRlpLayoutListTests.al.
//   Each layout property names its own file (a file that many objects name makes the compiler fail with "Root element is missing" for RDLC and "Central Directory corrupt" for Word).
// local object: reports and report extensions of the tests.
// BC versions: 27-29

report 56630 "LT RLP B NoneAlone"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

report 56631 "LT RLP B RdlcAlone"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlcAloneBase.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

report 56632 "LT RLP B WordAlone"
{
    UsageCategory = None;
    UseRequestPage = false;
    WordLayout = './reports/extensions/layout-list/LtRlpBWordAloneBase.docx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

report 56633 "LT RLP B ExcelAlone"
{
    UsageCategory = None;
    UseRequestPage = false;
    ExcelLayout = './reports/extensions/layout-list/LtRlpBExcelAloneBase.xlsx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

report 56634 "LT RLP B RenderAlone"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RLayout;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
    rendering
    {
        layout(RLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/extensions/layout-list/LtRlpBRenderAloneBase.rdlc';
            Caption = 'RLayout caption';
        }
    }
}

report 56635 "LT RLP B RdlcXR"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlcXRBase.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56720 "LT RLP B RdlcXR X1" extends "LT RLP B RdlcXR"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlcXR1.rdlc';
}

report 56636 "LT RLP B WordXW"
{
    UsageCategory = None;
    UseRequestPage = false;
    WordLayout = './reports/extensions/layout-list/LtRlpBWordXWBase.docx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56721 "LT RLP B WordXW X1" extends "LT RLP B WordXW"
{
    WordLayout = './reports/extensions/layout-list/LtRlpBWordXWX1.docx';
}

report 56637 "LT RLP B ExcelXX"
{
    UsageCategory = None;
    UseRequestPage = false;
    ExcelLayout = './reports/extensions/layout-list/LtRlpBExcelXXBase.xlsx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56722 "LT RLP B ExcelXX X1" extends "LT RLP B ExcelXX"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpBExcelXXX1.xlsx';
}

report 56638 "LT RLP B RdlcXW"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlcXWBase.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56723 "LT RLP B RdlcXW X1" extends "LT RLP B RdlcXW"
{
    WordLayout = './reports/extensions/layout-list/LtRlpBRdlcXWX1.docx';
}

report 56639 "LT RLP B WordXX"
{
    UsageCategory = None;
    UseRequestPage = false;
    WordLayout = './reports/extensions/layout-list/LtRlpBWordXXBase.docx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56724 "LT RLP B WordXX X1" extends "LT RLP B WordXX"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpBWordXXX1.xlsx';
}

report 56640 "LT RLP B ExcelXR"
{
    UsageCategory = None;
    UseRequestPage = false;
    ExcelLayout = './reports/extensions/layout-list/LtRlpBExcelXRBase.xlsx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56725 "LT RLP B ExcelXR X1" extends "LT RLP B ExcelXR"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBExcelXR0.rdlc';
}

report 56641 "LT RLP B RenderXR"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RLayout;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
    rendering
    {
        layout(RLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/extensions/layout-list/LtRlpBRenderXRBase.rdlc';
            Caption = 'RLayout caption';
        }
    }
}

reportextension 56726 "LT RLP B RenderXR X1" extends "LT RLP B RenderXR"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRenderXR1.rdlc';
}

report 56642 "LT RLP B RenderXW"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RLayout;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
    rendering
    {
        layout(RLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/extensions/layout-list/LtRlpBRenderXWBase.rdlc';
            Caption = 'RLayout caption';
        }
    }
}

reportextension 56727 "LT RLP B RenderXW X1" extends "LT RLP B RenderXW"
{
    WordLayout = './reports/extensions/layout-list/LtRlpBRenderXWX1.docx';
}

report 56643 "LT RLP B RenderXX"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RLayout;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
    rendering
    {
        layout(RLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/extensions/layout-list/LtRlpBRenderXXBase.rdlc';
            Caption = 'RLayout caption';
        }
    }
}

reportextension 56728 "LT RLP B RenderXX X1" extends "LT RLP B RenderXX"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpBRenderXXX1.xlsx';
}

report 56644 "LT RLP B None2R"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56729 "LT RLP B None2R X1" extends "LT RLP B None2R"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBNone2R0.rdlc';
}

reportextension 56730 "LT RLP B None2R X2" extends "LT RLP B None2R"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBNone2R1.rdlc';
}

report 56645 "LT RLP B None2RW"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56731 "LT RLP B None2RW X1" extends "LT RLP B None2RW"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBNone2RW0.rdlc';
}

reportextension 56732 "LT RLP B None2RW X2" extends "LT RLP B None2RW"
{
    WordLayout = './reports/extensions/layout-list/LtRlpBNone2RWX2.docx';
}

report 56646 "LT RLP B None3RWX"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56733 "LT RLP B None3RWX X1" extends "LT RLP B None3RWX"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBNone3RWX0.rdlc';
}

reportextension 56734 "LT RLP B None3RWX X2" extends "LT RLP B None3RWX"
{
    WordLayout = './reports/extensions/layout-list/LtRlpBNone3RWXX2.docx';
}

reportextension 56735 "LT RLP B None3RWX X3" extends "LT RLP B None3RWX"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpBNone3RWXX3.xlsx';
}

report 56647 "LT RLP B None3R"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56736 "LT RLP B None3R X1" extends "LT RLP B None3R"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBNone3R0.rdlc';
}

reportextension 56737 "LT RLP B None3R X2" extends "LT RLP B None3R"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBNone3R1.rdlc';
}

reportextension 56738 "LT RLP B None3R X3" extends "LT RLP B None3R"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBNone3R2.rdlc';
}

report 56648 "LT RLP B Rdlc2R"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlc2RBase.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56739 "LT RLP B Rdlc2R X1" extends "LT RLP B Rdlc2R"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlc2R1.rdlc';
}

reportextension 56740 "LT RLP B Rdlc2R X2" extends "LT RLP B Rdlc2R"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlc2R2.rdlc';
}

report 56649 "LT RLP B OneXTwoProps"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56741 "LT RLP B OneXTwoProps X1" extends "LT RLP B OneXTwoProps"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBOneXTwoProps0.rdlc';
    WordLayout = './reports/extensions/layout-list/LtRlpBOneXTwoPropsW.docx';
}

report 56650 "LT RLP B OneXThreeProps"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56742 "LT RLP B OneXThreeProps X1" extends "LT RLP B OneXThreeProps"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBOneXThreeProps0.rdlc';
    WordLayout = './reports/extensions/layout-list/LtRlpBOneXThreePropsW.docx';
    ExcelLayout = './reports/extensions/layout-list/LtRlpBOneXThreePropsX.xlsx';
}

report 56651 "LT RLP B Order"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56743 "LT RLP B Order Z" extends "LT RLP B Order"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpBOrderLate.xlsx';
}

reportextension 56744 "LT RLP B Order A" extends "LT RLP B Order"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpBOrderEarly.xlsx';
}

report 56652 "LT RLP B WordXR"
{
    UsageCategory = None;
    UseRequestPage = false;
    WordLayout = './reports/extensions/layout-list/LtRlpBWordXRBase.docx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56745 "LT RLP B WordXR X1" extends "LT RLP B WordXR"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpBWordXRX1.rdlc';
}

report 56653 "LT RLP B RdlcXX"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/extensions/layout-list/LtRlpBRdlcXXBase.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56746 "LT RLP B RdlcXX X1" extends "LT RLP B RdlcXX"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpBRdlcXXX1.xlsx';
}

report 56654 "LT RLP B ExcelXW"
{
    UsageCategory = None;
    UseRequestPage = false;
    ExcelLayout = './reports/extensions/layout-list/LtRlpBExcelXWBase.xlsx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
        }
    }
}

reportextension 56747 "LT RLP B ExcelXW X1" extends "LT RLP B ExcelXW"
{
    WordLayout = './reports/extensions/layout-list/LtRlpBExcelXWX1.docx';
}
