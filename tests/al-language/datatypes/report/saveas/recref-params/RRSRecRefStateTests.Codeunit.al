// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-execute-method
// Scope: in-scope
// local object: table 69152 "RRS Row", codeunit 69152 "RRS Log", reports 69152 "RRS Plain",
// 69153 "RRS Sorted" (DataItemTableView sorting(Grp, Id)) and 69154 "RRS Where" (the same sorting with
// where(Grp = const('X'))) (RrsObjects.al)
//
// Which state of the RecordRef's record reaches the data item, when the report also gets request page
// parameters that hold no filter. Each test runs static Execute, static SaveAs, Execute and SaveAs on a
// report variable, and expects the same from all four.

codeunit 69153 "RRS RecRef State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RRS Log";
        EmptyReportErr: Label 'The report couldn’t be generated, because it was empty. Adjust your filters and try again.', Locked = true;

    local procedure Seed()
    var
        Row: Record "RRS Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 6 do begin
            Row.Id := I;
            if I in [1, 3, 4, 6] then
                Row.Grp := 'X'
            else
                Row.Grp := 'Y';
            case I of
                1:
                    Row.Num := 30;
                2:
                    Row.Num := 10;
                3:
                    Row.Num := 50;
                4:
                    Row.Num := 20;
                5:
                    Row.Num := 60;
                6:
                    Row.Num := 40;
            end;
            Row.Insert();
        end;
        Log.Take();
    end;

    // State: 1 key without a table key, 2 primary key field descending, 3 key with one descending field,
    // 4 filter in group -1, 5 filter in group 10, 6 SetLoadFields, 7 standing in group 2.
    local procedure Open(State: Integer; var RecRef: RecordRef)
    var
        Row: Record "RRS Row";
    begin
        Seed();
        case State of
            1:
                Row.SetCurrentKey(Num);
            2:
                Row.SetAscending(Id, false);
            3:
                begin
                    Row.SetCurrentKey(Grp, Id);
                    Row.SetAscending(Grp, false);
                end;
            4:
                begin
                    Row.FilterGroup(-1);
                    Row.SetRange(Grp, 'Y');
                    Row.FilterGroup(0);
                end;
            5:
                begin
                    Row.FilterGroup(10);
                    Row.SetRange(Grp, 'Y');
                    Row.FilterGroup(0);
                end;
            6:
                Row.SetLoadFields(Grp);
            7:
                Row.FilterGroup(2);
        end;
        RecRef.GetTable(Row);
    end;

    local procedure Params(Name: Text; Id: Integer): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + Name + '" id="' + Format(Id) +
            '"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    // Route: 1 static Execute, 2 static SaveAs, 3 variable Execute, 4 variable SaveAs.
    local procedure RunReport(ReportNo: Integer; Route: Integer; var RecRef: RecordRef)
    var
        TempBlob: Codeunit "Temp Blob";
        Plain: Report "RRS Plain";
        Sorted: Report "RRS Sorted";
        Where: Report "RRS Where";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case ReportNo of
            Report::"RRS Plain":
                case Route of
                    1:
                        Report.Execute(ReportNo, Params('RRS Plain', ReportNo), RecRef);
                    2:
                        Report.SaveAs(ReportNo, Params('RRS Plain', ReportNo), ReportFormat::Xml, OutS, RecRef);
                    3:
                        Plain.Execute(Params('RRS Plain', ReportNo), RecRef);
                    4:
                        Plain.SaveAs(Params('RRS Plain', ReportNo), ReportFormat::Xml, OutS, RecRef);
                end;
            Report::"RRS Sorted":
                case Route of
                    1:
                        Report.Execute(ReportNo, Params('RRS Sorted', ReportNo), RecRef);
                    2:
                        Report.SaveAs(ReportNo, Params('RRS Sorted', ReportNo), ReportFormat::Xml, OutS, RecRef);
                    3:
                        Sorted.Execute(Params('RRS Sorted', ReportNo), RecRef);
                    4:
                        Sorted.SaveAs(Params('RRS Sorted', ReportNo), ReportFormat::Xml, OutS, RecRef);
                end;
            Report::"RRS Where":
                case Route of
                    1:
                        Report.Execute(ReportNo, Params('RRS Where', ReportNo), RecRef);
                    2:
                        Report.SaveAs(ReportNo, Params('RRS Where', ReportNo), ReportFormat::Xml, OutS, RecRef);
                    3:
                        Where.Execute(Params('RRS Where', ReportNo), RecRef);
                    4:
                        Where.SaveAs(Params('RRS Where', ReportNo), ReportFormat::Xml, OutS, RecRef);
                end;
        end;
    end;

    local procedure Check(Expected: Text; State: Integer; ReportNo: Integer)
    var
        RecRef: RecordRef;
        Route: Integer;
    begin
        for Route := 1 to 4 do begin
            Clear(RecRef);
            Open(State, RecRef);
            RunReport(ReportNo, Route, RecRef);
            Assert.AreEqual(Expected, Log.Take(), 'view and rows of route ' + Format(Route));
        end;
    end;

    // Execute (routes 1 and 3) raises the empty-report error, SaveAs (routes 2 and 4) ends and reads nothing.
    local procedure ExecuteRaisesOutcome(): Text
    var
        Read: Text;
    begin
        Read := 'read {VERSION(1) SORTING(Field2,Field1)}';
        exit('1=' + EmptyReportErr + ';2=' + Read + ';3=' + EmptyReportErr + ';4=' + Read + ';');
    end;

    // No row passes. Each route ends either with the empty-report error or without an error.
    local procedure CheckEmpty(Expected: Text; State: Integer; ReportNo: Integer)
    var
        RecRef: RecordRef;
        Outcome: Text;
        Route: Integer;
    begin
        for Route := 1 to 4 do begin
            Clear(RecRef);
            Open(State, RecRef);
            Commit();
            asserterror begin
                RunReport(ReportNo, Route, RecRef);
                Error('read %1', Log.Take());
            end;
            Outcome += Format(Route) + '=' + GetLastErrorText() + ';';
            Log.Take();
        end;
        Assert.AreEqual(Expected, Outcome, 'outcome of each route');
    end;

    [Test]
    procedure KeyWithoutTableKeyAppliesWithoutView()
    begin
        Check('{VERSION(1) SORTING(Field3)}241635', 1, Report::"RRS Plain");
    end;

    [Test]
    procedure TableViewSortingWinsOverKeyWithoutTableKey()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1)}134625', 1, Report::"RRS Sorted");
    end;

    [Test]
    procedure TableViewSortingAndWhereWinOverKeyWithoutTableKey()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1)}1346', 1, Report::"RRS Where");
    end;

    [Test]
    procedure SetAscendingAppliesWithoutView()
    begin
        Check('{VERSION(1) SORTING(Field1) ORDER(1)}654321', 2, Report::"RRS Plain");
    end;

    [Test]
    procedure SetAscendingIsDroppedByTableViewSorting()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1)}134625', 2, Report::"RRS Sorted");
    end;

    [Test]
    procedure SetAscendingIsDroppedByTableViewSortingAndWhere()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1)}1346', 2, Report::"RRS Where");
    end;

    [Test]
    procedure OneDescendingKeyFieldAppliesWithoutView()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1) ORDER(1,0)}251346', 3, Report::"RRS Plain");
    end;

    [Test]
    procedure OneDescendingKeyFieldStaysUnderSameTableViewKey()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1) ORDER(1,0)}251346', 3, Report::"RRS Sorted");
    end;

    [Test]
    procedure OneDescendingKeyFieldStaysUnderSameTableViewKeyAndWhere()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1) ORDER(1,0)}1346', 3, Report::"RRS Where");
    end;

    [Test]
    procedure FilterGroupMinus1AppliesWithoutView()
    begin
        Check('{VERSION(1) SORTING(Field1)}25', 4, Report::"RRS Plain");
    end;

    [Test]
    procedure FilterGroupMinus1AppliesUnderTableViewSorting()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1)}25', 4, Report::"RRS Sorted");
    end;

    [Test]
    procedure FilterGroupMinus1AndTableViewWhereBothApply()
    begin
        CheckEmpty(ExecuteRaisesOutcome(),4, Report::"RRS Where");
    end;

    [Test]
    procedure FilterGroup10AppliesWithoutView()
    begin
        Check('{VERSION(1) SORTING(Field1)}25', 5, Report::"RRS Plain");
    end;

    [Test]
    procedure FilterGroup10AppliesUnderTableViewSorting()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1)}25', 5, Report::"RRS Sorted");
    end;

    [Test]
    procedure FilterGroup10AndTableViewWhereBothApply()
    begin
        CheckEmpty(ExecuteRaisesOutcome(),5, Report::"RRS Where");
    end;

    [Test]
    procedure SetLoadFieldsKeepsAllRowsWithoutView()
    begin
        Check('{VERSION(1) SORTING(Field1)}123456', 6, Report::"RRS Plain");
    end;

    [Test]
    procedure SetLoadFieldsKeepsTableViewRows()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1)}1346', 6, Report::"RRS Where");
    end;

    [Test]
    procedure StandingInFilterGroup2KeepsAllRowsWithoutView()
    begin
        Check('{VERSION(1) SORTING(Field1)}123456', 7, Report::"RRS Plain");
    end;

    [Test]
    procedure StandingInFilterGroup2ShowsTableViewWhereInGetView()
    begin
        Check('{VERSION(1) SORTING(Field2,Field1) WHERE(Field2=1(X))}1346', 7, Report::"RRS Where");
    end;
}
