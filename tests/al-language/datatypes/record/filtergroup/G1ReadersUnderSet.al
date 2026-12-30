// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1ReadersObjects.al (enum 84620, tables 84621 and 84622, pages 84620 and 84628, report 84620,
//   query 84620, codeunits 84621 to 84623 and 84628)
// local object: a filter in group 1 stays on the table for the session, so no shared fixture table is used; the tests commit
// Area: a table has a filter in filter group 1 (the set), made by one Record variable. Who else sees or writes it: a temporary
//   Record or RecordRef that sets a filter in group 1, test pages, Page.Run, a report, a query, a count and a sum FlowField over the
//   table, another codeunit, a page background task, Commit, a rolled-back error, and a variable on another company. Two set kinds:
//   a stored field (codeunit 84629) and a lookup FlowField (codeunit 84625). Rows 1 to 6 (Tag equals Id); the set "Kind other than
//   B and C" leaves 135 on the stored field and 245 on the lookup field.
// Every test takes back the set before and after its call. "No set yet" means none at that moment.
// Expected text: the set kind, then the parts in call order, each starting with '|': pre / post / after / own / parent / child = the
//   rows of a fresh database variable (db), of a fresh temporary variable holding rows 1 to 6 (tmp), and the group 1 filters of a
//   fresh variable (g1); self = the rows of the temporary variable that made the call; p = the Ids the page shows (a trailing 0 is
//   the new line of a list in edit mode); r / q / c = the Ids the report, query or other codeunit read; f = the FlowFields of a
//   parent row; failed = the called code raised its error; other / otherg1 = rows and group 1 filters of the other company variable.
// Related: BgTaskWorkerFilterGroup1.al covers a page background task under a stored set in more detail.
// Not measured: exist, min, max, average and lookup FlowFields over the table; a reader with its own filter on a field of the set; a
//   query with a column method or two data items; a modal page under a lookup set; ListPart, CardPart, lookup page and a page with
//   OnFindRecord; XmlPort; a set changed by a second variable before a background task; a task that writes group 1 while the caller
//   has a lookup set and a second filter; exist and FlowFilter set kinds; StartSession (refused under this test runner).
// BC versions: measured on 28.5

