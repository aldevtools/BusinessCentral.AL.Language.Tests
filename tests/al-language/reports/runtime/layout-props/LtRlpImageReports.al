// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enableexternalimages-property
// Scope: in-scope
// Fixtures used: LT RLP Log (95900)
// Facts: reports for the tests of LtRlpRenderTests.al. LT RLP D <kind> On/Off: one report with EnableExternalImages = true and one without,
//   for a WordLayout property, an ExcelLayout property, a rendering section with a Word and an Excel layout, an RDLC layout with an external
//   image item (the image URL is not reachable), and the same RDLC layout with the request page shown.
// local object: reports of the tests.
// BC versions: 27-29

report 56670 "LT RLP D WordProp On"
{
    UsageCategory = None;
    UseRequestPage = false;
    EnableExternalImages = true;
    WordLayout = './reports/runtime/layout-props/LtRlpDWordPropOn.docx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
}

report 56671 "LT RLP D WordProp Off"
{
    UsageCategory = None;
    UseRequestPage = false;
    WordLayout = './reports/runtime/layout-props/LtRlpDWordPropOff.docx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
}

report 56672 "LT RLP D ExcelProp On"
{
    UsageCategory = None;
    UseRequestPage = false;
    EnableExternalImages = true;
    ExcelLayout = './reports/runtime/layout-props/LtRlpDExcelPropOn.xlsx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
}

report 56673 "LT RLP D ExcelProp Off"
{
    UsageCategory = None;
    UseRequestPage = false;
    ExcelLayout = './reports/runtime/layout-props/LtRlpDExcelPropOff.xlsx';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
}

report 56674 "LT RLP D WordExcel On"
{
    UsageCategory = None;
    UseRequestPage = false;
    EnableExternalImages = true;
    DefaultRenderingLayout = WordLayoutOfRendering;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(WordLayoutOfRendering) { Type = Word; LayoutFile = './reports/runtime/layout-props/LtRlpDWordExcelOnW.docx'; }
        layout(ExcelLayoutOfRendering) { Type = Excel; LayoutFile = './reports/runtime/layout-props/LtRlpDWordExcelOnX.xlsx'; }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
}

report 56675 "LT RLP D WordExcel Off"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = WordLayoutOfRendering;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(WordLayoutOfRendering) { Type = Word; LayoutFile = './reports/runtime/layout-props/LtRlpDWordExcelOffW.docx'; }
        layout(ExcelLayoutOfRendering) { Type = Excel; LayoutFile = './reports/runtime/layout-props/LtRlpDWordExcelOffX.xlsx'; }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
}

report 56676 "LT RLP D Image On"
{
    UsageCategory = None;
    UseRequestPage = false;
    EnableExternalImages = true;
    RDLCLayout = './reports/runtime/layout-props/LtRlpDImageOn.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            column(ImageUrl; ImageUrl) { }
            trigger OnAfterGetRecord()
            begin
                ImageUrl := 'http://127.0.0.1:9/none.png';
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
        ImageUrl: Text;
}

report 56677 "LT RLP D Image Off"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/runtime/layout-props/LtRlpDImageOff.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            column(ImageUrl; ImageUrl) { }
            trigger OnAfterGetRecord()
            begin
                ImageUrl := 'http://127.0.0.1:9/none.png';
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
        ImageUrl: Text;
}

report 56678 "LT RLP D Page On"
{
    UsageCategory = None;
    EnableExternalImages = true;
    RDLCLayout = './reports/runtime/layout-props/LtRlpDPageOn.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            column(ImageUrl; ImageUrl) { }
            trigger OnAfterGetRecord()
            begin
                ImageUrl := 'http://127.0.0.1:9/none.png';
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
        ImageUrl: Text;
}

report 56679 "LT RLP D Page Off"
{
    UsageCategory = None;
    RDLCLayout = './reports/runtime/layout-props/LtRlpDPageOff.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(Number; Number) { }
            column(ImageUrl; ImageUrl) { }
            trigger OnAfterGetRecord()
            begin
                ImageUrl := 'http://127.0.0.1:9/none.png';
                Log.Add('Row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Post');
    end;

    var
        Log: Codeunit "LT RLP Log";
        ImageUrl: Text;
}
