// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-saveasxml-method
// Scope: in-scope, but ONLY for a Target = OnPrem app (File, TemporaryPath, Report.SaveAsXml)
// Own objects 98564 to 98574, 98577 and 98578 (LT PCV *)
// Subject: which value a column of an outer data item, showing a global variable, has in the report data file when a nested data
//   item writes the variable. The outer data item sets Total := Number * 100, a nested row adds 10 (20 for a second sibling).
// Observed: TestRequestPage.SaveAsXml evaluates the outer column for every written line, after the leaf row's trigger (K11: 110,
//   120). The column's function runs once per written line. A write in the child's OnPostDataItem is in no line. A parent whose
//   child writes no row still shows the value written by the child's trigger. Report.SaveAsXml and Report.SaveAs(Xml) write one
//   data item per parent row, with the value of the first child row.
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

codeunit 98578 "LT PCV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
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

    local procedure Row(PNo: Integer; PTotal: Integer; Item: Text; ItemNo: Integer; ItemTotal: Integer): Text
    begin
        exit('<Result><PNo>' + Format(PNo, 0, 9) + '</PNo><PTotal>' + Format(PTotal, 0, 9) + '</PTotal><' +
          Item + 'No>' + Format(ItemNo, 0, 9) + '</' + Item + 'No><' + Item + 'Total>' + Format(ItemTotal, 0, 9) + '</' + Item + 'Total></Result>');
    end;

    local procedure ParentOnlyRow(PNo: Integer; PTotal: Integer): Text
    begin
        exit('<Result><PNo>' + Format(PNo, 0, 9) + '</PNo><PTotal>' + Format(PTotal, 0, 9) + '</PTotal></Result>');
    end;

    // The columns of a Report.SaveAsXml / Report.SaveAs(Xml) file in file order, as name=value;
    local procedure Columns(Xml: Text) Result: Text
    begin
        while StrPos(Xml, '<Column name="') > 0 do begin
            Xml := CopyStr(Xml, StrPos(Xml, '<Column name="') + 14);
            Result += CopyStr(Xml, 1, StrPos(Xml, '"') - 1) + '=';
            Xml := CopyStr(Xml, StrPos(Xml, '>') + 1);
            Result += CopyStr(Xml, 1, StrPos(Xml, '<') - 1) + ';';
        end;
    end;

    [Test]
    [HandlerFunctions('OneChildHandler')]
    procedure K10_OneChildRowWrites()
    begin
        Start();
        Report.Run(Report::"LT PCV One Child");
        Assert.AreEqual(Row(1, 110, 'C', 1, 110) + Row(2, 210, 'C', 1, 210) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;P2;C1;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('TwoChildrenHandler')]
    procedure K11_TwoChildRowsWrite()
    begin
        Start();
        Report.Run(Report::"LT PCV Two Children");
        Assert.AreEqual(Row(1, 110, 'C', 1, 110) + Row(1, 120, 'C', 2, 120) + Row(2, 210, 'C', 1, 210) + Row(2, 220, 'C', 2, 220) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;C2;P2;C1;C2;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('OnlyIfDetailHandler')]
    procedure K11B_TwoChildRows_PrintOnlyIfDetail()
    begin
        Start();
        Report.Run(Report::"LT PCV Only If Detail");
        Assert.AreEqual(Row(1, 110, 'C', 1, 110) + Row(1, 120, 'C', 2, 120) + Row(2, 210, 'C', 1, 210) + Row(2, 220, 'C', 2, 220) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;C2;P2;C1;C2;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('SkipFirstHandler')]
    procedure K12_FirstChildRowWritesAndSkips()
    begin
        Start();
        Report.Run(Report::"LT PCV Skip First");
        Assert.AreEqual(Row(1, 110, 'C', 2, 110) + Row(2, 210, 'C', 2, 210) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;C2;P2;C1;C2;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('SkipOnlyHandler')]
    procedure K12B_OnlyChildRowWritesAndSkips()
    begin
        Start();
        Report.Run(Report::"LT PCV Skip Only");
        Assert.AreEqual(ParentOnlyRow(1, 110) + ParentOnlyRow(2, 210) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;P2;C1;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('PreNoRowsHandler')]
    procedure K13_PreDataItemOfEmptyChildWrites()
    begin
        Start();
        Report.Run(Report::"LT PCV Pre No Rows");
        Assert.AreEqual(ParentOnlyRow(1, 110) + ParentOnlyRow(2, 210) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;preC;P2;preC;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('SiblingsHandler')]
    procedure K14_SecondSiblingWrites()
    begin
        Start();
        Report.Run(Report::"LT PCV Siblings");
        Assert.AreEqual(Row(1, 100, 'C', 1, 100) + Row(1, 120, 'D', 1, 120) + Row(2, 200, 'C', 1, 200) + Row(2, 220, 'D', 1, 220) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;D1;P2;C1;D1;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('GrandchildHandler')]
    procedure K14B_GrandchildWrites()
    begin
        Start();
        Report.Run(Report::"LT PCV Grandchild");
        Assert.AreEqual(
          '<Result><PNo>1</PNo><PTotal>110</PTotal><CNo>1</CNo><CTotal>110</CTotal><GNo>1</GNo><GTotal>110</GTotal></Result>' +
          '<Result><PNo>2</PNo><PTotal>210</PTotal><CNo>1</CNo><CTotal>210</CTotal><GNo>1</GNo><GTotal>210</GTotal></Result></DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;G1;P2;C1;G1;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('PostOneHandler')]
    procedure K15_PostDataItemWrites_OneRow()
    begin
        Start();
        Report.Run(Report::"LT PCV Post One");
        Assert.AreEqual(Row(1, 100, 'C', 1, 100) + Row(2, 200, 'C', 1, 200) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;postC;P2;C1;postC;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('PostTwoHandler')]
    procedure K15B_PostDataItemWrites_TwoRows()
    begin
        Start();
        Report.Run(Report::"LT PCV Post Two");
        Assert.AreEqual(Row(1, 100, 'C', 1, 100) + Row(1, 100, 'C', 2, 100) + Row(2, 200, 'C', 1, 200) + Row(2, 200, 'C', 2, 200) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;C2;postC;P2;C1;C2;postC;', Log.Take(), 'log');
    end;

    [Test]
    procedure K16_ReportSaveAsXml()
    begin
        Start();
        Report.SaveAsXml(Report::"LT PCV Two Children", DataFile);
        Assert.AreEqual('PNo=1;PTotal=110;CNo=1;CTotal=110;CNo=2;CTotal=120;PNo=2;PTotal=210;CNo=1;CTotal=210;CNo=2;CTotal=220;', Columns(Rows()), 'columns');
        Assert.AreEqual('P1;C1;C2;P2;C1;C2;', Log.Take(), 'log');
    end;

    [Test]
    procedure K16B_ReportSaveAsStream()
    var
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
        Assert.AreEqual('PNo=1;PTotal=110;CNo=1;CTotal=110;CNo=2;CTotal=120;PNo=2;PTotal=210;CNo=1;CTotal=210;CNo=2;CTotal=220;', Columns(Xml), 'columns');
        Assert.AreEqual('P1;C1;C2;P2;C1;C2;', Log.Take(), 'log');
    end;

    [Test]
    [HandlerFunctions('CallsHandler')]
    procedure K17_ColumnFunctionCalls()
    begin
        Start();
        Report.Run(Report::"LT PCV Calls");
        Assert.AreEqual(Row(1, 1110, 'C', 1, 110) + Row(1, 2120, 'C', 2, 120) + Row(2, 3210, 'C', 1, 210) + Row(2, 4220, 'C', 2, 220) + '</DataSet>', Rows(), 'rows');
        Assert.AreEqual('P1;C1;f;C2;f;P2;C1;f;C2;f;', Log.Take(), 'log');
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
