// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enableexternalimages-property
// Scope: in-scope
// Fixtures used: LT RLP Log (56600), LT RLP Routes (56601), LT RLP Blob (table 56600)
// Facts: reports for the tests of LtRlpRenderTests.al. LT RLP A <kind> On/Off: one report with EnableExternalImages = true and one without,
//   for four layout shapes (no layout, an RDLCLayout property, a rendering section with an RDLC layout, ProcessingOnly). LT RLP C <shape>:
//   a report without layout and report extensions that set a layout property and have their own OnPreReport and OnPostReport triggers.
// local object: reports and report extensions of the tests.
// BC versions: 27-29

report 56610 "LT RLP A NoLayout On"
{
    UsageCategory = None;
    UseRequestPage = false;
    EnableExternalImages = true;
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

report 56611 "LT RLP A NoLayout Off"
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

report 56612 "LT RLP A RdlcProp On"
{
    UsageCategory = None;
    UseRequestPage = false;
    EnableExternalImages = true;
    RDLCLayout = './reports/runtime/layout-props/LtRlpARdlcPropOn.rdlc';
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

report 56613 "LT RLP A RdlcProp Off"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/runtime/layout-props/LtRlpARdlcPropOff.rdlc';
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

report 56614 "LT RLP A Rendering On"
{
    UsageCategory = None;
    UseRequestPage = false;
    EnableExternalImages = true;
    DefaultRenderingLayout = RLayout;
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
        layout(RLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/runtime/layout-props/LtRlpARenderingOn.rdlc';
            Caption = 'RLayout caption';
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

report 56615 "LT RLP A Rendering Off"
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
            trigger OnAfterGetRecord()
            begin
                Log.Add('Row');
            end;
        }
    }
    rendering
    {
        layout(RLayout)
        {
            Type = RDLC;
            LayoutFile = './reports/runtime/layout-props/LtRlpARenderingOff.rdlc';
            Caption = 'RLayout caption';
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

report 56616 "LT RLP A ProcOnly On"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;
    EnableExternalImages = true;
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

report 56617 "LT RLP A ProcOnly Off"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;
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

report 56618 "LT RLP C NoneXR"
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

reportextension 56700 "LT RLP C NoneXR X1" extends "LT RLP C NoneXR"
{
    RDLCLayout = './reports/runtime/layout-props/LtRlpCNoneXRX1.rdlc';
    trigger OnPreReport()
    begin
        Log.Add('XPre');
    end;
    trigger OnPostReport()
    begin
        Log.Add('XPost');
    end;
    var
        Log: Codeunit "LT RLP Log";
}

report 56619 "LT RLP C NoneXW"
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

reportextension 56701 "LT RLP C NoneXW X1" extends "LT RLP C NoneXW"
{
    WordLayout = './reports/runtime/layout-props/LtRlpCNoneXWX1.docx';
    trigger OnPreReport()
    begin
        Log.Add('XPre');
    end;
    trigger OnPostReport()
    begin
        Log.Add('XPost');
    end;
    var
        Log: Codeunit "LT RLP Log";
}

report 56620 "LT RLP C NoneXX"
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

reportextension 56702 "LT RLP C NoneXX X1" extends "LT RLP C NoneXX"
{
    ExcelLayout = './reports/runtime/layout-props/LtRlpCNoneXXX1.xlsx';
    trigger OnPreReport()
    begin
        Log.Add('XPre');
    end;
    trigger OnPostReport()
    begin
        Log.Add('XPost');
    end;
    var
        Log: Codeunit "LT RLP Log";
}

report 56621 "LT RLP C NoneXNoProp"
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

reportextension 56703 "LT RLP C NoneXNoProp X1" extends "LT RLP C NoneXNoProp"
{
    trigger OnPreReport()
    begin
        Log.Add('XPre');
    end;
    trigger OnPostReport()
    begin
        Log.Add('XPost');
    end;
    var
        Log: Codeunit "LT RLP Log";
}

report 56622 "LT RLP C RdlcXR"
{
    UsageCategory = None;
    UseRequestPage = false;
    RDLCLayout = './reports/runtime/layout-props/LtRlpCRdlcXRBase.rdlc';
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

reportextension 56704 "LT RLP C RdlcXR X1" extends "LT RLP C RdlcXR"
{
    RDLCLayout = './reports/runtime/layout-props/LtRlpCRdlcXRX1.rdlc';
    trigger OnPreReport()
    begin
        Log.Add('XPre');
    end;
    trigger OnPostReport()
    begin
        Log.Add('XPost');
    end;
    var
        Log: Codeunit "LT RLP Log";
}

report 56623 "LT RLP C NoneX2R"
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

reportextension 56705 "LT RLP C NoneX2R X1" extends "LT RLP C NoneX2R"
{
    RDLCLayout = './reports/runtime/layout-props/LtRlpCNoneX2RX1.rdlc';
    trigger OnPreReport()
    begin
        Log.Add('XPre');
    end;
    trigger OnPostReport()
    begin
        Log.Add('XPost');
    end;
    var
        Log: Codeunit "LT RLP Log";
}

reportextension 56706 "LT RLP C NoneX2R X2" extends "LT RLP C NoneX2R"
{
    RDLCLayout = './reports/runtime/layout-props/LtRlpCNoneX2RX2.rdlc';
    trigger OnPreReport()
    begin
        Log.Add('XPre');
    end;
    trigger OnPostReport()
    begin
        Log.Add('XPost');
    end;
    var
        Log: Codeunit "LT RLP Log";
}

