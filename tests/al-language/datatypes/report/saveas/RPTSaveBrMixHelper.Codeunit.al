// T1 > A and T2 > C: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2'))

report 92515 "RPT SaveBr Mix BV"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixBV.docx';
        }
    }
}

// T1 > A and T2 > C: T1 is empty by its view (Integer, Number = filter('1&2')), T2 breaks (CurrReport.Break() in OnPreDataItem)
report 92516 "RPT SaveBr Mix VB"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T1Num; Number) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T2Num; Number) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixVB.docx';
        }
    }
}

// T1 > A and T2 > C: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is an empty app table (no view, no row)
report 92517 "RPT SaveBr Mix BT"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; "LT UJ Bg Row")
        {
            column(T2Num; Id) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixBT.docx';
        }
    }
}

// T1 > A and T2 > C: T1 is an empty app table (no view, no row), T2 breaks (CurrReport.Break() in OnPreDataItem)
report 92518 "RPT SaveBr Mix TB"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; "LT UJ Bg Row")
        {
            column(T1Num; Id) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T2Num; Number) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixTB.docx';
        }
    }
}

// T1 > A and T2 > C: T1 is empty by its view (Integer, Number = filter('1&2')), T2 is an empty app table (no view, no row)
report 92519 "RPT SaveBr Mix VT"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T1Num; Number) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }
        }
        dataitem(T2; "LT UJ Bg Row")
        {
            column(T2Num; Id) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixVT.docx';
        }
    }
}

// T1 > A and T2 > C: T1 is an empty app table (no view, no row), T2 is empty by its view (Integer, Number = filter('1&2'))
report 92520 "RPT SaveBr Mix TV"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; "LT UJ Bg Row")
        {
            column(T1Num; Id) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixTV.docx';
        }
    }
}

// T1 > A and T2 > C: T1 is empty by its view (Integer, Number = filter('1&2')), T2 is empty by its view (Integer, Number = filter('1&2'))
report 92521 "RPT SaveBr Mix VV"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T1Num; Number) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixVV.docx';
        }
    }
}

// T1 > A and T2 > C: T1 is an empty app table (no view, no row), T2 is an empty app table (no view, no row)
report 92522 "RPT SaveBr Mix TT"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; "LT UJ Bg Row")
        {
            column(T1Num; Id) { }
            dataitem(A; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(ANum; Number) { }
            }
        }
        dataitem(T2; "LT UJ Bg Row")
        {
            column(T2Num; Id) { }
            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(CNum; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrBrMixTT.docx';
        }
    }
}

// The statement form: Report.SaveAs as a statement inside a TryFunction, so a format that completes reads too.
codeunit 92523 "RPT SaveBr Mix Helper"
{
    procedure StatementForm(var Observer: Codeunit "Probe Observer"; ReportId: Integer; Fmt: ReportFormat)
    var
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if TryStatement(ReportId, Fmt, OutS) then
            Observer.Observe('stmt', 'returned')
        else
            Observer.Observe('stmt', 'raised');
        Observer.Observe('err|text', GetLastErrorText());
        Observer.Observe('err|code', GetLastErrorCode());
        Observer.Observe('head', Helper.Head(TempBlob));
        Observer.Observe('length > 0', Format(TempBlob.Length() > 0));
    end;

    [TryFunction]
    local procedure TryStatement(ReportId: Integer; Fmt: ReportFormat; var OutS: OutStream)
    begin
        Report.SaveAs(ReportId, '', Fmt, OutS);
    end;
}

