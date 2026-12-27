// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-saveasxml-method
// Scope: in-scope, but ONLY for a Target = OnPrem app (File, TemporaryPath, Report.SaveAsXml)
// Fixtures used: Probe Observer (codeunit 69160, AL Language Coverage Tests app); own objects 98564 to 98578 (LT PCV *)
// Probe: al-runner, Microsoft's Invt. Valuation - Cost Spec. test of codeunit 137350.
// Facts: which value a column of an outer data item, showing a global variable, has in the report data file when a nested data
//   item writes the variable. The outer data item sets Total := Number * 100, a nested row adds 10 (20 for a second sibling).
// Cells (one report and one test each):
//   K10 one child row writes it.                  K11 two child rows write it.     K11B as K11 with PrintOnlyIfDetail.
//   K12 the first of two child rows writes and is skipped.   K12B the only child row writes and is skipped.
//   K13 OnPreDataItem of a child without rows writes it.
//   K14 two sibling children, only the second writes.        K14B a grandchild writes it, the top item shows it.
//   K15 OnPostDataItem of the child (one row) writes it.     K15B as K15 with two child rows.
//   K16 as K11 with Report.SaveAsXml.             K16B as K11 with Report.SaveAs(Xml).
//   K17 as K11, the column calls a function that counts its calls (value = calls * 1000 + Total).
// Log: preP OnPreDataItem of the outer item, P<n> / C<n> OnAfterGetRecord, preC / postC the child's OnPreDataItem /
//   OnPostDataItem, f the column function.
// BC versions: 27, 28, 29 by CI

codeunit 98577 "LT PCV Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

report 98564 "LT PCV One Child"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Total += 10;
                    Log.Add('C' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98565 "LT PCV Two Children"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1 .. 2));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Total += 10;
                    Log.Add('C' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98566 "LT PCV Only If Detail"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            PrintOnlyIfDetail = true;
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1 .. 2));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Total += 10;
                    Log.Add('C' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98567 "LT PCV Skip First"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1 .. 2));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C' + Format(Number));
                    if Number = 1 then begin
                        Total += 10;
                        CurrReport.Skip();
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98568 "LT PCV Skip Only"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C' + Format(Number));
                    Total += 10;
                    CurrReport.Skip();
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98569 "LT PCV Pre No Rows"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnPreDataItem()
                begin
                    SetFilter(Number, '1&2');
                    Total += 10;
                    Log.Add('preC');
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98570 "LT PCV Siblings"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C' + Format(Number));
                end;
            }
            dataitem(D; Integer)
            {
                DataItemTableView = where(Number = filter(1));
                column(DNo; Number) { }
                column(DTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Total += 20;
                    Log.Add('D' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98571 "LT PCV Grandchild"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                dataitem(G; Integer)
                {
                    DataItemTableView = where(Number = filter(1));
                    column(GNo; Number) { }
                    column(GTotal; Total) { }

                    trigger OnAfterGetRecord()
                    begin
                        Total += 10;
                        Log.Add('G' + Format(Number));
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98572 "LT PCV Post One"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C' + Format(Number));
                end;

                trigger OnPostDataItem()
                begin
                    Total += 10;
                    Log.Add('postC');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98573 "LT PCV Post Two"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1 .. 2));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('C' + Format(Number));
                end;

                trigger OnPostDataItem()
                begin
                    Total += 10;
                    Log.Add('postC');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98574 "LT PCV Calls"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Value()) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1 .. 2));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Total += 10;
                    Log.Add('C' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
        Calls: Integer;

    local procedure Value(): Integer
    begin
        Calls += 1;
        Log.Add('f');
        exit(Calls * 1000 + Total);
    end;
}

report 98575 "LT PCV Post No Rows"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Total) { }

            dataitem(C; Integer)
            {
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnPreDataItem()
                begin
                    SetFilter(Number, '1&2');
                    Log.Add('preC');
                end;

                trigger OnPostDataItem()
                begin
                    Total += 10;
                    Log.Add('postC');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
}

