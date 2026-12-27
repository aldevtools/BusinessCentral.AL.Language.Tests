// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of ByValueReportCallerObjects.al (74385..74391) and, for the BVS_ tests,
//   of ByValueValidateReportShapes.al
// local object: the cells of the by-value view when a report starts the Validate (al-runner issue 10586, item 2, outside report by
//   pri-kise; runner pull request 10505). Codeunit "BVR Tests", ids 74390.
// Probe: Row.Validate(Code) on a record that a report's code holds; the OnValidate of BVR Row calls Take(Rec, 'copy'), a table procedure
//   with a by-value Record parameter. The cells record, for the caller before the Validate ('caller before'), the by-value copy in Take
//   ('copy'), a Find and a Count on the copy ('copy find': FindFirst, FindLast and the rows of FindSet), the Rec in the trigger ('trigger
//   rec') and the caller after ('caller after'): the loaded fields, the filters of every group from -1 to 7, the group the record stands
//   in, the Count, the current key, the order, MarkedOnly, the row and the Code.
//   - <Caller>_S<nn>_<shape>: the caller is Rep.ValidateLocal / Rep.ValidateGlobal called by the test (ProcLocal, ProcGlobal) or a
//     report trigger of a run (PreReport, PreDataItem, GetRec = OnAfterGetRecord for row 3, PostDataItem, PostReport), or a trigger that
//     calls ValidateLocal (PreCallsProc, GetRecCallsProc) or uses the global record (PreReportGlobal, PreDataItemGlobal,
//     GetRecGlobal). The record is shaped by S01..S22: Get(3) with no filter; a filter in group 0, 1, 2, 3, 4, 5 and -1; groups 0, 1
//     and 2 together; the key Name, with and without a group 0 filter; Ascending false; SetLoadFields before a Get or a FindFirst; the
//     record standing in group 1, 2 and 4; a mark with MarkedOnly; a record that was not read (Init, Id := 3); FindFirst with a filter.
//   - <Trigger>Row_D<nn>_<view>: the caller is the data item's own record Row in OnAfterGetRecord (GetRecRow), OnPreDataItem
//     (PreDataItemRow) or OnPostDataItem (PostDataItemRow), after SetTableView with a filter in group 0, 1 or 2, a key, descending,
//     SetLoadFields or a filter in groups 0 and 1; GetRecRowInProc: a report procedure called from OnAfterGetRecord validates Row.
//     *_ReportViewDataItem: the DataItemTableView of BVR Report View (sorting(Name) where(Status = const(Open))).
//   - Route_<route>_<caller>_<shape>: the same cells run with RunModal (UseRequestPage false), Run and RunModal with a request page the
//     test's request page handler closes with OK, the same with a handler that sets a filter on the data item (RunReqFilter), and
//     Report.SaveAs of the dataset report in the format Xml (SaveAs).
// Facts: see the Expect lines; the by-value copy holds the same view in every cell (filter in no group, key Id ascending, the Count of the
//   whole table, all fields loaded), whoever the caller and whatever its view; the one exception is filter group 1, which every record
//   variable of the table shares (FilterGroup1AcrossVariables.al).
// BC versions: values observed on BC 27.5, 28.5 and 29.0 (the same on all three); the CI run of the pull request confirms them.
codeunit 74390 "BVR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "BVR Row";
        Log: Codeunit "BVR Log";
        i: Integer;
    begin
        Row.FilterGroup(1);
        Row.SetRange(Id);
        Row.SetRange(Name);
        Row.SetRange(Status);
        Row.SetRange(Amount);
        Row.SetRange(Code);
        Row.FilterGroup(0);
        Row.Reset();
        for i := 1 to 5 do begin
            if not Row.Get(i) then begin
                Row.Init();
                Row.Id := i;
                Row.Insert();
            end;
            Row.Name := CopyStr('ABCDE', i, 1);
            Row.Status := (i + 1) mod 2;
            Row.Amount := i * 10;
            Row.Code := '';
            Row.Modify();
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Observe(var Observer: Codeunit "Probe Observer"; var Log: Codeunit "BVR Log")
    begin
        Observer.Observe('caller before', Log.Take('caller before'));
        Observer.Observe('copy', Log.Take('copy'));
        Observer.Observe('copy find', Log.Take('copy find'));
        Observer.Observe('trigger rec', Log.Take('trigger rec'));
        Observer.Observe('caller after', Log.Take('caller after'));
    end;

    [RequestPageHandler]
    procedure ReqHandler(var RP: TestRequestPage "BVR Report")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure ReqFilterHandler(var RP: TestRequestPage "BVR Report")
    begin
        RP.Row.SetFilter(Status, 'Open');
        RP.OK().Invoke();
    end;

    [Test]
    procedure ProcLocal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S04_G2Name()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(4);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S05_G4Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(5);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S06_GMinus1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(6);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S07_G3Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(7);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S08_G5Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(8);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S09_G0G1G2()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(9);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=5 set=4');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(10);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S11_KeyNameG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(11);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(12);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(13);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S14_LoadFieldsG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(14);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(15);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S16_StandG2G0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(16);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(17);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S18_NoRead()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(18);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S19_FindFirstG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(19);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S21_LoadFieldsFirst()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(21);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/false filters={} group=0 count=5 key=Id id=1 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S22_LoadFieldsFirstG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(22);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/false filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=2 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcLocal_S20_StandG4()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateLocal(20);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S04_G2Name()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 4);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S05_G4Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 5);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S06_GMinus1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 6);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S07_G3Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 7);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S08_G5Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 8);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S09_G0G1G2()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 9);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=5 set=4');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S11_KeyNameG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 11);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S14_LoadFieldsG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 14);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S16_StandG2G0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 16);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S18_NoRead()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 18);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S19_FindFirstG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 19);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S21_LoadFieldsFirst()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 21);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/false filters={} group=0 count=5 key=Id id=1 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S22_LoadFieldsFirstG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 22);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/false filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=2 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReport_S20_StandG4()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 20);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S04_G2Name()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 4);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S05_G4Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 5);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={4:Id: <>5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S06_GMinus1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 6);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={-1:Id: 3|4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S07_G3Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 7);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={3:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S08_G5Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 8);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={5:Id: <>1;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S09_G0G1G2()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 9);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=5 set=4');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;2:Name: <>E;} group=0 count=1 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S11_KeyNameG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 11);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S14_LoadFieldsG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 14);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S16_StandG2G0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 16);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=2 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S18_NoRead()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 18);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S19_FindFirstG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 19);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Id: 3.., Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S21_LoadFieldsFirst()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 21);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/false filters={} group=0 count=5 key=Id id=1 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=1 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S22_LoadFieldsFirstG0()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 22);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/false filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=2 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Posted;} group=0 count=2 key=Id id=2 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRec_S20_StandG4()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 20);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={4:Id: <>5;} group=4 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(10);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(12);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(13);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(15);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure ProcGlobal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateGlobal(17);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItem_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(4, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItem_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(6, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostReport_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(7, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreCallsProc_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(8, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecCallsProc_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemGlobal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(13, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecGlobal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(14, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S12_Descending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 12);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S15_StandG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 15);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=1 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreReportGlobal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(15, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D01_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemRow_D01_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(11, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=false/false filters={} group=0 count=5 key=Id id=0 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=0 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=0 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=0 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItemRow_D01_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(12, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=5 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=5 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=5 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=5 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D02_TableViewStatus()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetRange(Status, RowFilter.Status::Open);
        Rep.SetTableView(RowFilter);
        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemRow_D02_TableViewStatus()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetRange(Status, RowFilter.Status::Open);
        Rep.SetTableView(RowFilter);
        Rep.Setup(11, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=false/false filters={0:Status: Open;} group=0 count=3 key=Id id=0 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=0 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=0 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=0 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItemRow_D02_TableViewStatus()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetRange(Status, RowFilter.Status::Open);
        Rep.SetTableView(RowFilter);
        Rep.Setup(12, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=5 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=5 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=5 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=5 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D03_TableViewKeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetCurrentKey(Name);
        Rep.SetTableView(RowFilter);
        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D04_TableViewDescending()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetAscending(Id, false);
        Rep.SetTableView(RowFilter);
        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id descending id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D05_TableViewG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.FilterGroup(1);
        RowFilter.SetRange(Id, 2, 4);
        RowFilter.FilterGroup(0);
        Rep.SetTableView(RowFilter);
        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemRow_D05_TableViewG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.FilterGroup(1);
        RowFilter.SetRange(Id, 2, 4);
        RowFilter.FilterGroup(0);
        Rep.SetTableView(RowFilter);
        Rep.Setup(11, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=false/false filters={1:Id: 2..4;} group=0 count=3 key=Id id=0 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=0 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=0 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=0 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItemRow_D05_TableViewG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.FilterGroup(1);
        RowFilter.SetRange(Id, 2, 4);
        RowFilter.FilterGroup(0);
        Rep.SetTableView(RowFilter);
        Rep.Setup(12, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=4 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=4 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=4 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=4 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D06_TableViewG2()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.FilterGroup(2);
        RowFilter.SetFilter(Name, '<>D');
        RowFilter.FilterGroup(0);
        Rep.SetTableView(RowFilter);
        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={2:Name: <>D;} group=0 count=4 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D07_TableViewLoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetLoadFields(Name);
        Rep.SetTableView(RowFilter);
        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_D08_TableViewG0G1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetRange(Status, RowFilter.Status::Open);
        RowFilter.FilterGroup(1);
        RowFilter.SetRange(Id, 2, 5);
        RowFilter.FilterGroup(0);
        Rep.SetTableView(RowFilter);
        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..5;} group=0 count=4 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=5 set=4');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;1:Id: 2..5;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRowInProc_D01_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(16, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRowInProc_D02_TableViewStatus()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.SetRange(Status, RowFilter.Status::Open);
        Rep.SetTableView(RowFilter);
        Rep.Setup(16, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRowInProc_D05_TableViewG1()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        RowFilter: Record "BVR Row";
    begin
        Seed();
        RowFilter.FilterGroup(1);
        RowFilter.SetRange(Id, 2, 4);
        RowFilter.FilterGroup(0);
        Rep.SetTableView(RowFilter);
        Rep.Setup(16, 0);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecRow_ReportViewDataItem()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep2: Report "BVR Report View";
    begin
        Seed();

        Rep2.Setup(10, 0);
        Rep2.UseRequestPage(false);
        Rep2.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PreDataItemRow_ReportViewDataItem()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep2: Report "BVR Report View";
    begin
        Seed();

        Rep2.Setup(11, 0);
        Rep2.UseRequestPage(false);
        Rep2.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=false/false filters={2:Status: Open;} group=0 count=3 key=Name id=0 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=0 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=0 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=0 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure PostDataItemRow_ReportViewDataItem()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep2: Report "BVR Report View";
    begin
        Seed();

        Rep2.Setup(12, 0);
        Rep2.UseRequestPage(false);
        Rep2.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=5 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=5 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=5 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={2:Status: Open;} group=0 count=3 key=Name id=5 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_PreReport_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 1);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_PreReport_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 1);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_PreReport_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 1);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_PreReport_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(3, 1);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_PreReport_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 1);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_PreReport_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 2);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_PreReport_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 2);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_PreReport_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 2);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_PreReport_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(3, 2);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_PreReport_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 2);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_PreReport_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 3);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_PreReport_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 3);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_PreReport_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 3);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_PreReport_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(3, 3);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_PreReport_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(3, 3);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_GetRec_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 1);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_GetRec_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 1);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_GetRec_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 1);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_GetRec_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(5, 1);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_GetRec_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 1);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_GetRec_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 2);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_GetRec_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 2);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_GetRec_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 2);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_GetRec_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(5, 2);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_GetRec_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 2);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_GetRec_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 3);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_GetRec_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 3);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_GetRec_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 3);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_GetRec_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(5, 3);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_GetRec_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(5, 3);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_GetRecCallsProc_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 1);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_GetRecCallsProc_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 1);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_GetRecCallsProc_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 1);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_GetRecCallsProc_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(9, 1);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_GetRecCallsProc_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 1);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_GetRecCallsProc_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 2);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_GetRecCallsProc_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 2);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_GetRecCallsProc_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 2);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_GetRecCallsProc_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(9, 2);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_GetRecCallsProc_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 2);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_GetRecCallsProc_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 3);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_GetRecCallsProc_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 3);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_GetRecCallsProc_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 3);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_GetRecCallsProc_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(9, 3);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_GetRecCallsProc_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(9, 3);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_RunModal_GetRecRow_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(10, 0);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunReqPage_GetRecRow_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(10, 0);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure Route_RunModalReqPage_GetRecRow_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(10, 0);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure Route_SaveAs_GetRecRow_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep3: Report "BVR Report Dataset";
        OutStr: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        Seed();

        Rep3.Setup(10, 0);
        Blob.CreateOutStream(OutStr);
        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=false/false filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqFilterHandler')]
    procedure Route_RunReqFilter_GetRecRow_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(10, 0);
        Rep.UseRequestPage(true);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTemp(1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTempGlobal(1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocalPreReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(17, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobalGetRec_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(20, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitLocal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallLocal(Rep, 1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallGlobal(Rep, 1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitOwnLocal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallOwnLocal(1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTemp(2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTempGlobal(2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocalPreReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(17, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobalGetRec_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(20, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitLocal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallLocal(Rep, 2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallGlobal(Rep, 2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitOwnLocal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallOwnLocal(2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTemp(3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTempGlobal(3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocalPreReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(17, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobalGetRec_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(20, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitLocal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallLocal(Rep, 3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallGlobal(Rep, 3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitOwnLocal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallOwnLocal(3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTemp(10);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTempGlobal(10);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocalPreReport_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(17, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobalGetRec_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(20, 10);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitLocal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallLocal(Rep, 10);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitGlobal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallGlobal(Rep, 10);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitOwnLocal_S10_KeyName()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallOwnLocal(10);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Name id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTemp(13);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTempGlobal(13);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocalPreReport_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(17, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobalGetRec_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(20, 13);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitLocal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallLocal(Rep, 13);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitGlobal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallGlobal(Rep, 13);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitOwnLocal_S13_LoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallOwnLocal(13);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTemp(17);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.ValidateTempGlobal(17);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempLocalPreReport_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(17, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempGlobalGetRec_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Rep.Setup(20, 17);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitLocal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallLocal(Rep, 17);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitGlobal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallGlobal(Rep, 17);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure FromCodeunitOwnLocal_S17_Marked()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Cu.CallOwnLocal(17);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=1 key=Id markedonly id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PreReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 1);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PreReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 1);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PreReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 1);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_GetRec_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 1);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_GetRec_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 1);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_GetRec_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 1);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PostReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 1);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PostReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 1);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PostReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 1);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PreReportGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 1);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PreReportGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 1);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PreReportGlobal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 1);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PreReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 2);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PreReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 2);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PreReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 2);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_GetRec_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 2);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_GetRec_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 2);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_GetRec_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 2);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PostReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 2);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PostReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 2);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PostReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 2);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PreReportGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 2);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PreReportGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 2);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PreReportGlobal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 2);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PreReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 3);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PreReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 3);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PreReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(3, 3);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_GetRec_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 3);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_GetRec_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 3);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_GetRec_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(5, 3);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PostReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 3);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PostReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 3);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PostReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(7, 3);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRun_PreReportGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 3);
        Report.Run(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure StaticRunModal_PreReportGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 3);
        Report.RunModal(Report::"BVR Report", false);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure StaticRunReqPage_PreReportGlobal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
        Cu: Codeunit "BVR Caller";
    begin
        Seed();

        Log.SetStatic(15, 3);
        Report.Run(Report::"BVR Report", true);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempDataItem_GetRecRow_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report Temp";
    begin
        Seed();

        Rep.Setup(1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempDataItem_GetRecRow_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report Temp";
    begin
        Seed();

        Rep.Setup(2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempSubsetLocal_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateTempSubset(1);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempSubsetPreReport_S01_Get3()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(21, 1);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempSubsetLocal_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateTempSubset(2);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempSubsetPreReport_S02_G0Status()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(21, 2);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={0:Status: Open;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempSubsetLocal_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.ValidateTempSubset(3);
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempSubsetPreReport_S03_G1Id()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report";
    begin
        Seed();

        Rep.Setup(21, 3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={1:Id: 2..4;} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=2 last=4 set=3');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={1:Id: 2..4;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure TempDataItem_GetRecRow_OnlyRows3To5()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVR Report Temp";
    begin
        Seed();

        Rep.Setup(3);
        Rep.UseRequestPage(false);
        Rep.Run();
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true temporary filters={} group=0 count=3 key=Id id=3 code=X');
        Observer.Verify();
    end;

    // The report shapes of ByValueValidateReportShapes.al: each one validates the same record and reads the same five slots.
    local procedure ExpectShape(var Observer: Codeunit "Probe Observer"; var Log: Codeunit "BVR Log")
    begin
        Observe(Observer, Log);
        Observer.Expect('caller before', 'loaded=true/true filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id id=3 code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=3 code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', 'loaded=true/true filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id id=3 code=X');
        Observer.Expect('caller after', 'loaded=true/true filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id id=3 code=X');
        Observer.Verify();
    end;

    [Test]
    procedure BVS_NoItem_PreReport_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVS No Item";
    begin
        Seed();
        Rep.Use(1);
        Rep.Run();
        ExpectShape(Observer, Log);
    end;

    [Test]
    procedure BVS_NoItem_PreReport_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVS No Item";
    begin
        Seed();
        Rep.Use(2);
        Rep.Run();
        ExpectShape(Observer, Log);
    end;

    [Test]
    procedure BVS_NoItem_PostReport()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVS No Item";
    begin
        Seed();
        Rep.Use(3);
        Rep.Run();
        ExpectShape(Observer, Log);
    end;

    [Test]
    procedure BVS_NoItem_InitReport()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
    begin
        Seed();
        Report.Run(Report::"BVS Init");
        ExpectShape(Observer, Log);
    end;

    [Test]
    procedure BVS_TwoItems_First()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVS Two Items";
    begin
        Seed();
        Rep.Use(1);
        Rep.Run();
        ExpectShape(Observer, Log);
    end;

    [Test]
    procedure BVS_TwoItems_Second()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Rep: Report "BVS Two Items";
    begin
        Seed();
        Rep.Use(2);
        Rep.Run();
        ExpectShape(Observer, Log);
    end;

    [Test]
    procedure BVS_NestedItem()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
    begin
        Seed();
        Report.Run(Report::"BVS Nested");
        ExpectShape(Observer, Log);
    end;

    [Test]
    procedure BVS_EmptyExtension()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
    begin
        Seed();
        Report.Run(Report::"BVS Extended");
        ExpectShape(Observer, Log);
    end;

    [RequestPageHandler]
    procedure BVSRequestHandler(var RP: TestRequestPage "BVS Request")
    begin
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('BVSRequestHandler')]
    procedure BVS_RequestPageOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
    begin
        Seed();
        Report.Run(Report::"BVS Request");
        ExpectShape(Observer, Log);
    end;
}