// T1 > A and T2 > C: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2'))
codeunit 92524 "RPT SaveBr Mix BV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixBV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix BV", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixBV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix BV", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// T1 > A and T2 > C: T1 is empty by its view (Integer, Number = filter('1&2')), T2 breaks (CurrReport.Break() in OnPreDataItem)
codeunit 92525 "RPT SaveBr Mix VB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixVB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VB", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixVB_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix VB", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// T1 > A and T2 > C: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is an empty app table (no view, no row)
codeunit 92526 "RPT SaveBr Mix BT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixBT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix BT", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixBT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix BT", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// T1 > A and T2 > C: T1 is an empty app table (no view, no row), T2 breaks (CurrReport.Break() in OnPreDataItem)
codeunit 92527 "RPT SaveBr Mix TB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixTB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TB", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixTB_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix TB", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// T1 > A and T2 > C: T1 is empty by its view (Integer, Number = filter('1&2')), T2 is an empty app table (no view, no row)
codeunit 92528 "RPT SaveBr Mix VT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixVT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VT", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixVT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix VT", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// T1 > A and T2 > C: T1 is an empty app table (no view, no row), T2 is empty by its view (Integer, Number = filter('1&2'))
codeunit 92529 "RPT SaveBr Mix TV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixTV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TV", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixTV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix TV", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// T1 > A and T2 > C: T1 is empty by its view (Integer, Number = filter('1&2')), T2 is empty by its view (Integer, Number = filter('1&2'))
codeunit 92530 "RPT SaveBr Mix VV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixVV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VV", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixVV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix VV", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// T1 > A and T2 > C: T1 is an empty app table (no view, no row), T2 is an empty app table (no view, no row)
codeunit 92531 "RPT SaveBr Mix TT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_MixTT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TT", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_MixTT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix TT", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// Many top-level items, other formats, children and layouts (al-runner #10378, review of #10390). Reports 92532-92548 (Word layouts
//   WrMany*.docx, RDLC layouts WrMany*.rdl, generated by the AL compiler), the trigger log codeunit 92549, test codeunits 92550-92553.
//   Top-level items yield no row in the ways of the pairs above (B break, V empty view, T empty app table), plus R = a row
//   (Integer, Number = const(1)) and K = a row whose child breaks. A report name lists its top-level items in order (BVT: T1 breaks,
//   T2 is empty by its view, T3 is an empty app table); every top has one child (Integer, Number = const(1)) unless the name says Leaf.
//   Observed in a standalone app on BC 27.5, 28.5 and 29.0 (same values on all three):
//   - Pdf, Word and Html: three or four top-level items without a row, in any mix of the three ways and in any order (BVT, VTB, BVBT,
//     TTTB) or all the same way (BB, BBB, VVV, TTT), give the empty-report error of the pairs above; the same without children (Leaf).
//     One top-level item with a row (RBV, BRV, BVR, first, middle or last) makes the save succeed: Pdf '%PDF', Word 'PK', Html '<htm'.
//   - Xml completes with data for the same reports (it has no empty-report error).
//   - An RDLC layout completes and returns true with an empty stream for pairs and three items (Pdf and Word), and renders a row.
//   - The log of the triggers shows that a top-level item without a row runs OnPreDataItem and OnPostDataItem only, and its child never
//     runs; OnPostReport does not run when the report is empty.
codeunit 92549 "RPT SaveBr Many Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ',';
        Entries += Entry;
    end;

    procedure Text(): Text
    begin
        exit(Entries);
    end;
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2')), T3 is an empty app table (no view, no row)
report 92532 "RPT SaveBr Many BVT"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; "LT UJ Bg Row")
        {
            column(T3Num; Id) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBVT.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 is empty by its view (Integer, Number = filter('1&2')), T2 is an empty app table (no view, no row), T3 breaks (CurrReport.Break() in OnPreDataItem)
report 92533 "RPT SaveBr Many VTB"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }
        }
        dataitem(T2; "LT UJ Bg Row")
        {
            column(T2Num; Id) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyVTB.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3 and T4 > C4: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2')), T3 breaks (CurrReport.Break() in OnPreDataItem), T4 is an empty app table (no view, no row)
report 92534 "RPT SaveBr Many BVBT"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T4; "LT UJ Bg Row")
        {
            column(T4Num; Id) { }
            dataitem(C4; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C4Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBVBT.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3 and T4 > C4: T1 is an empty app table (no view, no row), T2 is an empty app table (no view, no row), T3 is an empty app table (no view, no row), T4 breaks (CurrReport.Break() in OnPreDataItem)
report 92535 "RPT SaveBr Many TTTB"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; "LT UJ Bg Row")
        {
            column(T1Num; Id) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }
        }
        dataitem(T2; "LT UJ Bg Row")
        {
            column(T2Num; Id) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; "LT UJ Bg Row")
        {
            column(T3Num; Id) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
        dataitem(T4; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T4Num; Number) { }
            dataitem(C4; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C4Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyTTTB.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 breaks (CurrReport.Break() in OnPreDataItem), T3 breaks (CurrReport.Break() in OnPreDataItem)
report 92536 "RPT SaveBr Many BBB"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBBB.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 is empty by its view (Integer, Number = filter('1&2')), T2 is empty by its view (Integer, Number = filter('1&2')), T3 is empty by its view (Integer, Number = filter('1&2'))
report 92537 "RPT SaveBr Many VVV"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyVVV.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 is an empty app table (no view, no row), T2 is an empty app table (no view, no row), T3 is an empty app table (no view, no row)
report 92538 "RPT SaveBr Many TTT"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; "LT UJ Bg Row")
        {
            column(T1Num; Id) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }
        }
        dataitem(T2; "LT UJ Bg Row")
        {
            column(T2Num; Id) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; "LT UJ Bg Row")
        {
            column(T3Num; Id) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyTTT.docx';
        }
    }
}

