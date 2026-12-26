// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: codeunit SFE Log (80235); used by test codeunit 80240 (SFESaveAsNoTopRowTests.Codeunit.al)
// Facts: a document header and its lines, and four reports with the same data items: a header item with a view on one document type, a linked line
//   item and two Integer items. The AL compiler generated the layout files.
// BC versions: 27 - 29

table 80233 "SFE Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Document Type"; Integer) { }
        field(2; "No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Document Type", "No.") { Clustered = true; }
    }
}

table 80234 "SFE Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Document Type"; Integer) { }
        field(2; "Document No."; Code[20]) { }
        field(3; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Document Type", "Document No.", "Line No.") { Clustered = true; }
    }
}

// local object: the shape of a standard order print: three Word layouts, OnInitReport, OnPostReport, a request page with SaveValues, triggers in the items; the declaration of the report is what the tests check.
report 80236 "SFE Order"
{
    UsageCategory = None;
    DefaultRenderingLayout = SfeOrder1;
    WordMergeDataItem = Head;

    dataset
    {
        dataitem(Head; "SFE Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(1));
            column(HeadNo; "No.") { }
            dataitem(Line; "SFE Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");
                column(LineNo; "Line No.") { }
                trigger OnPreDataItem()
                begin
                    Log.Add('Line.Pre');
                end;
                trigger OnAfterGetRecord()
                begin
                    Log.Add('Line.Get');
                end;
            }
            dataitem(Totals; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalsNo; Number) { }
                trigger OnAfterGetRecord()
                begin
                    Log.Add('Totals.Get');
                end;
            }
            dataitem(Vat; Integer)
            {
                DataItemTableView = sorting(Number);
                column(VatNo; Number) { }
                trigger OnPreDataItem()
                begin
                    Log.Add('Vat.Pre');
                    CurrReport.Break();
                end;
            }
            trigger OnPreDataItem()
            begin
                Log.Add('Head.Pre');
            end;
            trigger OnAfterGetRecord()
            begin
                Log.Add('Head.Get');
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(ShowFld; Show)
                {
                    ApplicationArea = All;
                    Caption = 'Show';
                    ToolTip = 'Specifies a value the report does not read.';
                }
            }
        }

        trigger OnInit()
        begin
            Log.Add('RequestPage.Init');
        end;
    }

    rendering
    {
        layout(SfeOrder1)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/SfeOrder1.docx';
        }
        layout(SfeOrder2)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/SfeOrder2.docx';
        }
        layout(SfeOrder3)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/SfeOrder3.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    var
        Log: Codeunit "SFE Log";
        Show: Boolean;
}

// local object: the same items and triggers with one Word layout, no OnInitReport and no request page; the declaration of the report is what the tests check.
report 80237 "SFE Trig"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = SfeTrig;

    dataset
    {
        dataitem(Head; "SFE Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(1));
            column(HeadNo; "No.") { }
            dataitem(Line; "SFE Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");
                column(LineNo; "Line No.") { }
                trigger OnPreDataItem()
                begin
                    Log.Add('Line.Pre');
                end;
                trigger OnAfterGetRecord()
                begin
                    Log.Add('Line.Get');
                end;
            }
            dataitem(Totals; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalsNo; Number) { }
                trigger OnAfterGetRecord()
                begin
                    Log.Add('Totals.Get');
                end;
            }
            dataitem(Vat; Integer)
            {
                DataItemTableView = sorting(Number);
                column(VatNo; Number) { }
                trigger OnPreDataItem()
                begin
                    Log.Add('Vat.Pre');
                    CurrReport.Break();
                end;
            }
            trigger OnPreDataItem()
            begin
                Log.Add('Head.Pre');
            end;
            trigger OnAfterGetRecord()
            begin
                Log.Add('Head.Get');
            end;
        }
    }

    rendering
    {
        layout(SfeTrig)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/SfeTrig.docx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    var
        Log: Codeunit "SFE Log";
}

// local object: the same items with one Word layout and no trigger at all; the declaration of the report is what the tests check.
report 80238 "SFE Plain"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = SfePlain;

    dataset
    {
        dataitem(Head; "SFE Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(1));
            column(HeadNo; "No.") { }
            dataitem(Line; "SFE Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");
                column(LineNo; "Line No.") { }
            }
            dataitem(Totals; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalsNo; Number) { }
            }
            dataitem(Vat; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(VatNo; Number) { }
            }
        }
    }

    rendering
    {
        layout(SfePlain)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/SfePlain.docx';
        }
    }
}

// local object: the declaration of SFE Order with one RDLC layout; the declaration of the report is what the tests check.
report 80239 "SFE Rdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = SfeRdlc;

    dataset
    {
        dataitem(Head; "SFE Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(1));
            column(HeadNo; "No.") { }
            dataitem(Line; "SFE Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");
                column(LineNo; "Line No.") { }
                trigger OnPreDataItem()
                begin
                    Log.Add('Line.Pre');
                end;
                trigger OnAfterGetRecord()
                begin
                    Log.Add('Line.Get');
                end;
            }
            dataitem(Totals; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalsNo; Number) { }
                trigger OnAfterGetRecord()
                begin
                    Log.Add('Totals.Get');
                end;
            }
            dataitem(Vat; Integer)
            {
                DataItemTableView = sorting(Number);
                column(VatNo; Number) { }
                trigger OnPreDataItem()
                begin
                    Log.Add('Vat.Pre');
                    CurrReport.Break();
                end;
            }
            trigger OnPreDataItem()
            begin
                Log.Add('Head.Pre');
            end;
            trigger OnAfterGetRecord()
            begin
                Log.Add('Head.Get');
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(ShowFld; Show)
                {
                    ApplicationArea = All;
                    Caption = 'Show';
                    ToolTip = 'Specifies a value the report does not read.';
                }
            }
        }

        trigger OnInit()
        begin
            Log.Add('RequestPage.Init');
        end;
    }

    rendering
    {
        layout(SfeRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/SfeRdlc.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    var
        Log: Codeunit "SFE Log";
        Show: Boolean;
}
