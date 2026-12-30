// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible)
// Fixtures used: virtual Integer table, RPT Dependency Trace (codeunit 61134), ReportNestedAddedItemsLayout.rdl
// BC versions: 27.5+
//
// Two reports with a report extension in the same app. The extension adds, after the nested item BaseChild, the item AddedHeader with
// the child AddedLine (the shape Base Application uses for "Service Header" and "Service Line" on report 5753 "Get Source Documents").
// AddedHeader calls CurrReport.Break() in OnPreDataItem when Request.Number = 1.

// local object: a dependency app must own both the report and the report extension that adds the nested data items.
report 61102 "RPT Nested Proc Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Request; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            dataitem(BaseChild; Integer)
            {
                DataItemTableView = where(Number = const(1));
            }
        }
    }
}

// local object: the report's own app adds a data item with a child, as a sibling of a nested base data item.
reportextension 61102 "RPT Nested Proc Owner" extends "RPT Nested Proc Base"
{
    dataset
    {
        addafter(BaseChild)
        {
            dataitem(AddedHeader; Integer)
            {
                DataItemTableView = where(Number = const(1));

                dataitem(AddedLine; Integer)
                {
                    trigger OnPreDataItem()
                    var
                        Trace: Codeunit "RPT Dependency Trace";
                    begin
                        AddedLine.SetRange(Number, 1, 3);
                        Trace.Push('own.linePre');
                    end;

                    trigger OnAfterGetRecord()
                    var
                        Trace: Codeunit "RPT Dependency Trace";
                    begin
                        Trace.Push('own.line=' + Format(AddedLine.Number));
                    end;

                    trigger OnPostDataItem()
                    var
                        Trace: Codeunit "RPT Dependency Trace";
                    begin
                        Trace.Push('own.linePost');
                    end;
                }

                trigger OnPreDataItem()
                var
                    Trace: Codeunit "RPT Dependency Trace";
                begin
                    Trace.Push('own.headerPre=' + Format(Request.Number));
                    if Request.Number = 1 then
                        CurrReport.Break();
                end;
            }
        }
    }
}

// local object: a dependency app must own both the report and the report extension that adds the nested data items.
report 61103 "RPT Nested Data Base"
{
    DefaultRenderingLayout = Rdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Request; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            dataitem(BaseChild; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(BaseChildNo; Number) { }
            }
        }
    }
    rendering
    {
        layout(Rdlc)
        {
            Type = RDLC;
            LayoutFile = 'ReportNestedAddedItemsLayout.rdl';
        }
    }
}

// local object: the report's own app adds a data item with a child, as a sibling of a nested base data item.
reportextension 61103 "RPT Nested Data Owner" extends "RPT Nested Data Base"
{
    dataset
    {
        addafter(BaseChild)
        {
            dataitem(AddedHeader; Integer)
            {
                DataItemTableView = where(Number = const(1));

                dataitem(AddedLine; Integer)
                {
                    column(OwnerLineNo; Number) { }

                    trigger OnPreDataItem()
                    var
                        Trace: Codeunit "RPT Dependency Trace";
                    begin
                        AddedLine.SetRange(Number, 1, 3);
                        Trace.Push('own.linePre');
                    end;

                    trigger OnAfterGetRecord()
                    var
                        Trace: Codeunit "RPT Dependency Trace";
                    begin
                        Trace.Push('own.line=' + Format(AddedLine.Number));
                    end;

                    trigger OnPostDataItem()
                    var
                        Trace: Codeunit "RPT Dependency Trace";
                    begin
                        Trace.Push('own.linePost');
                    end;
                }

                trigger OnPreDataItem()
                var
                    Trace: Codeunit "RPT Dependency Trace";
                begin
                    Trace.Push('own.headerPre=' + Format(Request.Number));
                    if Request.Number = 1 then
                        CurrReport.Break();
                end;
            }
        }
    }
}