// T1 > C1 and T2 > C2: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 breaks (CurrReport.Break() in OnPreDataItem)
report 92539 "RPT SaveBr Many BB"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBB.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 gives a row (Integer, Number = const(1)), T2 breaks (CurrReport.Break() in OnPreDataItem), T3 is empty by its view (Integer, Number = filter('1&2'))
report 92540 "RPT SaveBr Many RBV"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyRBV.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 gives a row (Integer, Number = const(1)), T3 is empty by its view (Integer, Number = filter('1&2'))
report 92541 "RPT SaveBr Many BRV"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBRV.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2')), T3 gives a row (Integer, Number = const(1))
report 92542 "RPT SaveBr Many BVR"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBVR.docx';
        }
    }
}

// T1 and T2 and T3: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2')), T3 is an empty app table (no view, no row)
report 92543 "RPT SaveBr Many BVTLeaf"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
        }
        dataitem(T3; "LT UJ Bg Row")
        {
            column(T3Num; Id) { }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBVTLeaf.docx';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2')), T3 is an empty app table (no view, no row) (triggers log into a single-instance codeunit)
report 92544 "RPT SaveBr Many BVTLog"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }

                trigger OnPreDataItem()
                begin
                    Log.Add('C1.pre');
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C1.row');
                end;

                trigger OnPostDataItem()
                begin
                    Log.Add('C1.post');
                end;
            }

            trigger OnPreDataItem()
            begin
                Log.Add('T1.pre');
                CurrReport.Break();
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('T1.row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('T1.post');
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }

                trigger OnPreDataItem()
                begin
                    Log.Add('C2.pre');
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C2.row');
                end;

                trigger OnPostDataItem()
                begin
                    Log.Add('C2.post');
                end;
            }

            trigger OnPreDataItem()
            begin
                Log.Add('T2.pre');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('T2.row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('T2.post');
            end;
        }
        dataitem(T3; "LT UJ Bg Row")
        {
            column(T3Num; Id) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }

                trigger OnPreDataItem()
                begin
                    Log.Add('C3.pre');
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C3.row');
                end;

                trigger OnPostDataItem()
                begin
                    Log.Add('C3.post');
                end;
            }

            trigger OnPreDataItem()
            begin
                Log.Add('T3.pre');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('T3.row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('T3.post');
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyBVTLog.docx';
        }
    }

    var
        Log: Codeunit "RPT SaveBr Many Log";

    trigger OnPreReport()
    begin
        Log.Add('report.pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('report.post');
    end;
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 gives a row and its child breaks, T2 is empty by its view (Integer, Number = filter('1&2')), T3 is an empty app table (no view, no row) (triggers log into a single-instance codeunit)
report 92545 "RPT SaveBr Many KVTLog"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }

                trigger OnPreDataItem()
                begin
                    Log.Add('C1.pre');
                    CurrReport.Break();
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C1.row');
                end;

                trigger OnPostDataItem()
                begin
                    Log.Add('C1.post');
                end;
            }

            trigger OnPreDataItem()
            begin
                Log.Add('T1.pre');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('T1.row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('T1.post');
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }

                trigger OnPreDataItem()
                begin
                    Log.Add('C2.pre');
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C2.row');
                end;

                trigger OnPostDataItem()
                begin
                    Log.Add('C2.post');
                end;
            }

            trigger OnPreDataItem()
            begin
                Log.Add('T2.pre');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('T2.row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('T2.post');
            end;
        }
        dataitem(T3; "LT UJ Bg Row")
        {
            column(T3Num; Id) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }

                trigger OnPreDataItem()
                begin
                    Log.Add('C3.pre');
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C3.row');
                end;

                trigger OnPostDataItem()
                begin
                    Log.Add('C3.post');
                end;
            }

            trigger OnPreDataItem()
            begin
                Log.Add('T3.pre');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('T3.row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('T3.post');
            end;
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './reports/layouts-word-render/WrManyKVTLog.docx';
        }
    }

    var
        Log: Codeunit "RPT SaveBr Many Log";

    trigger OnPreReport()
    begin
        Log.Add('report.pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('report.post');
    end;
}

