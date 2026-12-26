// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10646 (runner pull request 11262, review round 5).
// Area: a report, an XmlPort and a page read a table after a filter in filter group 1 (Flag = true, rows 2 and 4 of 1 to 5)
//   was set by another variable. The object is handed a variable that never had a filter. Live: the filter is set.
//   Back: taken back after SetTableView, before the object runs. Other: replaced by a filter on Tag (rows 3 to 5) at that
//   point. New: set for the first time at that point. The last row of a page is its new line (0).
//   GetViewBoolean: the text of a Boolean filter in Record.GetView(false) and RecordRef.GetView(false).
// Uses the table, report, page and helper codeunits of RECFG1StaleLoop.Codeunit.al.
// BC versions: 28.5 (measured with a standalone app); 27.5 and 29.0 by the corpus CI

xmlport 63300 "REC FG1 SL Port"
{
    Direction = Export;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 SL Rows")
            {
                fieldelement(Id; Rows.Id) { }

                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "REC FG1 SL Log";
                begin
                    Log.Add(Rows.Id);
                end;
            }
        }
    }
}

table 63304 "REC FG1 SL Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63315 "REC FG1 SL Readers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Group1_StaleReaders_Report_Live()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Rep: Report "REC FG1 SL Report";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        Rep.SetTableView(C);
        Rep.UseRequestPage(false);
        Rep.Run();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Report_Live', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Report_Live', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_XmlPort_Live()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "REC FG1 SL Port";
        B: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        B.Data.CreateOutStream(Os);
        Port.SetTableView(C);
        Port.SetDestination(Os);
        Port.Export();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_XmlPort_Live', Log.Seen());
        Observer.Expect('Group1_StaleReaders_XmlPort_Live', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadersModalHandler')]
    procedure Group1_StaleReaders_Page_Live()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Pg: Page "REC FG1 SL Page";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        Pg.SetTableView(C);
        Pg.RunModal();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Page_Live', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Page_Live', '2 4 0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_Report_Back()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Rep: Report "REC FG1 SL Report";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        Rep.SetTableView(C);
        NoFilter(A);
        Rep.UseRequestPage(false);
        Rep.Run();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Report_Back', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Report_Back', '1 2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_XmlPort_Back()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "REC FG1 SL Port";
        B: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        B.Data.CreateOutStream(Os);
        Port.SetTableView(C);
        NoFilter(A);
        Port.SetDestination(Os);
        Port.Export();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_XmlPort_Back', Log.Seen());
        Observer.Expect('Group1_StaleReaders_XmlPort_Back', '1 2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadersModalHandler')]
    procedure Group1_StaleReaders_Page_Back()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Pg: Page "REC FG1 SL Page";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        Pg.SetTableView(C);
        NoFilter(A);
        Pg.RunModal();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Page_Back', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Page_Back', '1 2 3 4 5 0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_Report_Other()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Rep: Report "REC FG1 SL Report";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        Rep.SetTableView(C);
        TagFilter(A);
        Rep.UseRequestPage(false);
        Rep.Run();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Report_Other', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Report_Other', '3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_XmlPort_Other()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "REC FG1 SL Port";
        B: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        B.Data.CreateOutStream(Os);
        Port.SetTableView(C);
        TagFilter(A);
        Port.SetDestination(Os);
        Port.Export();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_XmlPort_Other', Log.Seen());
        Observer.Expect('Group1_StaleReaders_XmlPort_Other', '3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadersModalHandler')]
    procedure Group1_StaleReaders_Page_Other()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Pg: Page "REC FG1 SL Page";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        Pg.SetTableView(C);
        TagFilter(A);
        Pg.RunModal();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Page_Other', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Page_Other', '3 4 5 0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_Report_New()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Rep: Report "REC FG1 SL Report";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        Commit();
        Rep.SetTableView(C);
        FlagFilter(A);
        Rep.UseRequestPage(false);
        Rep.Run();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Report_New', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Report_New', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_XmlPort_New()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "REC FG1 SL Port";
        B: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        Commit();
        B.Data.CreateOutStream(Os);
        Port.SetTableView(C);
        FlagFilter(A);
        Port.SetDestination(Os);
        Port.Export();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_XmlPort_New', Log.Seen());
        Observer.Expect('Group1_StaleReaders_XmlPort_New', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadersModalHandler')]
    procedure Group1_StaleReaders_Page_New()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
        Pg: Page "REC FG1 SL Page";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        Commit();
        Pg.SetTableView(C);
        FlagFilter(A);
        Pg.RunModal();
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_Page_New', Log.Seen());
        Observer.Expect('Group1_StaleReaders_Page_New', '2 4 0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_ReportRun_Live()
    var
        A, C : Record "REC FG1 SL Rows";
        Lib: Codeunit "REC FG1 SL Lib";
        Log: Codeunit "REC FG1 SL Log";
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        NoFilter(A);
        Log.Start();
        FlagFilter(A);
        Commit();
        Report.Run(Report::"REC FG1 SL Report", false, false, C);
        NoFilter(A);
        Observer.Observe('Group1_StaleReaders_ReportRun_Live', Log.Seen());
        Observer.Expect('Group1_StaleReaders_ReportRun_Live', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_True()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetRange(Flag, true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_True', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_True', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_False()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetRange(Flag, false);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_False', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_False', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_NotTrue()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '<>%1', true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_NotTrue', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_NotTrue', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(<>1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_Either()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '%1|%2', false, true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_Either', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_Either', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(0|1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_Range()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetRange(Flag, false, true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_Range', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_Range', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(0..1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_Greater()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '>%1', false);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_Greater', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_Greater', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(>0))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_GreaterEqual()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '>=%1', true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_GreaterEqual', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_GreaterEqual', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(>=1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_Less()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '<%1', true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_Less', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_Less', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(<1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_LessEqual()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '<=%1', false);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_LessEqual', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_LessEqual', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(<=0))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_And()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '<>%1&<>%2', false, true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_And', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_And', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(<>0&<>1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_OpenFrom()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '%1..', true);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_OpenFrom', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_OpenFrom', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(1..))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_OpenTo()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetFilter(Flag, '..%1', false);
        O := C.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_OpenTo', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_OpenTo', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(..0))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_RecordRef()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        C.SetRange(Flag, true);
        R.GetTable(C);
        O := R.GetView(false);
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_RecordRef', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_RecordRef', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(1))');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleReaders_GetViewBoolean_SetViewBack()
    var
        C, D : Record "REC FG1 SL Rows";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        D.SetView('VERSION(1) SORTING(Field1) WHERE(Field3=1(0))');
        O := D.GetFilters();
        Observer.Observe('Group1_StaleReaders_GetViewBoolean_SetViewBack', O);
        Observer.Expect('Group1_StaleReaders_GetViewBoolean_SetViewBack', 'Flag: No');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ReadersModalHandler(var P: TestPage "REC FG1 SL Page")
    var
        Log: Codeunit "REC FG1 SL Log";
    begin
        if P.First() then
            repeat
                Log.Add(P.Id.AsInteger());
            until not P.Next();
    end;

    local procedure FlagFilter(var A: Record "REC FG1 SL Rows")
    begin
        A.FilterGroup(1);
        A.SetRange(Flag, true);
        A.FilterGroup(0);
    end;

    local procedure TagFilter(var A: Record "REC FG1 SL Rows")
    begin
        A.FilterGroup(1);
        A.SetRange(Flag);
        A.SetRange(Tag, 1, 3);
        A.FilterGroup(0);
    end;

    local procedure NoFilter(var A: Record "REC FG1 SL Rows")
    begin
        A.FilterGroup(1);
        A.SetRange(Flag);
        A.SetRange(Tag);
        A.FilterGroup(0);
    end;
}