codeunit 84629 "REC G1R Stored Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "G1R Cell";
        Assert: Codeunit Assert;

    local procedure Check(Call: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell.Go(Call, 'S'), Call);
    end;

    [Test]
    procedure TempSetView()
    begin
        Check('A_SetView', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|post db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C|self 35');
    end;

    [Test]
    procedure TempSetViewNoSet()
    begin
        Check('A_SetViewNoSet', 'S|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempSetRecFilter()
    begin
        Check('A_SetRecFilter', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|post db 5 tmp 5 g1 Id: 5, Kind: <>B&<>C|self 5');
    end;

    [Test]
    procedure TempSetRecFilterNoSet()
    begin
        Check('A_SetRecFilterNoSet', 'S|pre db 123456 tmp 123456 g1 |post db 5 tmp 5 g1 Id: 5|self 5');
    end;

    [Test]
    procedure TempCopyFilter()
    begin
        Check('A_CopyFilter', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|post db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C|self 35');
    end;

    [Test]
    procedure TempCopyFilterNoSet()
    begin
        Check('A_CopyFilterNoSet', 'S|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempRecordRefSetView()
    begin
        Check('A_RefSetView', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|post db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C|self 35');
    end;

    [Test]
    procedure TempRecordRefSetViewNoSet()
    begin
        Check('A_RefSetViewNoSet', 'S|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempSetRangeSecondField()
    begin
        Check('A_SetRangeSecond', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|post db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C|self 35');
    end;

    [Test]
    procedure TempSetRangeSecondFieldNoSet()
    begin
        Check('A_SetRangeSecondNoSet', 'S|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempNoGroup1Call()
    begin
        Check('A_Control', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|post db 135 tmp 135 g1 Kind: <>B&<>C|self 135');
    end;

    [Test]
    procedure CardOpenViewSetViewAdded()
    begin
        Check('B_CardView_SetView', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenViewSetRangeAdded()
    begin
        Check('B_CardView_SetRange', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenViewSetOnly()
    begin
        Check('B_CardView_None', 'S|p 135|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenEditSetViewAdded()
    begin
        Check('B_CardEdit_SetView', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenEditSetRangeAdded()
    begin
        Check('B_CardEdit_SetRange', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenEditSetOnly()
    begin
        Check('B_CardEdit_None', 'S|p 135|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenViewSetViewAdded()
    begin
        Check('B_ListView_SetView', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenViewSetRangeAdded()
    begin
        Check('B_ListView_SetRange', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenViewSetOnly()
    begin
        Check('B_ListView_None', 'S|p 135|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenEditSetViewAdded()
    begin
        Check('B_ListEdit_SetView', 'S|p 350|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenEditSetRangeAdded()
    begin
        Check('B_ListEdit_SetRange', 'S|p 350|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenEditSetOnly()
    begin
        Check('B_ListEdit_None', 'S|p 1350|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure PageRunCardSetViewAdded()
    begin
        Check('B_RunCard_SetView', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure PageRunCardSetRangeAdded()
    begin
        Check('B_RunCard_SetRange', 'S|p 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure PageRunCardSetOnly()
    begin
        Check('B_RunCard_None', 'S|p 135|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure PageRunListSetViewAdded()
    begin
        Check('B_RunList_SetView', 'S|p 350|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure PageRunListSetRangeAdded()
    begin
        Check('B_RunList_SetRange', 'S|p 350|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure PageRunListSetOnly()
    begin
        Check('B_RunList_None', 'S|p 1350|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure ReportSetViewAdded()
    begin
        Check('B_Report_SetView', 'S|r 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure ReportSetRangeAdded()
    begin
        Check('B_Report_SetRange', 'S|r 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure ReportSetOnly()
    begin
        Check('B_Report_None', 'S|r 135|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure QuerySetViewAdded()
    begin
        Check('B_Query_SetView', 'S|q 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure QuerySetRangeAdded()
    begin
        Check('B_Query_SetRange', 'S|q 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure QuerySetOnly()
    begin
        Check('B_Query_None', 'S|q 135|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure FlowFieldCountSumSetViewAdded()
    begin
        Check('B_FlowCount_SetView', 'S|f count 2 sum 8|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure FlowFieldCountSumSetRangeAdded()
    begin
        Check('B_FlowCount_SetRange', 'S|f count 2 sum 8|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure FlowFieldCountSumSetOnly()
    begin
        Check('B_FlowCount_None', 'S|f count 3 sum 9|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure OtherCodeunitSetViewAdded()
    begin
        Check('B_Codeunit_SetView', 'S|c 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure OtherCodeunitSetRangeAdded()
    begin
        Check('B_Codeunit_SetRange', 'S|c 35|after db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure OtherCodeunitSetOnly()
    begin
        Check('B_Codeunit_None', 'S|c 135|after db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure BackgroundTaskCallerHasSet()
    begin
        Check('C_PBT_Set', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|child db 123456 tmp 123456 g1 |parent db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure BackgroundTaskNoSet()
    begin
        Check('C_PBT_NoSet', 'S|pre db 123456 tmp 123456 g1 |child db 123456 tmp 123456 g1 |parent db 123456 tmp 123456 g1 ');
    end;

    [Test]
    procedure BackgroundTaskSetsInside()
    begin
        Check('C_PBT_Inside', 'S|pre db 123456 tmp 123456 g1 |child db 345 tmp 345 g1 Tag: 3..5|parent db 123456 tmp 123456 g1 ');
    end;

    [Test]
    procedure SetStaysAfterCommit()
    begin
        Check('D_Commit', 'S|pre db 135 tmp 135 g1 Kind: <>B&<>C|post db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure SetStaysAfterError()
    begin
        Check('D_ErrorAfter', 'S|post db 135 tmp 135 g1 Kind: <>B&<>C');
    end;

    [Test]
    procedure FilterAddedInAssertErrorStays()
    begin
        Check('D_SetInAssertError', 'S|post db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure FilterAddedInFailedCodeunitRunStays()
    begin
        Check('D_SetInRunFail', 'S|failed|post db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure FilterAddedInTryFunctionStays()
    begin
        Check('D_SetInTry', 'S|failed|post db 35 tmp 35 g1 Tag: 3..5, Kind: <>B&<>C');
    end;

    [Test]
    procedure TakeBackInAssertErrorStays()
    begin
        Check('D_TakeBackInAssertError', 'S|post db 123456 tmp 123456 g1 ');
    end;

    [Test]
    procedure OtherCompanyVariableReadsUnderSet()
    begin
        Check('D_Company', 'S|other 135|own db 135 tmp 135 g1 Kind: <>B&<>C|otherg1 Kind: <>B&<>C');
    end;

    [Test]
    procedure SetMadeByOtherCompanyVariableApplies()
    begin
        Check('D_CompanyHolder', 'S|other 135|own db 135 tmp 135 g1 Kind: <>B&<>C|otherg1 Kind: <>B&<>C');
    end;

    [PageHandler]
    procedure CardHandler(var Card: TestPage "G1R Card")
    var
        T: Text;
    begin
        if Card.First() then
            repeat
                T += Card.Id.Value();
            until not Card.Next();
        Cell.Note('|p ' + T);
    end;

    [PageHandler]
    procedure ListHandler(var List: TestPage "G1R List")
    var
        T: Text;
    begin
        if List.First() then
            repeat
                T += List.Id.Value();
            until not List.Next();
        Cell.Note('|p ' + T);
    end;
}

codeunit 84625 "REC G1R Lookup Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "G1R Cell";
        Assert: Codeunit Assert;

    local procedure Check(Call: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell.Go(Call, 'L'), Call);
    end;

    [Test]
    procedure TempSetView()
    begin
        Check('A_SetView', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|post db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C|self 45');
    end;

    [Test]
    procedure TempSetViewNoSet()
    begin
        Check('A_SetViewNoSet', 'L|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempSetRecFilter()
    begin
        Check('A_SetRecFilter', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|post db 5 tmp 5 g1 Id: 5, Lookup Kind: <>B&<>C|self 5');
    end;

    [Test]
    procedure TempSetRecFilterNoSet()
    begin
        Check('A_SetRecFilterNoSet', 'L|pre db 123456 tmp 123456 g1 |post db 5 tmp 5 g1 Id: 5|self 5');
    end;

    [Test]
    procedure TempCopyFilter()
    begin
        Check('A_CopyFilter', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|post db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C|self 45');
    end;

    [Test]
    procedure TempCopyFilterNoSet()
    begin
        Check('A_CopyFilterNoSet', 'L|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempRecordRefSetView()
    begin
        Check('A_RefSetView', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|post db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C|self 45');
    end;

    [Test]
    procedure TempRecordRefSetViewNoSet()
    begin
        Check('A_RefSetViewNoSet', 'L|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempSetRangeSecondField()
    begin
        Check('A_SetRangeSecond', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|post db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C|self 45');
    end;

    [Test]
    procedure TempSetRangeSecondFieldNoSet()
    begin
        Check('A_SetRangeSecondNoSet', 'L|pre db 123456 tmp 123456 g1 |post db 345 tmp 345 g1 Tag: 3..5|self 345');
    end;

    [Test]
    procedure TempNoGroup1Call()
    begin
        Check('A_Control', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|post db 245 tmp 245 g1 Lookup Kind: <>B&<>C|self 245');
    end;

    [Test]
    procedure CardOpenViewSetViewAdded()
    begin
        Check('B_CardView_SetView', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenViewSetRangeAdded()
    begin
        Check('B_CardView_SetRange', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenViewSetOnly()
    begin
        Check('B_CardView_None', 'L|p 245|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenEditSetViewAdded()
    begin
        Check('B_CardEdit_SetView', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenEditSetRangeAdded()
    begin
        Check('B_CardEdit_SetRange', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure CardOpenEditSetOnly()
    begin
        Check('B_CardEdit_None', 'L|p 245|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenViewSetViewAdded()
    begin
        Check('B_ListView_SetView', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenViewSetRangeAdded()
    begin
        Check('B_ListView_SetRange', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenViewSetOnly()
    begin
        Check('B_ListView_None', 'L|p 245|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenEditSetViewAdded()
    begin
        Check('B_ListEdit_SetView', 'L|p 450|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenEditSetRangeAdded()
    begin
        Check('B_ListEdit_SetRange', 'L|p 450|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ListOpenEditSetOnly()
    begin
        Check('B_ListEdit_None', 'L|p 2450|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure PageRunCardSetViewAdded()
    begin
        Check('B_RunCard_SetView', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure PageRunCardSetRangeAdded()
    begin
        Check('B_RunCard_SetRange', 'L|p 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure PageRunCardSetOnly()
    begin
        Check('B_RunCard_None', 'L|p 245|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure PageRunListSetViewAdded()
    begin
        Check('B_RunList_SetView', 'L|p 450|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure PageRunListSetRangeAdded()
    begin
        Check('B_RunList_SetRange', 'L|p 450|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure PageRunListSetOnly()
    begin
        Check('B_RunList_None', 'L|p 2450|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ReportSetViewAdded()
    begin
        Check('B_Report_SetView', 'L|r 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ReportSetRangeAdded()
    begin
        Check('B_Report_SetRange', 'L|r 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure ReportSetOnly()
    begin
        Check('B_Report_None', 'L|r 245|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    // The query ignores the lookup field filter of the set; its stored field filter (Tag) applies.
    [Test]
    procedure QuerySetViewAdded()
    begin
        Check('B_Query_SetView', 'L|q 345|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure QuerySetRangeAdded()
    begin
        Check('B_Query_SetRange', 'L|q 345|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure QuerySetOnly()
    begin
        Check('B_Query_None', 'L|q 123456|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure FlowFieldCountSumSetViewAdded()
    begin
        Check('B_FlowCount_SetView', 'L|f count 2 sum 9|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure FlowFieldCountSumSetRangeAdded()
    begin
        Check('B_FlowCount_SetRange', 'L|f count 2 sum 9|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure FlowFieldCountSumSetOnly()
    begin
        Check('B_FlowCount_None', 'L|f count 3 sum 11|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure OtherCodeunitSetViewAdded()
    begin
        Check('B_Codeunit_SetView', 'L|c 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure OtherCodeunitSetRangeAdded()
    begin
        Check('B_Codeunit_SetRange', 'L|c 45|after db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure OtherCodeunitSetOnly()
    begin
        Check('B_Codeunit_None', 'L|c 245|after db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure BackgroundTaskCallerHasSet()
    begin
        Check('C_PBT_Set', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|child db 123456 tmp 123456 g1 |parent db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure BackgroundTaskNoSet()
    begin
        Check('C_PBT_NoSet', 'L|pre db 123456 tmp 123456 g1 |child db 123456 tmp 123456 g1 |parent db 123456 tmp 123456 g1 ');
    end;

    [Test]
    procedure BackgroundTaskSetsInside()
    begin
        Check('C_PBT_Inside', 'L|pre db 123456 tmp 123456 g1 |child db 345 tmp 345 g1 Tag: 3..5|parent db 123456 tmp 123456 g1 ');
    end;

    [Test]
    procedure SetStaysAfterCommit()
    begin
        Check('D_Commit', 'L|pre db 245 tmp 245 g1 Lookup Kind: <>B&<>C|post db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure SetStaysAfterError()
    begin
        Check('D_ErrorAfter', 'L|post db 245 tmp 245 g1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure FilterAddedInAssertErrorStays()
    begin
        Check('D_SetInAssertError', 'L|post db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure FilterAddedInFailedCodeunitRunStays()
    begin
        Check('D_SetInRunFail', 'L|failed|post db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure FilterAddedInTryFunctionStays()
    begin
        Check('D_SetInTry', 'L|failed|post db 45 tmp 45 g1 Tag: 3..5, Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure TakeBackInAssertErrorStays()
    begin
        Check('D_TakeBackInAssertError', 'L|post db 123456 tmp 123456 g1 ');
    end;

    [Test]
    procedure OtherCompanyVariableReadsUnderSet()
    begin
        Check('D_Company', 'L|other 245|own db 245 tmp 245 g1 Lookup Kind: <>B&<>C|otherg1 Lookup Kind: <>B&<>C');
    end;

    [Test]
    procedure SetMadeByOtherCompanyVariableApplies()
    begin
        Check('D_CompanyHolder', 'L|other 245|own db 245 tmp 245 g1 Lookup Kind: <>B&<>C|otherg1 Lookup Kind: <>B&<>C');
    end;

    [PageHandler]
    procedure CardHandler(var Card: TestPage "G1R Card")
    var
        T: Text;
    begin
        if Card.First() then
            repeat
                T += Card.Id.Value();
            until not Card.Next();
        Cell.Note('|p ' + T);
    end;

    [PageHandler]
    procedure ListHandler(var List: TestPage "G1R List")
    var
        T: Text;
    begin
        if List.First() then
            repeat
                T += List.Id.Value();
            until not List.Next();
        Cell.Note('|p ' + T);
    end;
}