// T1 > C1 and T2 > C2: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2')) (layout RDLC)
report 92546 "RPT SaveBr Many BVRdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-word-render/WrManyBVRdlc.rdl';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 breaks (CurrReport.Break() in OnPreDataItem), T2 is empty by its view (Integer, Number = filter('1&2')), T3 is an empty app table (no view, no row) (layout RDLC)
report 92547 "RPT SaveBr Many BVTRdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }
        }
        dataitem(T3; "LT UJ Bg Row")
        {
            column(T3Num; Id) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-word-render/WrManyBVTRdlc.rdl';
        }
    }
}

// T1 > C1 and T2 > C2 and T3 > C3: T1 gives a row (Integer, Number = const(1)), T2 breaks (CurrReport.Break() in OnPreDataItem), T3 is empty by its view (Integer, Number = filter('1&2')) (layout RDLC)
report 92548 "RPT SaveBr Many RBVRdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(T1; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T1Num; Number) { }
            dataitem(C1; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C1Num; Number) { }
            }
        }
        dataitem(T2; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(T2Num; Number) { }
            dataitem(C2; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C2Num; Number) { }
            }

            trigger OnPreDataItem()
            begin
                CurrReport.Break();
            end;
        }
        dataitem(T3; Integer)
        {
            DataItemTableView = where(Number = filter('1&2'));
            column(T3Num; Number) { }
            dataitem(C3; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(C3Num; Number) { }
            }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-word-render/WrManyRBVRdlc.rdl';
        }
    }
}

// Pdf of Word-layout reports with 2 to 4 top-level items: no row in the three ways, and one with a row (control)
codeunit 92550 "RPT SaveBr Many Pdf Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_BVT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_VTB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many VTB", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_VTB_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many VTB", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVBT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVBT", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVBT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVBT", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_TTTB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many TTTB", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_TTTB_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many TTTB", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BBB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BBB", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BBB_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BBB", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_VVV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many VVV", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_VVV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many VVV", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_TTT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many TTT", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_TTT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many TTT", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BB", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BB_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BB", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_RBV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many RBV", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_RBV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many RBV", ReportFormat::Pdf);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BRV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BRV", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BRV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BRV", ReportFormat::Pdf);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVR()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVR", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVR_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVR", ReportFormat::Pdf);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVTLeaf()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVTLeaf", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVTLeaf_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVTLeaf", ReportFormat::Pdf);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;
}

// Word, Html and Xml of the mixed pairs and of the reports with three top-level items
codeunit 92551 "RPT SaveBr Many Formats Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsWord_BV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix BV", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_BV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix BV", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_VB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VB", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_VB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VB", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix BT", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_BT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix BT", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_TB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TB", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_TB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TB", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_VT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VT", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_VT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VT", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_TV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TV", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_TV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TV", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_VV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VV", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_VV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix VV", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_TT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TT", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_TT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix TT", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_BV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Mix BV", ReportFormat::Xml, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '239,187,191,60,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BVT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_BVT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_BVT()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Xml, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '239,187,191,60,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_VTB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many VTB", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_VTB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many VTB", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_VTB()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many VTB", ReportFormat::Xml, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '239,187,191,60,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_RBV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many RBV", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '80,75,3,4,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_RBV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many RBV", ReportFormat::Html, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '60,104,116,109,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_RBV()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many RBV", ReportFormat::Xml, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '239,187,191,60,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix BV", ReportFormat::Word);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_BV_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Mix BV", ReportFormat::Html);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BVT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Word);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_BVT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Html);
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_BVT_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVT", ReportFormat::Xml);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '239,187,191,60,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;
}

