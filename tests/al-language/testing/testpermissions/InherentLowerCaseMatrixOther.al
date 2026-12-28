// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935) and "LT Y19 Row" (91900), record/Y19PermObjects.al;
//   Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseMatrixObjects.al.
// Probe (al-runner issue 8066), matrix part D: Rename, FindLast, Count, IsEmpty, Find, Next, and writes on an empty table, with no letter. A cell id reads d.operation.{own,oth}.{row,norow,empty}.n.{G,N}.lv{n,i}.
//   G = the object has a Permissions property on the tables, N = it does not. Each cell seeds the rows, assigns one set, runs one
//   access inside asserterror that ends with the own error 'ok:<result>', and observes the access the error text names and its code.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93090 "LT IM Matrix Other"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: the outcomes of the group OtherOperations_FindLast are the ones listed per cell.
    [Test]
    procedure OtherOperations_FindLast()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.FindLast.own.row.n.N.lvn', 'CUN.D_FindLast_10', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLast.own.row.n.N.lvi', 'CUN.D_FindLast_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLast.own.row.n.G.lvn', 'CUG.D_FindLast_10', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLast.own.norow.n.N.lvn', 'CUN.D_FindLast_00', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLast.own.norow.n.N.lvi', 'CUN.D_FindLast_00', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLast.own.norow.n.G.lvn', 'CUG.D_FindLast_00', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLast.oth.row.n.N.lvn', 'CUN.D_FindLast_10', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLast.oth.row.n.N.lvi', 'CUN.D_FindLast_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLast.oth.row.n.G.lvn', 'CUG.D_FindLast_10', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLast.oth.norow.n.N.lvn', 'CUN.D_FindLast_00', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLast.oth.norow.n.N.lvi', 'CUN.D_FindLast_00', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLast.oth.norow.n.G.lvn', 'CUG.D_FindLast_00', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_Count are the ones listed per cell.
    [Test]
    procedure OtherOperations_Count()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.Count.own.row.n.N.lvn', 'CUN.D_Count_10', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Count.own.row.n.N.lvi', 'CUN.D_Count_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Count.own.row.n.G.lvn', 'CUG.D_Count_10', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Count.own.norow.n.N.lvn', 'CUN.D_Count_00', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Count.own.norow.n.N.lvi', 'CUN.D_Count_00', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Count.own.norow.n.G.lvn', 'CUG.D_Count_00', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Count.oth.row.n.N.lvn', 'CUN.D_Count_10', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Count.oth.row.n.N.lvi', 'CUN.D_Count_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Count.oth.row.n.G.lvn', 'CUG.D_Count_10', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Count.oth.norow.n.N.lvn', 'CUN.D_Count_00', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Count.oth.norow.n.N.lvi', 'CUN.D_Count_00', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Count.oth.norow.n.G.lvn', 'CUG.D_Count_00', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_IsEmpty are the ones listed per cell.
    [Test]
    procedure OtherOperations_IsEmpty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.IsEmpty.own.row.n.N.lvn', 'CUN.D_IsEmpty_10', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.IsEmpty.own.row.n.N.lvi', 'CUN.D_IsEmpty_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.IsEmpty.own.row.n.G.lvn', 'CUG.D_IsEmpty_10', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.IsEmpty.own.norow.n.N.lvn', 'CUN.D_IsEmpty_00', 'LT IM None', 'ok:Yes', 'Dialog');
        Run('d.IsEmpty.own.norow.n.N.lvi', 'CUN.D_IsEmpty_00', 'LT IM Ind R', 'ok:Yes', 'Dialog');
        Run('d.IsEmpty.own.norow.n.G.lvn', 'CUG.D_IsEmpty_00', 'LT IM None', 'ok:Yes', 'Dialog');
        Run('d.IsEmpty.oth.row.n.N.lvn', 'CUN.D_IsEmpty_10', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.IsEmpty.oth.row.n.N.lvi', 'CUN.D_IsEmpty_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.IsEmpty.oth.row.n.G.lvn', 'CUG.D_IsEmpty_10', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.IsEmpty.oth.norow.n.N.lvn', 'CUN.D_IsEmpty_00', 'LT IM None', 'ok:Yes', 'Dialog');
        Run('d.IsEmpty.oth.norow.n.N.lvi', 'CUN.D_IsEmpty_00', 'LT IM Ind R', 'ok:Yes', 'Dialog');
        Run('d.IsEmpty.oth.norow.n.G.lvn', 'CUG.D_IsEmpty_00', 'LT IM None', 'ok:Yes', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_FindLt are the ones listed per cell.
    [Test]
    procedure OtherOperations_FindLt()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.FindLt.own.row.n.N.lvn', 'CUN.D_FindLt_10', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLt.own.row.n.N.lvi', 'CUN.D_FindLt_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLt.own.row.n.G.lvn', 'CUG.D_FindLt_10', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.FindLt.own.norow.n.N.lvn', 'CUN.D_FindLt_00', 'LT IM None', 'ok:No', 'Dialog');
        Run('d.FindLt.own.norow.n.N.lvi', 'CUN.D_FindLt_00', 'LT IM Ind R', 'ok:No', 'Dialog');
        Run('d.FindLt.own.norow.n.G.lvn', 'CUG.D_FindLt_00', 'LT IM None', 'ok:No', 'Dialog');
        Run('d.FindLt.oth.row.n.N.lvn', 'CUN.D_FindLt_10', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLt.oth.row.n.N.lvi', 'CUN.D_FindLt_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLt.oth.row.n.G.lvn', 'CUG.D_FindLt_10', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.FindLt.oth.norow.n.N.lvn', 'CUN.D_FindLt_00', 'LT IM None', 'ok:No', 'Dialog');
        Run('d.FindLt.oth.norow.n.N.lvi', 'CUN.D_FindLt_00', 'LT IM Ind R', 'ok:No', 'Dialog');
        Run('d.FindLt.oth.norow.n.G.lvn', 'CUG.D_FindLt_00', 'LT IM None', 'ok:No', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_Next are the ones listed per cell.
    [Test]
    procedure OtherOperations_Next()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.Next.own.row.n.N.lvn', 'CUN.D_Next_10', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Next.own.row.n.N.lvi', 'CUN.D_Next_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Next.own.row.n.G.lvn', 'CUG.D_Next_10', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('d.Next.own.norow.n.N.lvn', 'CUN.D_Next_00', 'LT IM None', 'ok:0', 'Dialog');
        Run('d.Next.own.norow.n.N.lvi', 'CUN.D_Next_00', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('d.Next.own.norow.n.G.lvn', 'CUG.D_Next_00', 'LT IM None', 'ok:0', 'Dialog');
        Run('d.Next.oth.row.n.N.lvn', 'CUN.D_Next_10', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Next.oth.row.n.N.lvi', 'CUN.D_Next_10', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Next.oth.row.n.G.lvn', 'CUG.D_Next_10', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('d.Next.oth.norow.n.N.lvn', 'CUN.D_Next_00', 'LT IM None', 'ok:0', 'Dialog');
        Run('d.Next.oth.norow.n.N.lvi', 'CUN.D_Next_00', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('d.Next.oth.norow.n.G.lvn', 'CUG.D_Next_00', 'LT IM None', 'ok:0', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_Rename are the ones listed per cell.
    [Test]
    procedure OtherOperations_Rename()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.Rename.own.row.n.G.lvn', 'CUG.D_Rename_10', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('d.Rename.own.row.n.N.lvn', 'CUN.D_Rename_10', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('d.Rename.own.norow.n.G.lvn', 'CUG.D_Rename_00', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('d.Rename.own.norow.n.N.lvn', 'CUN.D_Rename_00', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('d.Rename.oth.row.n.G.lvn', 'CUG.D_Rename_10', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectModify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('d.Rename.oth.row.n.N.lvn', 'CUN.D_Rename_10', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('d.Rename.oth.norow.n.G.lvn', 'CUG.D_Rename_00', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectModify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('d.Rename.oth.norow.n.N.lvn', 'CUN.D_Rename_00', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_Modify are the ones listed per cell.
    [Test]
    procedure OtherOperations_Modify()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.Modify.own.empty.n.G.lvn', 'CUG.D_Modify_11', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('d.Modify.own.empty.n.N.lvn', 'CUN.D_Modify_11', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('d.Modify.oth.empty.n.G.lvn', 'CUG.D_Modify_11', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectModify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('d.Modify.oth.empty.n.N.lvn', 'CUN.D_Modify_11', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_Delete are the ones listed per cell.
    [Test]
    procedure OtherOperations_Delete()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.Delete.own.empty.n.G.lvn', 'CUG.D_Delete_11', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('d.Delete.own.empty.n.N.lvn', 'CUN.D_Delete_11', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('d.Delete.oth.empty.n.G.lvn', 'CUG.D_Delete_11', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectDelete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('d.Delete.oth.empty.n.N.lvn', 'CUN.D_Delete_11', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_Truncate are the ones listed per cell.
    [Test]
    procedure OtherOperations_Truncate()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.Truncate.own.empty.n.G.lvn', 'CUG.D_Truncate_11', 'LT IM None', 'ok:', 'Dialog');
        Run('d.Truncate.own.empty.n.N.lvn', 'CUN.D_Truncate_11', 'LT IM None', 'ok:', 'Dialog');
        Run('d.Truncate.oth.empty.n.G.lvn', 'CUG.D_Truncate_11', 'LT IM None', 'ok:', 'Dialog');
        Run('d.Truncate.oth.empty.n.N.lvn', 'CUN.D_Truncate_11', 'LT IM None', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_CalcSums are the ones listed per cell.
    [Test]
    procedure OtherOperations_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.CalcSums.own.empty.n.G.lvn', 'CUG.D_CalcSums_11', 'LT IM None', 'ok:0', 'Dialog');
        Run('d.CalcSums.own.empty.n.N.lvn', 'CUN.D_CalcSums_11', 'LT IM None', 'ok:0', 'Dialog');
        Run('d.CalcSums.oth.empty.n.G.lvn', 'CUG.D_CalcSums_11', 'LT IM None', 'ok:0', 'Dialog');
        Run('d.CalcSums.oth.empty.n.N.lvn', 'CUN.D_CalcSums_11', 'LT IM None', 'ok:0', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group OtherOperations_Insert are the ones listed per cell.
    [Test]
    procedure OtherOperations_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('d.Insert.own.row.n.G.lvn', 'CUG.D_Insert_10', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('d.Insert.own.row.n.N.lvn', 'CUN.D_Insert_10', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('d.Insert.oth.row.n.G.lvn', 'CUG.D_Insert_10', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectInsert for company <OTHER>', 'DB:ClientInsertDenied');
        Run('d.Insert.oth.row.n.N.lvn', 'CUN.D_Insert_10', 'LT IM None', 'TableData 91900 LT Y19 Row: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    local procedure Initialize() WasStarted: Boolean
    begin
        WasStarted := Helper.StartMock(Mock);
        Mock.ClearAssignments();
        Helper.ClearRecordLinks();
    end;

    local procedure Run(Cell: Text; CallName: Text; SetName: Text; What: Text; Code: Text)
    var
        Company: Text;
    begin
        if Cell.Contains('.oth.') then
            Company := Cells.OtherCompany();
        Mock.ClearAssignments();
        Cells.Seed(Company);
        if Cell.Contains('.empty.') then
            Cells.EmptyRows(Company);
        Mock.Set(SetName);
        asserterror Access(CallName, Company);
        Observer.Expect(Cell + '|what', What);
        Observer.Expect(Cell + '|code', Code);
        Observer.Observe(Cell + '|what', Cells.ErrorAccess(Company));
        Observer.Observe(Cell + '|code', GetLastErrorCode());
        ClearLastError();
        Mock.ClearAssignments();
    end;

    // One branch per call: the access, ending with the own error 'ok:<result>' when it was allowed.
    local procedure Access(CallName: Text; Company: Text)
    var
        WCUG: Codeunit "LT IM CU G";
        WCUN: Codeunit "LT IM CU N";
    begin
        case CallName of
            'CUN.D_FindLast_10':
                Error('ok:%1', WCUN.D_FindLast_10(Company));
            'CUG.D_FindLast_10':
                Error('ok:%1', WCUG.D_FindLast_10(Company));
            'CUN.D_FindLast_00':
                Error('ok:%1', WCUN.D_FindLast_00(Company));
            'CUG.D_FindLast_00':
                Error('ok:%1', WCUG.D_FindLast_00(Company));
            'CUN.D_Count_10':
                Error('ok:%1', WCUN.D_Count_10(Company));
            'CUG.D_Count_10':
                Error('ok:%1', WCUG.D_Count_10(Company));
            'CUN.D_Count_00':
                Error('ok:%1', WCUN.D_Count_00(Company));
            'CUG.D_Count_00':
                Error('ok:%1', WCUG.D_Count_00(Company));
            'CUN.D_IsEmpty_10':
                Error('ok:%1', WCUN.D_IsEmpty_10(Company));
            'CUG.D_IsEmpty_10':
                Error('ok:%1', WCUG.D_IsEmpty_10(Company));
            'CUN.D_IsEmpty_00':
                Error('ok:%1', WCUN.D_IsEmpty_00(Company));
            'CUG.D_IsEmpty_00':
                Error('ok:%1', WCUG.D_IsEmpty_00(Company));
            'CUN.D_FindLt_10':
                Error('ok:%1', WCUN.D_FindLt_10(Company));
            'CUG.D_FindLt_10':
                Error('ok:%1', WCUG.D_FindLt_10(Company));
            'CUN.D_FindLt_00':
                Error('ok:%1', WCUN.D_FindLt_00(Company));
            'CUG.D_FindLt_00':
                Error('ok:%1', WCUG.D_FindLt_00(Company));
            'CUN.D_Next_10':
                Error('ok:%1', WCUN.D_Next_10(Company));
            'CUG.D_Next_10':
                Error('ok:%1', WCUG.D_Next_10(Company));
            'CUN.D_Next_00':
                Error('ok:%1', WCUN.D_Next_00(Company));
            'CUG.D_Next_00':
                Error('ok:%1', WCUG.D_Next_00(Company));
            'CUG.D_Rename_10':
                Error('ok:%1', WCUG.D_Rename_10(Company));
            'CUN.D_Rename_10':
                Error('ok:%1', WCUN.D_Rename_10(Company));
            'CUG.D_Rename_00':
                Error('ok:%1', WCUG.D_Rename_00(Company));
            'CUN.D_Rename_00':
                Error('ok:%1', WCUN.D_Rename_00(Company));
            'CUG.D_Modify_11':
                Error('ok:%1', WCUG.D_Modify_11(Company));
            'CUN.D_Modify_11':
                Error('ok:%1', WCUN.D_Modify_11(Company));
            'CUG.D_Delete_11':
                Error('ok:%1', WCUG.D_Delete_11(Company));
            'CUN.D_Delete_11':
                Error('ok:%1', WCUN.D_Delete_11(Company));
            'CUG.D_Truncate_11':
                Error('ok:%1', WCUG.D_Truncate_11(Company));
            'CUN.D_Truncate_11':
                Error('ok:%1', WCUN.D_Truncate_11(Company));
            'CUG.D_CalcSums_11':
                Error('ok:%1', WCUG.D_CalcSums_11(Company));
            'CUN.D_CalcSums_11':
                Error('ok:%1', WCUN.D_CalcSums_11(Company));
            'CUG.D_Insert_10':
                Error('ok:%1', WCUG.D_Insert_10(Company));
            'CUN.D_Insert_10':
                Error('ok:%1', WCUN.D_Insert_10(Company));
            else
                Error('no call %1', CallName);
        end;
    end;
}
