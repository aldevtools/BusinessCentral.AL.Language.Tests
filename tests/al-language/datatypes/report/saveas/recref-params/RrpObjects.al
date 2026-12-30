// Fixtures of codeunit 69146 "RRP RecRef Params Tests". Every report logs the view and the
// filter-group-2 filters its data item holds in OnPreDataItem, then the rows it reads.

table 69144 "RRP Line"
{
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Grp; Code[10]) { }
        field(3; Amt; Integer) { }
    }
    keys
    {
        key(PK; "Code") { }
        key(K2; Amt) { }
    }
}

codeunit 69144 "RRP Log"
{
    SingleInstance = true;

    var
        Rows: Text;

    procedure Reset()
    begin
        Rows := '';
    end;

    procedure Add(Value: Text)
    begin
        Rows += Value;
    end;

    procedure Open(var Line: Record "RRP Line")
    var
        Group2: Text;
    begin
        Add('{' + Line.GetView(false));
        Line.FilterGroup(2);
        Group2 := Line.GetFilters();
        Line.FilterGroup(0);
        Add(' g2=' + Group2 + '}');
    end;

    procedure Result(): Text
    begin
        exit(Rows);
    end;
}

report 69144 "RRP Layout Report"
{
    DefaultLayout = RDLC;
    RDLCLayout = './datatypes/report/saveas/recref-params/RrpLayout.rdlc';

    dataset
    {
        dataitem(Line; "RRP Line")
        {
            column(LineCode; "Code") { }

            trigger OnPreDataItem()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Open(Line);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Add("Code");
            end;
        }
    }
}

report 69145 "RRP Plain"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Line; "RRP Line")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Open(Line);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Add("Code");
            end;
        }
    }
}

report 69146 "RRP Sorting And Where"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Line; "RRP Line")
        {
            DataItemTableView = sorting(Amt) order(descending) where(Grp = const('X'));

            trigger OnPreDataItem()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Open(Line);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Add("Code");
            end;
        }
    }
}

report 69147 "RRP Where Only"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Line; "RRP Line")
        {
            DataItemTableView = where(Grp = const('X'));

            trigger OnPreDataItem()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Open(Line);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Add("Code");
            end;
        }
    }
}

report 69148 "RRP Sorting Only"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Line; "RRP Line")
        {
            DataItemTableView = sorting(Amt) order(descending);

            trigger OnPreDataItem()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Open(Line);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Add("Code");
            end;
        }
    }
}

report 69150 "RRP View Layout"
{
    DefaultLayout = RDLC;
    RDLCLayout = './datatypes/report/saveas/recref-params/RrpLayout.rdlc';

    dataset
    {
        dataitem(Line; "RRP Line")
        {
            DataItemTableView = sorting(Amt) order(descending) where(Grp = const('X'));
            column(LineCode; "Code") { }

            trigger OnPreDataItem()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Open(Line);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "RRP Log";
            begin
                Log.Add("Code");
            end;
        }
    }
}