// The triggers that run, in order, when top-level items give no row: a child under such an item never runs
codeunit 92552 "RPT SaveBr Many Log Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_BVTLog()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
        ManyLog: Codeunit "RPT SaveBr Many Log";
    begin
        ManyLog.Clear();
        Helper.Save(Observer, Report::"RPT SaveBr Many BVTLog", ReportFormat::Pdf, TempBlob);
        Observer.Observe('log', ManyLog.Text());
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'No');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Expect('log', 'report.pre,T1.pre,T1.post,T2.pre,T2.post,T3.pre,T3.post');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_KVTLog()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
        ManyLog: Codeunit "RPT SaveBr Many Log";
    begin
        ManyLog.Clear();
        Helper.Save(Observer, Report::"RPT SaveBr Many KVTLog", ReportFormat::Pdf, TempBlob);
        Observer.Observe('log', ManyLog.Text());
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Expect('log', 'report.pre,T1.pre,T1.row,C1.pre,C1.post,T1.post,T2.pre,T2.post,T3.pre,T3.post,report.post');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVTLog_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
        ManyLog: Codeunit "RPT SaveBr Many Log";
    begin
        ManyLog.Clear();
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVTLog", ReportFormat::Pdf);
        Observer.Observe('log', ManyLog.Text());
        Observer.Expect('stmt', 'raised');
        Observer.Expect('err|text', 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        Observer.Expect('err|code', 'ReportResultEmpty');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Expect('log', 'report.pre,T1.pre,T1.post,T2.pre,T2.post,T3.pre,T3.post');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_KVTLog_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
        ManyLog: Codeunit "RPT SaveBr Many Log";
    begin
        ManyLog.Clear();
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many KVTLog", ReportFormat::Pdf);
        Observer.Observe('log', ManyLog.Text());
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Expect('log', 'report.pre,T1.pre,T1.row,C1.pre,C1.post,T1.post,T2.pre,T2.post,T3.pre,T3.post,report.post');
        Observer.Verify();
    end;
}

// RDLC-layout reports: mixed pair, three top-level items, one row (control), Pdf and Word
codeunit 92553 "RPT SaveBr Many Rdlc Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveAsPdf_BVRdlc()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVRdlc", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVRdlc_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVRdlc", ReportFormat::Pdf);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BVRdlc()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVRdlc", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BVRdlc_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVRdlc", ReportFormat::Word);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVTRdlc()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVTRdlc", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_BVTRdlc_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVTRdlc", ReportFormat::Pdf);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BVTRdlc()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many BVTRdlc", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_BVTRdlc_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many BVTRdlc", ReportFormat::Word);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', 'empty');
        Observer.Expect('length > 0', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_RBVRdlc()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many RBVRdlc", ReportFormat::Pdf, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_RBVRdlc_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many RBVRdlc", ReportFormat::Pdf);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '37,80,68,70,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_RBVRdlc()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "WR Helper";
        TempBlob: Codeunit "Temp Blob";
    begin
        Helper.Save(Observer, Report::"RPT SaveBr Many RBVRdlc", ReportFormat::Word, TempBlob);
        Observer.Expect('completed', 'Yes');
        Observer.Expect('returned', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '80,75,3,4,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_RBVRdlc_Statement()
    var
        Observer: Codeunit "Probe Observer";
        MixHelper: Codeunit "RPT SaveBr Mix Helper";
    begin
        MixHelper.StatementForm(Observer, Report::"RPT SaveBr Many RBVRdlc", ReportFormat::Word);
        Observer.Expect('stmt', 'returned');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('head', '80,75,3,4,');
        Observer.Expect('length > 0', 'Yes');
        Observer.Verify();
    end;
}
