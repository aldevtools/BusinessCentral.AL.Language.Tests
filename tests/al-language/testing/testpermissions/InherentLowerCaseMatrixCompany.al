// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935) and "LT Y19 Row" (91900), record/Y19PermObjects.al;
//   Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseMatrixObjects.al.
// Probe (al-runner issue 8066), matrix part C: own or another company x a matching row or none x no letter, attribute or table property x Permissions property. A cell id reads c.operation.{own,oth}.{row,norow}.{n,a,p}.{G,N}.lv{n,i}.
//   G = the object has a Permissions property on the tables, N = it does not. Each cell seeds the rows, assigns one set, runs one
//   access inside asserterror that ends with the own error 'ok:<result>', and observes the access the error text names and its code.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93089 "LT IM Matrix Company"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: the outcomes of the group CompanyAndRow_Get are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.Get.own.row.n.G.lvn', 'CUG.C_Get_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.Get.own.row.n.G.lvi', 'CUG.C_Get_n_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.Get.own.row.n.N.lvn', 'CUN.C_Get_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.Get.own.row.n.N.lvi', 'CUN.C_Get_n_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.Get.own.row.a.G.lvn', 'CUG.C_Get_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Get.own.row.a.G.lvi', 'CUG.C_Get_a_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.Get.own.row.a.N.lvn', 'CUN.C_Get_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.Get.own.row.a.N.lvi', 'CUN.C_Get_a_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.Get.own.row.p.G.lvn', 'CUG.C_Get_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Get.own.row.p.G.lvi', 'CUG.C_Get_p_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.Get.own.row.p.N.lvn', 'CUN.C_Get_p_1', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.Get.own.row.p.N.lvi', 'CUN.C_Get_p_1', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.Get.own.norow.n.G.lvn', 'CUG.C_Get_n_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.n.G.lvi', 'CUG.C_Get_n_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.n.N.lvn', 'CUN.C_Get_n_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.n.N.lvi', 'CUN.C_Get_n_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.a.G.lvn', 'CUG.C_Get_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.a.G.lvi', 'CUG.C_Get_a_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.a.N.lvn', 'CUN.C_Get_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.a.N.lvi', 'CUN.C_Get_a_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.p.G.lvn', 'CUG.C_Get_p_0', 'LT IM None', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.p.G.lvi', 'CUG.C_Get_p_0', 'LT IM Ind R', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.p.N.lvn', 'CUN.C_Get_p_0', 'LT IM None', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.own.norow.p.N.lvi', 'CUN.C_Get_p_0', 'LT IM Ind R', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.row.n.G.lvn', 'CUG.C_Get_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.Get.oth.row.n.G.lvi', 'CUG.C_Get_n_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.Get.oth.row.n.N.lvn', 'CUN.C_Get_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.Get.oth.row.n.N.lvi', 'CUN.C_Get_n_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.Get.oth.row.a.G.lvn', 'CUG.C_Get_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Get.oth.row.a.G.lvi', 'CUG.C_Get_a_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.Get.oth.row.a.N.lvn', 'CUN.C_Get_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.Get.oth.row.a.N.lvi', 'CUN.C_Get_a_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.Get.oth.row.p.G.lvn', 'CUG.C_Get_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Get.oth.row.p.G.lvi', 'CUG.C_Get_p_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.Get.oth.row.p.N.lvn', 'CUN.C_Get_p_1', 'LT IM None', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.Get.oth.row.p.N.lvi', 'CUN.C_Get_p_1', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.Get.oth.norow.n.G.lvn', 'CUG.C_Get_n_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.n.G.lvi', 'CUG.C_Get_n_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.n.N.lvn', 'CUN.C_Get_n_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.n.N.lvi', 'CUN.C_Get_n_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.a.G.lvn', 'CUG.C_Get_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.a.G.lvi', 'CUG.C_Get_a_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.a.N.lvn', 'CUN.C_Get_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.a.N.lvi', 'CUN.C_Get_a_0', 'LT IM Ind R', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.p.G.lvn', 'CUG.C_Get_p_0', 'LT IM None', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.p.G.lvi', 'CUG.C_Get_p_0', 'LT IM Ind R', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.p.N.lvn', 'CUN.C_Get_p_0', 'LT IM None', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Get.oth.norow.p.N.lvi', 'CUN.C_Get_p_0', 'LT IM Ind R', 'The LT IM Low R Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_FindFirst are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_FindFirst()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.FindFirst.own.row.n.G.lvn', 'CUG.C_FindFirst_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.row.n.G.lvi', 'CUG.C_FindFirst_n_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindFirst.own.row.n.N.lvn', 'CUN.C_FindFirst_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.row.n.N.lvi', 'CUN.C_FindFirst_n_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.row.a.G.lvn', 'CUG.C_FindFirst_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindFirst.own.row.a.G.lvi', 'CUG.C_FindFirst_a_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindFirst.own.row.a.N.lvn', 'CUN.C_FindFirst_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.row.a.N.lvi', 'CUN.C_FindFirst_a_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.row.p.G.lvn', 'CUG.C_FindFirst_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindFirst.own.row.p.G.lvi', 'CUG.C_FindFirst_p_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindFirst.own.row.p.N.lvn', 'CUN.C_FindFirst_p_1', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.row.p.N.lvi', 'CUN.C_FindFirst_p_1', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.norow.n.G.lvn', 'CUG.C_FindFirst_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.norow.n.G.lvi', 'CUG.C_FindFirst_n_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.own.norow.n.N.lvn', 'CUN.C_FindFirst_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.norow.n.N.lvi', 'CUN.C_FindFirst_n_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.norow.a.G.lvn', 'CUG.C_FindFirst_a_0', 'LT IM None', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.own.norow.a.G.lvi', 'CUG.C_FindFirst_a_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.own.norow.a.N.lvn', 'CUN.C_FindFirst_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.norow.a.N.lvi', 'CUN.C_FindFirst_a_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.norow.p.G.lvn', 'CUG.C_FindFirst_p_0', 'LT IM None', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.own.norow.p.G.lvi', 'CUG.C_FindFirst_p_0', 'LT IM Ind R', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.own.norow.p.N.lvn', 'CUN.C_FindFirst_p_0', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.own.norow.p.N.lvi', 'CUN.C_FindFirst_p_0', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.row.n.G.lvn', 'CUG.C_FindFirst_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.row.n.G.lvi', 'CUG.C_FindFirst_n_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindFirst.oth.row.n.N.lvn', 'CUN.C_FindFirst_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.row.n.N.lvi', 'CUN.C_FindFirst_n_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.row.a.G.lvn', 'CUG.C_FindFirst_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindFirst.oth.row.a.G.lvi', 'CUG.C_FindFirst_a_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindFirst.oth.row.a.N.lvn', 'CUN.C_FindFirst_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.row.a.N.lvi', 'CUN.C_FindFirst_a_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.row.p.G.lvn', 'CUG.C_FindFirst_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindFirst.oth.row.p.G.lvi', 'CUG.C_FindFirst_p_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindFirst.oth.row.p.N.lvn', 'CUN.C_FindFirst_p_1', 'LT IM None', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.row.p.N.lvi', 'CUN.C_FindFirst_p_1', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.norow.n.G.lvn', 'CUG.C_FindFirst_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.norow.n.G.lvi', 'CUG.C_FindFirst_n_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.oth.norow.n.N.lvn', 'CUN.C_FindFirst_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.norow.n.N.lvi', 'CUN.C_FindFirst_n_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.norow.a.G.lvn', 'CUG.C_FindFirst_a_0', 'LT IM None', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.oth.norow.a.G.lvi', 'CUG.C_FindFirst_a_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.oth.norow.a.N.lvn', 'CUN.C_FindFirst_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.norow.a.N.lvi', 'CUN.C_FindFirst_a_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.norow.p.G.lvn', 'CUG.C_FindFirst_p_0', 'LT IM None', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.oth.norow.p.G.lvi', 'CUG.C_FindFirst_p_0', 'LT IM Ind R', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindFirst.oth.norow.p.N.lvn', 'CUN.C_FindFirst_p_0', 'LT IM None', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindFirst.oth.norow.p.N.lvi', 'CUN.C_FindFirst_p_0', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_FindSet are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_FindSet()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.FindSet.own.row.n.G.lvn', 'CUG.C_FindSet_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.row.n.G.lvi', 'CUG.C_FindSet_n_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindSet.own.row.n.N.lvn', 'CUN.C_FindSet_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.row.n.N.lvi', 'CUN.C_FindSet_n_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.row.a.G.lvn', 'CUG.C_FindSet_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindSet.own.row.a.G.lvi', 'CUG.C_FindSet_a_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindSet.own.row.a.N.lvn', 'CUN.C_FindSet_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.row.a.N.lvi', 'CUN.C_FindSet_a_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.row.p.G.lvn', 'CUG.C_FindSet_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindSet.own.row.p.G.lvi', 'CUG.C_FindSet_p_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindSet.own.row.p.N.lvn', 'CUN.C_FindSet_p_1', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.row.p.N.lvi', 'CUN.C_FindSet_p_1', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.norow.n.G.lvn', 'CUG.C_FindSet_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.norow.n.G.lvi', 'CUG.C_FindSet_n_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.own.norow.n.N.lvn', 'CUN.C_FindSet_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.norow.n.N.lvi', 'CUN.C_FindSet_n_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.norow.a.G.lvn', 'CUG.C_FindSet_a_0', 'LT IM None', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.own.norow.a.G.lvi', 'CUG.C_FindSet_a_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.own.norow.a.N.lvn', 'CUN.C_FindSet_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.norow.a.N.lvi', 'CUN.C_FindSet_a_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.norow.p.G.lvn', 'CUG.C_FindSet_p_0', 'LT IM None', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.own.norow.p.G.lvi', 'CUG.C_FindSet_p_0', 'LT IM Ind R', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.own.norow.p.N.lvn', 'CUN.C_FindSet_p_0', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.own.norow.p.N.lvi', 'CUN.C_FindSet_p_0', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.row.n.G.lvn', 'CUG.C_FindSet_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.row.n.G.lvi', 'CUG.C_FindSet_n_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindSet.oth.row.n.N.lvn', 'CUN.C_FindSet_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.row.n.N.lvi', 'CUN.C_FindSet_n_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.row.a.G.lvn', 'CUG.C_FindSet_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindSet.oth.row.a.G.lvi', 'CUG.C_FindSet_a_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindSet.oth.row.a.N.lvn', 'CUN.C_FindSet_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.row.a.N.lvi', 'CUN.C_FindSet_a_1', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.row.p.G.lvn', 'CUG.C_FindSet_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.FindSet.oth.row.p.G.lvi', 'CUG.C_FindSet_p_1', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('c.FindSet.oth.row.p.N.lvn', 'CUN.C_FindSet_p_1', 'LT IM None', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.row.p.N.lvi', 'CUN.C_FindSet_p_1', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.norow.n.G.lvn', 'CUG.C_FindSet_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.norow.n.G.lvi', 'CUG.C_FindSet_n_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.oth.norow.n.N.lvn', 'CUN.C_FindSet_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.norow.n.N.lvi', 'CUN.C_FindSet_n_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.norow.a.G.lvn', 'CUG.C_FindSet_a_0', 'LT IM None', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.oth.norow.a.G.lvi', 'CUG.C_FindSet_a_0', 'LT IM Ind R', 'There is no LT Y19 Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.oth.norow.a.N.lvn', 'CUN.C_FindSet_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.norow.a.N.lvi', 'CUN.C_FindSet_a_0', 'LT IM Ind R', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.norow.p.G.lvn', 'CUG.C_FindSet_p_0', 'LT IM None', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.oth.norow.p.G.lvi', 'CUG.C_FindSet_p_0', 'LT IM Ind R', 'There is no LT IM Low R Row within the filter.', 'DB:NothingInsideFilter');
        Run('c.FindSet.oth.norow.p.N.lvn', 'CUN.C_FindSet_p_0', 'LT IM None', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FindSet.oth.norow.p.N.lvi', 'CUN.C_FindSet_p_0', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_CalcSums are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.CalcSums.own.row.n.G.lvn', 'CUG.C_CalcSums_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcSums.own.row.n.G.lvi', 'CUG.C_CalcSums_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.n.N.lvn', 'CUN.C_CalcSums_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcSums.own.row.n.N.lvi', 'CUN.C_CalcSums_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.a.G.lvn', 'CUG.C_CalcSums_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.a.G.lvi', 'CUG.C_CalcSums_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.a.N.lvn', 'CUN.C_CalcSums_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.a.N.lvi', 'CUN.C_CalcSums_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.p.G.lvn', 'CUG.C_CalcSums_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.p.G.lvi', 'CUG.C_CalcSums_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.p.N.lvn', 'CUN.C_CalcSums_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.row.p.N.lvi', 'CUN.C_CalcSums_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.own.norow.n.G.lvn', 'CUG.C_CalcSums_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcSums.own.norow.n.G.lvi', 'CUG.C_CalcSums_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.n.N.lvn', 'CUN.C_CalcSums_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcSums.own.norow.n.N.lvi', 'CUN.C_CalcSums_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.a.G.lvn', 'CUG.C_CalcSums_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.a.G.lvi', 'CUG.C_CalcSums_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.a.N.lvn', 'CUN.C_CalcSums_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.a.N.lvi', 'CUN.C_CalcSums_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.p.G.lvn', 'CUG.C_CalcSums_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.p.G.lvi', 'CUG.C_CalcSums_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.p.N.lvn', 'CUN.C_CalcSums_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.own.norow.p.N.lvi', 'CUN.C_CalcSums_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.row.n.G.lvn', 'CUG.C_CalcSums_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcSums.oth.row.n.G.lvi', 'CUG.C_CalcSums_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.n.N.lvn', 'CUN.C_CalcSums_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcSums.oth.row.n.N.lvi', 'CUN.C_CalcSums_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.a.G.lvn', 'CUG.C_CalcSums_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.a.G.lvi', 'CUG.C_CalcSums_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.a.N.lvn', 'CUN.C_CalcSums_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.a.N.lvi', 'CUN.C_CalcSums_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.p.G.lvn', 'CUG.C_CalcSums_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.p.G.lvi', 'CUG.C_CalcSums_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.p.N.lvn', 'CUN.C_CalcSums_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.row.p.N.lvi', 'CUN.C_CalcSums_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcSums.oth.norow.n.G.lvn', 'CUG.C_CalcSums_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcSums.oth.norow.n.G.lvi', 'CUG.C_CalcSums_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.n.N.lvn', 'CUN.C_CalcSums_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcSums.oth.norow.n.N.lvi', 'CUN.C_CalcSums_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.a.G.lvn', 'CUG.C_CalcSums_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.a.G.lvi', 'CUG.C_CalcSums_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.a.N.lvn', 'CUN.C_CalcSums_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.a.N.lvi', 'CUN.C_CalcSums_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.p.G.lvn', 'CUG.C_CalcSums_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.p.G.lvi', 'CUG.C_CalcSums_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.p.N.lvn', 'CUN.C_CalcSums_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcSums.oth.norow.p.N.lvi', 'CUN.C_CalcSums_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_FRCalcSum are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_FRCalcSum()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.FRCalcSum.own.row.n.G.lvn', 'CUG.C_FRCalcSum_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.own.row.n.G.lvi', 'CUG.C_FRCalcSum_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.n.N.lvn', 'CUN.C_FRCalcSum_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.own.row.n.N.lvi', 'CUN.C_FRCalcSum_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.a.G.lvn', 'CUG.C_FRCalcSum_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.a.G.lvi', 'CUG.C_FRCalcSum_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.a.N.lvn', 'CUN.C_FRCalcSum_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.a.N.lvi', 'CUN.C_FRCalcSum_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.p.G.lvn', 'CUG.C_FRCalcSum_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.p.G.lvi', 'CUG.C_FRCalcSum_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.p.N.lvn', 'CUN.C_FRCalcSum_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.row.p.N.lvi', 'CUN.C_FRCalcSum_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.own.norow.n.G.lvn', 'CUG.C_FRCalcSum_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.own.norow.n.G.lvi', 'CUG.C_FRCalcSum_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.n.N.lvn', 'CUN.C_FRCalcSum_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.own.norow.n.N.lvi', 'CUN.C_FRCalcSum_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.a.G.lvn', 'CUG.C_FRCalcSum_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.a.G.lvi', 'CUG.C_FRCalcSum_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.a.N.lvn', 'CUN.C_FRCalcSum_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.a.N.lvi', 'CUN.C_FRCalcSum_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.p.G.lvn', 'CUG.C_FRCalcSum_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.p.G.lvi', 'CUG.C_FRCalcSum_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.p.N.lvn', 'CUN.C_FRCalcSum_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.own.norow.p.N.lvi', 'CUN.C_FRCalcSum_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.row.n.G.lvn', 'CUG.C_FRCalcSum_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.oth.row.n.G.lvi', 'CUG.C_FRCalcSum_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.n.N.lvn', 'CUN.C_FRCalcSum_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.oth.row.n.N.lvi', 'CUN.C_FRCalcSum_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.a.G.lvn', 'CUG.C_FRCalcSum_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.a.G.lvi', 'CUG.C_FRCalcSum_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.a.N.lvn', 'CUN.C_FRCalcSum_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.a.N.lvi', 'CUN.C_FRCalcSum_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.p.G.lvn', 'CUG.C_FRCalcSum_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.p.G.lvi', 'CUG.C_FRCalcSum_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.p.N.lvn', 'CUN.C_FRCalcSum_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.row.p.N.lvi', 'CUN.C_FRCalcSum_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.FRCalcSum.oth.norow.n.G.lvn', 'CUG.C_FRCalcSum_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.oth.norow.n.G.lvi', 'CUG.C_FRCalcSum_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.n.N.lvn', 'CUN.C_FRCalcSum_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.FRCalcSum.oth.norow.n.N.lvi', 'CUN.C_FRCalcSum_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.a.G.lvn', 'CUG.C_FRCalcSum_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.a.G.lvi', 'CUG.C_FRCalcSum_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.a.N.lvn', 'CUN.C_FRCalcSum_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.a.N.lvi', 'CUN.C_FRCalcSum_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.p.G.lvn', 'CUG.C_FRCalcSum_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.p.G.lvi', 'CUG.C_FRCalcSum_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.p.N.lvn', 'CUN.C_FRCalcSum_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.FRCalcSum.oth.norow.p.N.lvi', 'CUN.C_FRCalcSum_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_CalcFields are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.CalcFields.own.row.n.G.lvn', 'CUG.C_CalcFields_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcFields.own.row.n.G.lvi', 'CUG.C_CalcFields_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.n.N.lvn', 'CUN.C_CalcFields_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcFields.own.row.n.N.lvi', 'CUN.C_CalcFields_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.a.G.lvn', 'CUG.C_CalcFields_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.a.G.lvi', 'CUG.C_CalcFields_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.a.N.lvn', 'CUN.C_CalcFields_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.a.N.lvi', 'CUN.C_CalcFields_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.p.G.lvn', 'CUG.C_CalcFields_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.p.G.lvi', 'CUG.C_CalcFields_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.p.N.lvn', 'CUN.C_CalcFields_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.row.p.N.lvi', 'CUN.C_CalcFields_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.own.norow.n.G.lvn', 'CUG.C_CalcFields_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcFields.own.norow.n.G.lvi', 'CUG.C_CalcFields_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.n.N.lvn', 'CUN.C_CalcFields_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('c.CalcFields.own.norow.n.N.lvi', 'CUN.C_CalcFields_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.a.G.lvn', 'CUG.C_CalcFields_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.a.G.lvi', 'CUG.C_CalcFields_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.a.N.lvn', 'CUN.C_CalcFields_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.a.N.lvi', 'CUN.C_CalcFields_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.p.G.lvn', 'CUG.C_CalcFields_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.p.G.lvi', 'CUG.C_CalcFields_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.p.N.lvn', 'CUN.C_CalcFields_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.own.norow.p.N.lvi', 'CUN.C_CalcFields_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.row.n.G.lvn', 'CUG.C_CalcFields_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcFields.oth.row.n.G.lvi', 'CUG.C_CalcFields_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.n.N.lvn', 'CUN.C_CalcFields_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcFields.oth.row.n.N.lvi', 'CUN.C_CalcFields_n_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.a.G.lvn', 'CUG.C_CalcFields_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.a.G.lvi', 'CUG.C_CalcFields_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.a.N.lvn', 'CUN.C_CalcFields_a_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.a.N.lvi', 'CUN.C_CalcFields_a_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.p.G.lvn', 'CUG.C_CalcFields_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.p.G.lvi', 'CUG.C_CalcFields_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.p.N.lvn', 'CUN.C_CalcFields_p_1', 'LT IM None', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.row.p.N.lvi', 'CUN.C_CalcFields_p_1', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('c.CalcFields.oth.norow.n.G.lvn', 'CUG.C_CalcFields_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcFields.oth.norow.n.G.lvi', 'CUG.C_CalcFields_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.n.N.lvn', 'CUN.C_CalcFields_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('c.CalcFields.oth.norow.n.N.lvi', 'CUN.C_CalcFields_n_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.a.G.lvn', 'CUG.C_CalcFields_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.a.G.lvi', 'CUG.C_CalcFields_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.a.N.lvn', 'CUN.C_CalcFields_a_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.a.N.lvi', 'CUN.C_CalcFields_a_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.p.G.lvn', 'CUG.C_CalcFields_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.p.G.lvi', 'CUG.C_CalcFields_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.p.N.lvn', 'CUN.C_CalcFields_p_0', 'LT IM None', 'ok:0', 'Dialog');
        Run('c.CalcFields.oth.norow.p.N.lvi', 'CUN.C_CalcFields_p_0', 'LT IM Ind R', 'ok:0', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_Insert are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.Insert.own.row.n.G.lvn', 'CUG.C_Insert_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('c.Insert.own.row.n.N.lvn', 'CUN.C_Insert_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('c.Insert.own.row.a.G.lvn', 'CUG.C_Insert_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Insert.own.row.a.N.lvn', 'CUN.C_Insert_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('c.Insert.own.row.p.G.lvn', 'CUG.C_Insert_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Insert.own.row.p.N.lvn', 'CUN.C_Insert_p_1', 'LT IM None', 'TableData 93067 LT IM Low I Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('c.Insert.oth.row.n.G.lvn', 'CUG.C_Insert_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectInsert for company <OTHER>', 'DB:ClientInsertDenied');
        Run('c.Insert.oth.row.n.N.lvn', 'CUN.C_Insert_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Run('c.Insert.oth.row.a.G.lvn', 'CUG.C_Insert_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Insert.oth.row.a.N.lvn', 'CUN.C_Insert_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Run('c.Insert.oth.row.p.G.lvn', 'CUG.C_Insert_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Insert.oth.row.p.N.lvn', 'CUN.C_Insert_p_1', 'LT IM None', 'TableData 93067 LT IM Low I Row: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_Modify are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_Modify()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.Modify.own.row.n.G.lvn', 'CUG.C_Modify_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.own.row.n.N.lvn', 'CUN.C_Modify_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.own.row.a.G.lvn', 'CUG.C_Modify_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Modify.own.row.a.N.lvn', 'CUN.C_Modify_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.own.row.p.G.lvn', 'CUG.C_Modify_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Modify.own.row.p.N.lvn', 'CUN.C_Modify_p_1', 'LT IM None', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.own.norow.n.G.lvn', 'CUG.C_Modify_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.own.norow.n.N.lvn', 'CUN.C_Modify_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.own.norow.a.G.lvn', 'CUG.C_Modify_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Modify.own.norow.a.N.lvn', 'CUN.C_Modify_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.own.norow.p.G.lvn', 'CUG.C_Modify_p_0', 'LT IM None', 'The LT IM Low M Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Modify.own.norow.p.N.lvn', 'CUN.C_Modify_p_0', 'LT IM None', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.row.n.G.lvn', 'CUG.C_Modify_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectModify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.row.n.N.lvn', 'CUN.C_Modify_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.row.a.G.lvn', 'CUG.C_Modify_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Modify.oth.row.a.N.lvn', 'CUN.C_Modify_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.row.p.G.lvn', 'CUG.C_Modify_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Modify.oth.row.p.N.lvn', 'CUN.C_Modify_p_1', 'LT IM None', 'TableData 93069 LT IM Low M Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.norow.n.G.lvn', 'CUG.C_Modify_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectModify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.norow.n.N.lvn', 'CUN.C_Modify_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.norow.a.G.lvn', 'CUG.C_Modify_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Modify.oth.norow.a.N.lvn', 'CUN.C_Modify_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.Modify.oth.norow.p.G.lvn', 'CUG.C_Modify_p_0', 'LT IM None', 'The LT IM Low M Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Modify.oth.norow.p.N.lvn', 'CUN.C_Modify_p_0', 'LT IM None', 'TableData 93069 LT IM Low M Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_Delete are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_Delete()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.Delete.own.row.n.G.lvn', 'CUG.C_Delete_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.own.row.n.N.lvn', 'CUN.C_Delete_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.own.row.a.G.lvn', 'CUG.C_Delete_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Delete.own.row.a.N.lvn', 'CUN.C_Delete_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.own.row.p.G.lvn', 'CUG.C_Delete_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Delete.own.row.p.N.lvn', 'CUN.C_Delete_p_1', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.own.norow.n.G.lvn', 'CUG.C_Delete_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.own.norow.n.N.lvn', 'CUN.C_Delete_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.own.norow.a.G.lvn', 'CUG.C_Delete_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Delete.own.norow.a.N.lvn', 'CUN.C_Delete_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.own.norow.p.G.lvn', 'CUG.C_Delete_p_0', 'LT IM None', 'The LT IM Low D Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Delete.own.norow.p.N.lvn', 'CUN.C_Delete_p_0', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.row.n.G.lvn', 'CUG.C_Delete_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectDelete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.row.n.N.lvn', 'CUN.C_Delete_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.row.a.G.lvn', 'CUG.C_Delete_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Delete.oth.row.a.N.lvn', 'CUN.C_Delete_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.row.p.G.lvn', 'CUG.C_Delete_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Delete.oth.row.p.N.lvn', 'CUN.C_Delete_p_1', 'LT IM None', 'TableData 93071 LT IM Low D Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.norow.n.G.lvn', 'CUG.C_Delete_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectDelete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.norow.n.N.lvn', 'CUN.C_Delete_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.norow.a.G.lvn', 'CUG.C_Delete_a_0', 'LT IM None', 'The LT Y19 Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Delete.oth.norow.a.N.lvn', 'CUN.C_Delete_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Delete.oth.norow.p.G.lvn', 'CUG.C_Delete_p_0', 'LT IM None', 'The LT IM Low D Row does not exist. Identification fields and values: Id=''99''', 'DB:RecordNotFound');
        Run('c.Delete.oth.norow.p.N.lvn', 'CUN.C_Delete_p_0', 'LT IM None', 'TableData 93071 LT IM Low D Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_ModifyAll are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_ModifyAll()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.ModifyAll.own.row.n.G.lvn', 'CUG.C_ModifyAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.own.row.n.N.lvn', 'CUN.C_ModifyAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.own.row.a.G.lvn', 'CUG.C_ModifyAll_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.own.row.a.N.lvn', 'CUN.C_ModifyAll_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.own.row.p.G.lvn', 'CUG.C_ModifyAll_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.own.row.p.N.lvn', 'CUN.C_ModifyAll_p_1', 'LT IM None', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.own.norow.n.G.lvn', 'CUG.C_ModifyAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.own.norow.n.N.lvn', 'CUN.C_ModifyAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.own.norow.a.G.lvn', 'CUG.C_ModifyAll_a_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.own.norow.a.N.lvn', 'CUN.C_ModifyAll_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.own.norow.p.G.lvn', 'CUG.C_ModifyAll_p_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.own.norow.p.N.lvn', 'CUN.C_ModifyAll_p_0', 'LT IM None', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.row.n.G.lvn', 'CUG.C_ModifyAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectModify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.row.n.N.lvn', 'CUN.C_ModifyAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.row.a.G.lvn', 'CUG.C_ModifyAll_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.oth.row.a.N.lvn', 'CUN.C_ModifyAll_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.row.p.G.lvn', 'CUG.C_ModifyAll_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.oth.row.p.N.lvn', 'CUN.C_ModifyAll_p_1', 'LT IM None', 'TableData 93069 LT IM Low M Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.norow.n.G.lvn', 'CUG.C_ModifyAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectModify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.norow.n.N.lvn', 'CUN.C_ModifyAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.norow.a.G.lvn', 'CUG.C_ModifyAll_a_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.oth.norow.a.N.lvn', 'CUN.C_ModifyAll_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Run('c.ModifyAll.oth.norow.p.G.lvn', 'CUG.C_ModifyAll_p_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.ModifyAll.oth.norow.p.N.lvn', 'CUN.C_ModifyAll_p_0', 'LT IM None', 'TableData 93069 LT IM Low M Row: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_DeleteAll are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_DeleteAll()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.DeleteAll.own.row.n.G.lvn', 'CUG.C_DeleteAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.own.row.n.N.lvn', 'CUN.C_DeleteAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.own.row.a.G.lvn', 'CUG.C_DeleteAll_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.own.row.a.N.lvn', 'CUN.C_DeleteAll_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.own.row.p.G.lvn', 'CUG.C_DeleteAll_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.own.row.p.N.lvn', 'CUN.C_DeleteAll_p_1', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.own.norow.n.G.lvn', 'CUG.C_DeleteAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.own.norow.n.N.lvn', 'CUN.C_DeleteAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.own.norow.a.G.lvn', 'CUG.C_DeleteAll_a_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.own.norow.a.N.lvn', 'CUN.C_DeleteAll_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.own.norow.p.G.lvn', 'CUG.C_DeleteAll_p_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.own.norow.p.N.lvn', 'CUN.C_DeleteAll_p_0', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.row.n.G.lvn', 'CUG.C_DeleteAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectDelete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.row.n.N.lvn', 'CUN.C_DeleteAll_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.row.a.G.lvn', 'CUG.C_DeleteAll_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.oth.row.a.N.lvn', 'CUN.C_DeleteAll_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.row.p.G.lvn', 'CUG.C_DeleteAll_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.oth.row.p.N.lvn', 'CUN.C_DeleteAll_p_1', 'LT IM None', 'TableData 93071 LT IM Low D Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.norow.n.G.lvn', 'CUG.C_DeleteAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectDelete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.norow.n.N.lvn', 'CUN.C_DeleteAll_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.norow.a.G.lvn', 'CUG.C_DeleteAll_a_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.oth.norow.a.N.lvn', 'CUN.C_DeleteAll_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.DeleteAll.oth.norow.p.G.lvn', 'CUG.C_DeleteAll_p_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.DeleteAll.oth.norow.p.N.lvn', 'CUN.C_DeleteAll_p_0', 'LT IM None', 'TableData 93071 LT IM Low D Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group CompanyAndRow_Truncate are the ones listed per cell.
    [Test]
    procedure CompanyAndRow_Truncate()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('c.Truncate.own.row.n.G.lvn', 'CUG.C_Truncate_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.own.row.n.N.lvn', 'CUN.C_Truncate_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.own.row.a.G.lvn', 'CUG.C_Truncate_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.own.row.a.N.lvn', 'CUN.C_Truncate_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.own.row.p.G.lvn', 'CUG.C_Truncate_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.own.row.p.N.lvn', 'CUN.C_Truncate_p_1', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.own.norow.n.G.lvn', 'CUG.C_Truncate_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.own.norow.n.N.lvn', 'CUN.C_Truncate_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.own.norow.a.G.lvn', 'CUG.C_Truncate_a_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.own.norow.a.N.lvn', 'CUN.C_Truncate_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.own.norow.p.G.lvn', 'CUG.C_Truncate_p_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.own.norow.p.N.lvn', 'CUN.C_Truncate_p_0', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.row.n.G.lvn', 'CUG.C_Truncate_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectDelete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.row.n.N.lvn', 'CUN.C_Truncate_n_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.row.a.G.lvn', 'CUG.C_Truncate_a_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.oth.row.a.N.lvn', 'CUN.C_Truncate_a_1', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.row.p.G.lvn', 'CUG.C_Truncate_p_1', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.oth.row.p.N.lvn', 'CUN.C_Truncate_p_1', 'LT IM None', 'TableData 93071 LT IM Low D Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.norow.n.G.lvn', 'CUG.C_Truncate_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: IndirectDelete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.norow.n.N.lvn', 'CUN.C_Truncate_n_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.norow.a.G.lvn', 'CUG.C_Truncate_a_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.oth.norow.a.N.lvn', 'CUN.C_Truncate_a_0', 'LT IM None', 'TableData 91900 LT Y19 Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Run('c.Truncate.oth.norow.p.G.lvn', 'CUG.C_Truncate_p_0', 'LT IM None', 'ok:', 'Dialog');
        Run('c.Truncate.oth.norow.p.N.lvn', 'CUN.C_Truncate_p_0', 'LT IM None', 'TableData 93071 LT IM Low D Row: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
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
            'CUG.C_Get_n_1':
                Error('ok:%1', WCUG.C_Get_n_1(Company));
            'CUN.C_Get_n_1':
                Error('ok:%1', WCUN.C_Get_n_1(Company));
            'CUG.C_Get_a_1':
                Error('ok:%1', WCUG.C_Get_a_1(Company));
            'CUN.C_Get_a_1':
                Error('ok:%1', WCUN.C_Get_a_1(Company));
            'CUG.C_Get_p_1':
                Error('ok:%1', WCUG.C_Get_p_1(Company));
            'CUN.C_Get_p_1':
                Error('ok:%1', WCUN.C_Get_p_1(Company));
            'CUG.C_Get_n_0':
                Error('ok:%1', WCUG.C_Get_n_0(Company));
            'CUN.C_Get_n_0':
                Error('ok:%1', WCUN.C_Get_n_0(Company));
            'CUG.C_Get_a_0':
                Error('ok:%1', WCUG.C_Get_a_0(Company));
            'CUN.C_Get_a_0':
                Error('ok:%1', WCUN.C_Get_a_0(Company));
            'CUG.C_Get_p_0':
                Error('ok:%1', WCUG.C_Get_p_0(Company));
            'CUN.C_Get_p_0':
                Error('ok:%1', WCUN.C_Get_p_0(Company));
            'CUG.C_FindFirst_n_1':
                Error('ok:%1', WCUG.C_FindFirst_n_1(Company));
            'CUN.C_FindFirst_n_1':
                Error('ok:%1', WCUN.C_FindFirst_n_1(Company));
            'CUG.C_FindFirst_a_1':
                Error('ok:%1', WCUG.C_FindFirst_a_1(Company));
            'CUN.C_FindFirst_a_1':
                Error('ok:%1', WCUN.C_FindFirst_a_1(Company));
            'CUG.C_FindFirst_p_1':
                Error('ok:%1', WCUG.C_FindFirst_p_1(Company));
            'CUN.C_FindFirst_p_1':
                Error('ok:%1', WCUN.C_FindFirst_p_1(Company));
            'CUG.C_FindFirst_n_0':
                Error('ok:%1', WCUG.C_FindFirst_n_0(Company));
            'CUN.C_FindFirst_n_0':
                Error('ok:%1', WCUN.C_FindFirst_n_0(Company));
            'CUG.C_FindFirst_a_0':
                Error('ok:%1', WCUG.C_FindFirst_a_0(Company));
            'CUN.C_FindFirst_a_0':
                Error('ok:%1', WCUN.C_FindFirst_a_0(Company));
            'CUG.C_FindFirst_p_0':
                Error('ok:%1', WCUG.C_FindFirst_p_0(Company));
            'CUN.C_FindFirst_p_0':
                Error('ok:%1', WCUN.C_FindFirst_p_0(Company));
            'CUG.C_FindSet_n_1':
                Error('ok:%1', WCUG.C_FindSet_n_1(Company));
            'CUN.C_FindSet_n_1':
                Error('ok:%1', WCUN.C_FindSet_n_1(Company));
            'CUG.C_FindSet_a_1':
                Error('ok:%1', WCUG.C_FindSet_a_1(Company));
            'CUN.C_FindSet_a_1':
                Error('ok:%1', WCUN.C_FindSet_a_1(Company));
            'CUG.C_FindSet_p_1':
                Error('ok:%1', WCUG.C_FindSet_p_1(Company));
            'CUN.C_FindSet_p_1':
                Error('ok:%1', WCUN.C_FindSet_p_1(Company));
            'CUG.C_FindSet_n_0':
                Error('ok:%1', WCUG.C_FindSet_n_0(Company));
            'CUN.C_FindSet_n_0':
                Error('ok:%1', WCUN.C_FindSet_n_0(Company));
            'CUG.C_FindSet_a_0':
                Error('ok:%1', WCUG.C_FindSet_a_0(Company));
            'CUN.C_FindSet_a_0':
                Error('ok:%1', WCUN.C_FindSet_a_0(Company));
            'CUG.C_FindSet_p_0':
                Error('ok:%1', WCUG.C_FindSet_p_0(Company));
            'CUN.C_FindSet_p_0':
                Error('ok:%1', WCUN.C_FindSet_p_0(Company));
            'CUG.C_CalcSums_n_1':
                Error('ok:%1', WCUG.C_CalcSums_n_1(Company));
            'CUN.C_CalcSums_n_1':
                Error('ok:%1', WCUN.C_CalcSums_n_1(Company));
            'CUG.C_CalcSums_a_1':
                Error('ok:%1', WCUG.C_CalcSums_a_1(Company));
            'CUN.C_CalcSums_a_1':
                Error('ok:%1', WCUN.C_CalcSums_a_1(Company));
            'CUG.C_CalcSums_p_1':
                Error('ok:%1', WCUG.C_CalcSums_p_1(Company));
            'CUN.C_CalcSums_p_1':
                Error('ok:%1', WCUN.C_CalcSums_p_1(Company));
            'CUG.C_CalcSums_n_0':
                Error('ok:%1', WCUG.C_CalcSums_n_0(Company));
            'CUN.C_CalcSums_n_0':
                Error('ok:%1', WCUN.C_CalcSums_n_0(Company));
            'CUG.C_CalcSums_a_0':
                Error('ok:%1', WCUG.C_CalcSums_a_0(Company));
            'CUN.C_CalcSums_a_0':
                Error('ok:%1', WCUN.C_CalcSums_a_0(Company));
            'CUG.C_CalcSums_p_0':
                Error('ok:%1', WCUG.C_CalcSums_p_0(Company));
            'CUN.C_CalcSums_p_0':
                Error('ok:%1', WCUN.C_CalcSums_p_0(Company));
            'CUG.C_FRCalcSum_n_1':
                Error('ok:%1', WCUG.C_FRCalcSum_n_1(Company));
            'CUN.C_FRCalcSum_n_1':
                Error('ok:%1', WCUN.C_FRCalcSum_n_1(Company));
            'CUG.C_FRCalcSum_a_1':
                Error('ok:%1', WCUG.C_FRCalcSum_a_1(Company));
            'CUN.C_FRCalcSum_a_1':
                Error('ok:%1', WCUN.C_FRCalcSum_a_1(Company));
            'CUG.C_FRCalcSum_p_1':
                Error('ok:%1', WCUG.C_FRCalcSum_p_1(Company));
            'CUN.C_FRCalcSum_p_1':
                Error('ok:%1', WCUN.C_FRCalcSum_p_1(Company));
            'CUG.C_FRCalcSum_n_0':
                Error('ok:%1', WCUG.C_FRCalcSum_n_0(Company));
            'CUN.C_FRCalcSum_n_0':
                Error('ok:%1', WCUN.C_FRCalcSum_n_0(Company));
            'CUG.C_FRCalcSum_a_0':
                Error('ok:%1', WCUG.C_FRCalcSum_a_0(Company));
            'CUN.C_FRCalcSum_a_0':
                Error('ok:%1', WCUN.C_FRCalcSum_a_0(Company));
            'CUG.C_FRCalcSum_p_0':
                Error('ok:%1', WCUG.C_FRCalcSum_p_0(Company));
            'CUN.C_FRCalcSum_p_0':
                Error('ok:%1', WCUN.C_FRCalcSum_p_0(Company));
            'CUG.C_CalcFields_n_1':
                Error('ok:%1', WCUG.C_CalcFields_n_1(Company));
            'CUN.C_CalcFields_n_1':
                Error('ok:%1', WCUN.C_CalcFields_n_1(Company));
            'CUG.C_CalcFields_a_1':
                Error('ok:%1', WCUG.C_CalcFields_a_1(Company));
            'CUN.C_CalcFields_a_1':
                Error('ok:%1', WCUN.C_CalcFields_a_1(Company));
            'CUG.C_CalcFields_p_1':
                Error('ok:%1', WCUG.C_CalcFields_p_1(Company));
            'CUN.C_CalcFields_p_1':
                Error('ok:%1', WCUN.C_CalcFields_p_1(Company));
            'CUG.C_CalcFields_n_0':
                Error('ok:%1', WCUG.C_CalcFields_n_0(Company));
            'CUN.C_CalcFields_n_0':
                Error('ok:%1', WCUN.C_CalcFields_n_0(Company));
            'CUG.C_CalcFields_a_0':
                Error('ok:%1', WCUG.C_CalcFields_a_0(Company));
            'CUN.C_CalcFields_a_0':
                Error('ok:%1', WCUN.C_CalcFields_a_0(Company));
            'CUG.C_CalcFields_p_0':
                Error('ok:%1', WCUG.C_CalcFields_p_0(Company));
            'CUN.C_CalcFields_p_0':
                Error('ok:%1', WCUN.C_CalcFields_p_0(Company));
            'CUG.C_Insert_n_1':
                Error('ok:%1', WCUG.C_Insert_n_1(Company));
            'CUN.C_Insert_n_1':
                Error('ok:%1', WCUN.C_Insert_n_1(Company));
            'CUG.C_Insert_a_1':
                Error('ok:%1', WCUG.C_Insert_a_1(Company));
            'CUN.C_Insert_a_1':
                Error('ok:%1', WCUN.C_Insert_a_1(Company));
            'CUG.C_Insert_p_1':
                Error('ok:%1', WCUG.C_Insert_p_1(Company));
            'CUN.C_Insert_p_1':
                Error('ok:%1', WCUN.C_Insert_p_1(Company));
            'CUG.C_Modify_n_1':
                Error('ok:%1', WCUG.C_Modify_n_1(Company));
            'CUN.C_Modify_n_1':
                Error('ok:%1', WCUN.C_Modify_n_1(Company));
            'CUG.C_Modify_a_1':
                Error('ok:%1', WCUG.C_Modify_a_1(Company));
            'CUN.C_Modify_a_1':
                Error('ok:%1', WCUN.C_Modify_a_1(Company));
            'CUG.C_Modify_p_1':
                Error('ok:%1', WCUG.C_Modify_p_1(Company));
            'CUN.C_Modify_p_1':
                Error('ok:%1', WCUN.C_Modify_p_1(Company));
            'CUG.C_Modify_n_0':
                Error('ok:%1', WCUG.C_Modify_n_0(Company));
            'CUN.C_Modify_n_0':
                Error('ok:%1', WCUN.C_Modify_n_0(Company));
            'CUG.C_Modify_a_0':
                Error('ok:%1', WCUG.C_Modify_a_0(Company));
            'CUN.C_Modify_a_0':
                Error('ok:%1', WCUN.C_Modify_a_0(Company));
            'CUG.C_Modify_p_0':
                Error('ok:%1', WCUG.C_Modify_p_0(Company));
            'CUN.C_Modify_p_0':
                Error('ok:%1', WCUN.C_Modify_p_0(Company));
            'CUG.C_Delete_n_1':
                Error('ok:%1', WCUG.C_Delete_n_1(Company));
            'CUN.C_Delete_n_1':
                Error('ok:%1', WCUN.C_Delete_n_1(Company));
            'CUG.C_Delete_a_1':
                Error('ok:%1', WCUG.C_Delete_a_1(Company));
            'CUN.C_Delete_a_1':
                Error('ok:%1', WCUN.C_Delete_a_1(Company));
            'CUG.C_Delete_p_1':
                Error('ok:%1', WCUG.C_Delete_p_1(Company));
            'CUN.C_Delete_p_1':
                Error('ok:%1', WCUN.C_Delete_p_1(Company));
            'CUG.C_Delete_n_0':
                Error('ok:%1', WCUG.C_Delete_n_0(Company));
            'CUN.C_Delete_n_0':
                Error('ok:%1', WCUN.C_Delete_n_0(Company));
            'CUG.C_Delete_a_0':
                Error('ok:%1', WCUG.C_Delete_a_0(Company));
            'CUN.C_Delete_a_0':
                Error('ok:%1', WCUN.C_Delete_a_0(Company));
            'CUG.C_Delete_p_0':
                Error('ok:%1', WCUG.C_Delete_p_0(Company));
            'CUN.C_Delete_p_0':
                Error('ok:%1', WCUN.C_Delete_p_0(Company));
            'CUG.C_ModifyAll_n_1':
                Error('ok:%1', WCUG.C_ModifyAll_n_1(Company));
            'CUN.C_ModifyAll_n_1':
                Error('ok:%1', WCUN.C_ModifyAll_n_1(Company));
            'CUG.C_ModifyAll_a_1':
                Error('ok:%1', WCUG.C_ModifyAll_a_1(Company));
            'CUN.C_ModifyAll_a_1':
                Error('ok:%1', WCUN.C_ModifyAll_a_1(Company));
            'CUG.C_ModifyAll_p_1':
                Error('ok:%1', WCUG.C_ModifyAll_p_1(Company));
            'CUN.C_ModifyAll_p_1':
                Error('ok:%1', WCUN.C_ModifyAll_p_1(Company));
            'CUG.C_ModifyAll_n_0':
                Error('ok:%1', WCUG.C_ModifyAll_n_0(Company));
            'CUN.C_ModifyAll_n_0':
                Error('ok:%1', WCUN.C_ModifyAll_n_0(Company));
            'CUG.C_ModifyAll_a_0':
                Error('ok:%1', WCUG.C_ModifyAll_a_0(Company));
            'CUN.C_ModifyAll_a_0':
                Error('ok:%1', WCUN.C_ModifyAll_a_0(Company));
            'CUG.C_ModifyAll_p_0':
                Error('ok:%1', WCUG.C_ModifyAll_p_0(Company));
            'CUN.C_ModifyAll_p_0':
                Error('ok:%1', WCUN.C_ModifyAll_p_0(Company));
            'CUG.C_DeleteAll_n_1':
                Error('ok:%1', WCUG.C_DeleteAll_n_1(Company));
            'CUN.C_DeleteAll_n_1':
                Error('ok:%1', WCUN.C_DeleteAll_n_1(Company));
            'CUG.C_DeleteAll_a_1':
                Error('ok:%1', WCUG.C_DeleteAll_a_1(Company));
            'CUN.C_DeleteAll_a_1':
                Error('ok:%1', WCUN.C_DeleteAll_a_1(Company));
            'CUG.C_DeleteAll_p_1':
                Error('ok:%1', WCUG.C_DeleteAll_p_1(Company));
            'CUN.C_DeleteAll_p_1':
                Error('ok:%1', WCUN.C_DeleteAll_p_1(Company));
            'CUG.C_DeleteAll_n_0':
                Error('ok:%1', WCUG.C_DeleteAll_n_0(Company));
            'CUN.C_DeleteAll_n_0':
                Error('ok:%1', WCUN.C_DeleteAll_n_0(Company));
            'CUG.C_DeleteAll_a_0':
                Error('ok:%1', WCUG.C_DeleteAll_a_0(Company));
            'CUN.C_DeleteAll_a_0':
                Error('ok:%1', WCUN.C_DeleteAll_a_0(Company));
            'CUG.C_DeleteAll_p_0':
                Error('ok:%1', WCUG.C_DeleteAll_p_0(Company));
            'CUN.C_DeleteAll_p_0':
                Error('ok:%1', WCUN.C_DeleteAll_p_0(Company));
            'CUG.C_Truncate_n_1':
                Error('ok:%1', WCUG.C_Truncate_n_1(Company));
            'CUN.C_Truncate_n_1':
                Error('ok:%1', WCUN.C_Truncate_n_1(Company));
            'CUG.C_Truncate_a_1':
                Error('ok:%1', WCUG.C_Truncate_a_1(Company));
            'CUN.C_Truncate_a_1':
                Error('ok:%1', WCUN.C_Truncate_a_1(Company));
            'CUG.C_Truncate_p_1':
                Error('ok:%1', WCUG.C_Truncate_p_1(Company));
            'CUN.C_Truncate_p_1':
                Error('ok:%1', WCUN.C_Truncate_p_1(Company));
            'CUG.C_Truncate_n_0':
                Error('ok:%1', WCUG.C_Truncate_n_0(Company));
            'CUN.C_Truncate_n_0':
                Error('ok:%1', WCUN.C_Truncate_n_0(Company));
            'CUG.C_Truncate_a_0':
                Error('ok:%1', WCUG.C_Truncate_a_0(Company));
            'CUN.C_Truncate_a_0':
                Error('ok:%1', WCUN.C_Truncate_a_0(Company));
            'CUG.C_Truncate_p_0':
                Error('ok:%1', WCUG.C_Truncate_p_0(Company));
            'CUN.C_Truncate_p_0':
                Error('ok:%1', WCUN.C_Truncate_p_0(Company));
            else
                Error('no call %1', CallName);
        end;
    end;
}