// Run(Call, State, Par):
// Call 1 Report.SaveAs Xml, 2 variable SaveAs Xml, 3 variable Execute, 4 Report.Execute;
//      5/6 variable/static Execute of "RRP Sorting And Where", 7/8 of "RRP Where Only",
//      9/10 of "RRP Sorting Only", 11/12 Report.SaveAs/variable SaveAs of "RRP View Layout".
// State: the RecordRef handed in (see State below).
// Par: 0 no parameters, 1 filter Code=B|C, 2 sorting without filter, 3 other sorting and filter.
codeunit 69145 "RRP Calls"
{
    procedure Run(Call: Integer; StateNo: Integer; ParNo: Integer): Text
    var
        Log: Codeunit "RRP Log";
        TempBlob: Codeunit "Temp Blob";
        RecRef: RecordRef;
        LayoutRep: Report "RRP Layout Report";
        Plain: Report "RRP Plain";
        Both: Report "RRP Sorting And Where";
        WhereOnly: Report "RRP Where Only";
        SortOnly: Report "RRP Sorting Only";
        ViewLayout: Report "RRP View Layout";
        OutS: OutStream;
    begin
        Data();
        Log.Reset();
        State(RecRef, StateNo);
        TempBlob.CreateOutStream(OutS);
        case Call of
            1:
                Report.SaveAs(Report::"RRP Layout Report", Par(ParNo, 'RRP Layout Report', 69144), ReportFormat::Xml, OutS, RecRef);
            2:
                LayoutRep.SaveAs(Par(ParNo, 'RRP Layout Report', 69144), ReportFormat::Xml, OutS, RecRef);
            3:
                Plain.Execute(Par(ParNo, 'RRP Plain', 69145), RecRef);
            4:
                Report.Execute(Report::"RRP Plain", Par(ParNo, 'RRP Plain', 69145), RecRef);
            5:
                Both.Execute(Par(ParNo, 'RRP Sorting And Where', 69146), RecRef);
            6:
                Report.Execute(Report::"RRP Sorting And Where", Par(ParNo, 'RRP Sorting And Where', 69146), RecRef);
            7:
                WhereOnly.Execute(Par(ParNo, 'RRP Where Only', 69147), RecRef);
            8:
                Report.Execute(Report::"RRP Where Only", Par(ParNo, 'RRP Where Only', 69147), RecRef);
            9:
                SortOnly.Execute(Par(ParNo, 'RRP Sorting Only', 69148), RecRef);
            10:
                Report.Execute(Report::"RRP Sorting Only", Par(ParNo, 'RRP Sorting Only', 69148), RecRef);
            11:
                Report.SaveAs(Report::"RRP View Layout", Par(ParNo, 'RRP View Layout', 69150), ReportFormat::Xml, OutS, RecRef);
            12:
                ViewLayout.SaveAs(Par(ParNo, 'RRP View Layout', 69150), ReportFormat::Xml, OutS, RecRef);
        end;
        exit(Log.Result());
    end;

    local procedure Par(ParNo: Integer; Name: Text; Id: Integer): Text
    var
        Body: Text;
    begin
        case ParNo of
            0:
                exit('');
            1:
                Body := 'VERSION(1) SORTING(Field1) WHERE(Field1=1(B|C))';
            2:
                Body := 'VERSION(1) SORTING(Field1)';
            3:
                Body := 'VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(B|C))';
        end;
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + Name + '" id="' + Format(Id) +
          '"><DataItems><DataItem name="Line">' + Body + '</DataItem></DataItems></ReportParameters>');
    end;

    local procedure Data()
    var
        Line: Record "RRP Line";
    begin
        Line.DeleteAll();
        Ins('A', 'X', 3);
        Ins('B', 'Y', 1);
        Ins('C', 'X', 2);
        Ins('D', 'Y', 4);
    end;

    local procedure Ins(NewCode: Code[10]; NewGrp: Code[10]; NewAmt: Integer)
    var
        Line: Record "RRP Line";
    begin
        Line.Code := NewCode;
        Line.Grp := NewGrp;
        Line.Amt := NewAmt;
        Line.Insert();
    end;

    local procedure State(var RecRef: RecordRef; StateNo: Integer)
    var
        Line: Record "RRP Line";
        TempLine: Record "RRP Line" temporary;
    begin
        case StateNo of
            1:
                Line.FindLast();
            2:
                Line.SetRange(Grp, 'Y');
            3:
                Line.SetCurrentKey(Amt);
            4:
                Line.Ascending(false);
            5:
                begin
                    Line.SetCurrentKey(Amt);
                    Line.SetRange(Grp, 'Y');
                end;
            8:
                begin
                    Line.FilterGroup(2);
                    Line.SetRange(Grp, 'Y');
                    Line.FilterGroup(0);
                end;
            9:
                Line.SetFilter(Code, 'A|B|D');
            10:
                begin
                    TempLine.Code := 'Z';
                    TempLine.Grp := 'Y';
                    TempLine.Insert();
                    RecRef.GetTable(TempLine);
                    exit;
                end;
            12:
                begin
                    Line.FilterGroup(2);
                    Line.SetFilter(Code, 'A|B|D');
                    Line.FilterGroup(0);
                end;
            14:
                begin
                    Line.FilterGroup(2);
                    Line.SetFilter(Code, 'A|B|D');
                    Line.SetRange(Grp, 'Y');
                    Line.FilterGroup(0);
                end;
        end;
        RecRef.GetTable(Line);
        // 6 marks the Y rows and sets MarkedOnly, 7 marks them only, 11 sets MarkedOnly with no mark.
        if StateNo in [6, 7] then
            if RecRef.FindSet() then
                repeat
                    if Format(RecRef.Field(2).Value) = 'Y' then
                        RecRef.Mark(true);
                until RecRef.Next() = 0;
        if StateNo in [6, 11] then
            RecRef.MarkedOnly(true);
    end;
}