report 98576 "LT PCV Calls Skip"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(PNo; Number) { }
            column(PTotal; Value()) { }

            dataitem(C; Integer)
            {
                DataItemTableView = where(Number = filter(1 .. 2));
                column(CNo; Number) { }
                column(CTotal; Total) { }

                trigger OnAfterGetRecord()
                begin
                    Total += 10;
                    Log.Add('C' + Format(Number));
                    CurrReport.Skip();
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Total := Number * 100;
                Log.Add('P' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT PCV Log";
        Total: Integer;
        Calls: Integer;

    local procedure Value(): Integer
    begin
        Calls += 1;
        Log.Add('f');
        exit(Calls * 1000 + Total);
    end;
}

codeunit 98578 "LT PCV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT PCV Log";
        ParametersFile: Text;
        DataFile: Text;

    local procedure Start()
    begin
        ParametersFile := TemporaryPath() + 'lt-pcv-params.xml';
        DataFile := TemporaryPath() + 'lt-pcv-data.xml';
        if Exists(ParametersFile) then
            Erase(ParametersFile);
        if Exists(DataFile) then
            Erase(DataFile);
        Log.Reset();
    end;

    // The lines of the data file joined, spaces at line starts removed; for a file with a schema only what follows it.
    local procedure Rows() Result: Text
    var
        SaveFile: File;
        InStr: InStream;
        Line: Text;
    begin
        SaveFile.Open(DataFile, TextEncoding::UTF8);
        SaveFile.CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Result += Line.Trim();
            if Line.Contains('</xs:schema>') then
                Result := '';
        end;
        SaveFile.Close();
    end;

    local procedure Note(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('rows', Rows());
        Observer.Observe('log', Log.Take());
    end;

    [Test]
    [HandlerFunctions('OneChildHandler')]
    procedure K10_OneChildRowWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV One Child");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TwoChildrenHandler')]
    procedure K11_TwoChildRowsWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Two Children");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('OnlyIfDetailHandler')]
    procedure K11B_TwoChildRows_PrintOnlyIfDetail()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Only If Detail");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SkipFirstHandler')]
    procedure K12_FirstChildRowWritesAndSkips()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Skip First");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SkipOnlyHandler')]
    procedure K12B_OnlyChildRowWritesAndSkips()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Skip Only");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PreNoRowsHandler')]
    procedure K13_PreDataItemOfEmptyChildWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Pre No Rows");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SiblingsHandler')]
    procedure K14_SecondSiblingWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Siblings");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('GrandchildHandler')]
    procedure K14B_GrandchildWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Grandchild");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PostOneHandler')]
    procedure K15_PostDataItemWrites_OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Post One");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PostTwoHandler')]
    procedure K15B_PostDataItemWrites_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Post Two");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure K16_ReportSaveAsXml()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.SaveAsXml(Report::"LT PCV Two Children", DataFile);
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure K16B_ReportSaveAsStream()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Xml: Text;
    begin
        Start();
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(Report::"LT PCV Two Children", '', ReportFormat::Xml, OutS);
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Xml += Line.Trim();
        end;
        Observer.Observe('xml', CopyStr(Xml, StrPos(Xml, '<DataItems>')));
        Observer.Observe('log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CallsHandler')]
    procedure K17_ColumnFunctionCalls()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Calls");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure K16C_ReportSaveAsXml_ColumnFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.SaveAsXml(Report::"LT PCV Calls", DataFile);
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CallsSkipHandler')]
    procedure K17B_ColumnFunction_AllChildRowsSkipped()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Calls Skip");
        Note(Observer);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PostNoRowsHandler')]
    procedure K18_PostDataItemOfEmptyChildWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Report.Run(Report::"LT PCV Post No Rows");
        Note(Observer);
        Observer.Finish();
    end;

    [RequestPageHandler]
    procedure CallsSkipHandler(var RP: TestRequestPage "LT PCV Calls Skip")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure PostNoRowsHandler(var RP: TestRequestPage "LT PCV Post No Rows")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure OneChildHandler(var RP: TestRequestPage "LT PCV One Child")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure TwoChildrenHandler(var RP: TestRequestPage "LT PCV Two Children")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure OnlyIfDetailHandler(var RP: TestRequestPage "LT PCV Only If Detail")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure SkipFirstHandler(var RP: TestRequestPage "LT PCV Skip First")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure SkipOnlyHandler(var RP: TestRequestPage "LT PCV Skip Only")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure PreNoRowsHandler(var RP: TestRequestPage "LT PCV Pre No Rows")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure SiblingsHandler(var RP: TestRequestPage "LT PCV Siblings")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure GrandchildHandler(var RP: TestRequestPage "LT PCV Grandchild")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure PostOneHandler(var RP: TestRequestPage "LT PCV Post One")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure PostTwoHandler(var RP: TestRequestPage "LT PCV Post Two")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;

    [RequestPageHandler]
    procedure CallsHandler(var RP: TestRequestPage "LT PCV Calls")
    begin
        RP.SaveAsXml(ParametersFile, DataFile);
    end;
}
