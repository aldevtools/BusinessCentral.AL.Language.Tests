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

// Reports with a rendering section and reports whose layout property names a file that does not exist. The LtRlpMissing*
// files are not part of the repository on purpose: the compiler generates them. Do not add them.

report 56770 "LT RLP H Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRlpHRdlcRendRdlc;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(LtRlpHRdlcRendRdlc) { Type = RDLC; LayoutFile = './reports/extensions/layout-list/LtRlpHRdlcRendRdlcFile.rdlc'; }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56790 "LT RLP H Rdlc X1" extends "LT RLP H Rdlc"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpHRdlcX1Rdlc.rdlc';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56771 "LT RLP H RdlcXW"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRlpHRdlcXWRendRdlc;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(LtRlpHRdlcXWRendRdlc) { Type = RDLC; LayoutFile = './reports/extensions/layout-list/LtRlpHRdlcXWRendRdlcFile.rdlc'; }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56791 "LT RLP H RdlcXW X1" extends "LT RLP H RdlcXW"
{
    WordLayout = './reports/extensions/layout-list/LtRlpHRdlcXWX1Word.docx';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56772 "LT RLP H Word"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRlpHWordRendWord;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(LtRlpHWordRendWord) { Type = Word; LayoutFile = './reports/extensions/layout-list/LtRlpHWordRendWordFile.docx'; }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56792 "LT RLP H Word X1" extends "LT RLP H Word"
{
    WordLayout = './reports/extensions/layout-list/LtRlpHWordX1Word.docx';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56773 "LT RLP H Excel"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRlpHExcelRendExcel;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(LtRlpHExcelRendExcel) { Type = Excel; LayoutFile = './reports/extensions/layout-list/LtRlpHExcelRendExcelFile.xlsx'; }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56793 "LT RLP H Excel X1" extends "LT RLP H Excel"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpHExcelX1Excel.xlsx';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56774 "LT RLP H All"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRlpHAllRendRdlc;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(LtRlpHAllRendRdlc) { Type = RDLC; LayoutFile = './reports/extensions/layout-list/LtRlpHAllRendRdlcFile.rdlc'; }
        layout(LtRlpHAllRendWord) { Type = Word; LayoutFile = './reports/extensions/layout-list/LtRlpHAllRendWordFile.docx'; }
        layout(LtRlpHAllRendExcel) { Type = Excel; LayoutFile = './reports/extensions/layout-list/LtRlpHAllRendExcelFile.xlsx'; }
        layout(LtRlpHAllRendCustom) { Type = Custom; LayoutFile = './reports/extensions/layout-list/LtRlpHAllCustom.txt'; MimeType = 'Text/Plain'; }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56794 "LT RLP H All X1" extends "LT RLP H All"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpHAllX1Rdlc.rdlc';
    WordLayout = './reports/extensions/layout-list/LtRlpHAllX1Word.docx';
    ExcelLayout = './reports/extensions/layout-list/LtRlpHAllX1Excel.xlsx';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56775 "LT RLP H TwoMixed"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRlpHTwoMixedRendWord;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(LtRlpHTwoMixedRendWord) { Type = Word; LayoutFile = './reports/extensions/layout-list/LtRlpHTwoMixedRendWordFile.docx'; }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56795 "LT RLP H TwoMixed X1" extends "LT RLP H TwoMixed"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpHTwoMixedX1Rdlc.rdlc';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

reportextension 56796 "LT RLP H TwoMixed X2" extends "LT RLP H TwoMixed"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpHTwoMixedX2Excel.xlsx';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56776 "LT RLP H TwoRdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRlpHTwoRdlcRendRdlc;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(LtRlpHTwoRdlcRendRdlc) { Type = RDLC; LayoutFile = './reports/extensions/layout-list/LtRlpHTwoRdlcRendRdlcFile.rdlc'; }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56797 "LT RLP H TwoRdlc X1" extends "LT RLP H TwoRdlc"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpHTwoRdlcX1Rdlc.rdlc';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

reportextension 56798 "LT RLP H TwoRdlc X2" extends "LT RLP H TwoRdlc"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpHTwoRdlcX2Rdlc.rdlc';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56777 "LT RLP Miss BaseRdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/extensions/layout-list/LtRlpMissingBaseRdlc.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

report 56778 "LT RLP Miss ExtRdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56799 "LT RLP Miss ExtRdlc X1" extends "LT RLP Miss ExtRdlc"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpMissingExtRdlc.rdlc';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56779 "LT RLP Miss BaseWord"
{
    UsageCategory = None;
    UseRequestPage = false;
    WordLayout = './reports/extensions/layout-list/LtRlpMissingBaseWord.docx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

report 56780 "LT RLP Miss ExtWord"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56800 "LT RLP Miss ExtWord X1" extends "LT RLP Miss ExtWord"
{
    WordLayout = './reports/extensions/layout-list/LtRlpMissingExtWord.docx';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56781 "LT RLP Miss BaseExcel"
{
    UsageCategory = None;
    UseRequestPage = false;
    ExcelLayout = './reports/extensions/layout-list/LtRlpMissingBaseExcel.xlsx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

report 56782 "LT RLP Miss ExtExcel"
{
    UsageCategory = None;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56801 "LT RLP Miss ExtExcel X1" extends "LT RLP Miss ExtExcel"
{
    ExcelLayout = './reports/extensions/layout-list/LtRlpMissingExtExcel.xlsx';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

report 56788 "LT RLP Miss BothRdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/extensions/layout-list/LtRlpMissingBothBaseRdlc.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT RLP List Log";
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('Pre');
    end;
}

reportextension 56809 "LT RLP Miss BothRdlc X1" extends "LT RLP Miss BothRdlc"
{
    RDLCLayout = './reports/extensions/layout-list/LtRlpMissingBothXRdlc.rdlc';

    trigger OnPreReport()
    var
        Log: Codeunit "LT RLP List Log";
    begin
        Log.Add('X');
    end;
}

// Own log and run routes of the layout list cells: "LT RLP Log" is SingleInstance and belongs to the render tests
// (.github/scripts/check-singleinstance-fixture-owners.py).
codeunit 95905 "LT RLP List Log"
{
    SingleInstance = true;

    var
        Items: Text;

    procedure Add(Item: Text)
    begin
        if Items <> '' then
            Items += ',';
        Items += Item;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Items;
        Items := '';
        exit(Result);
    end;
}

codeunit 95906 "LT RLP List Routes"
{
    var
        Log: Codeunit "LT RLP List Log";

    // The outcome of one route (2 RunModal, 5 SaveAs Pdf, 6 SaveAs Word), in the text form of "LT RLP Routes".One.
    procedure One(ReportId: Integer; Route: Integer): Text
    var
        Size: Integer;
        Outcome: Text;
    begin
        Log.Take();
        ClearLastError();
        if TryRoute(ReportId, Route, Size) then
            Outcome := 'ok'
        else
            Outcome := 'error:' + GetLastErrorText().Replace(Format(ReportId, 0, 9), '<id>') + '|' + GetLastErrorCode();
        ClearLastError();
        if Size >= 0 then
            Outcome += ' size>0=' + Format(Size > 0);
        exit(Outcome + ' log=' + Log.Take());
    end;

    [TryFunction]
    local procedure TryRoute(ReportId: Integer; Route: Integer; var Size: Integer)
    var
        Blob: Record "LT RLP Blob" temporary;
        OutS: OutStream;
    begin
        Size := -1;
        if Route = 2 then begin
            Report.RunModal(ReportId);
            exit;
        end;
        Blob.Data.CreateOutStream(OutS);
        case Route of
            5:
                Report.SaveAs(ReportId, '', ReportFormat::Pdf, OutS);
            6:
                Report.SaveAs(ReportId, '', ReportFormat::Word, OutS);
        end;
        Blob.Insert();
        Blob.CalcFields(Data);
        Size := Blob.Data.Length();
    end;
}
