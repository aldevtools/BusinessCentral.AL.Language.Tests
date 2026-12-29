// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935) and "LT Y19 Row" (91900), record/Y19PermObjects.al;
//   Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseMatrixObjects.al.
// Probe (al-runner issue 8066), matrix part B: table property x attribute x level the permission sets give x Permissions property. A cell id reads b.operation.tp{0=none,l=lower,u=upper}.at{a=attribute,n=none}.{G,N}.lv{n=none,i=indirect,d=direct}.
//   G = the object has a Permissions property on the tables, N = it does not. Each cell seeds the rows, assigns one set, runs one
//   access inside asserterror that ends with the own error 'ok:<result>', and observes the access the error text names and its code.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93088 "LT IM Matrix Levels"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: the outcomes of the group PropertyAttributeSets_Insert are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.Insert.tp0.atn.G.lvn', 'CUG.B_Insert_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tp0.atn.G.lvi', 'CUG.B_Insert_0_n', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tp0.atn.G.lvd', 'CUG.B_Insert_0_n', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tp0.atn.N.lvn', 'CUN.B_Insert_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tp0.atn.N.lvi', 'CUN.B_Insert_0_n', 'LT IM Ind I', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tp0.atn.N.lvd', 'CUN.B_Insert_0_n', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tp0.ata.G.lvn', 'CUG.B_Insert_0_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Insert.tp0.ata.G.lvi', 'CUG.B_Insert_0_a', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tp0.ata.G.lvd', 'CUG.B_Insert_0_a', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tp0.ata.N.lvn', 'CUN.B_Insert_0_a', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tp0.ata.N.lvi', 'CUN.B_Insert_0_a', 'LT IM Ind I', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tp0.ata.N.lvd', 'CUN.B_Insert_0_a', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpl.atn.G.lvn', 'CUG.B_Insert_l_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Insert.tpl.atn.G.lvi', 'CUG.B_Insert_l_n', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tpl.atn.G.lvd', 'CUG.B_Insert_l_n', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpl.atn.N.lvn', 'CUN.B_Insert_l_n', 'LT IM None', 'TableData 93067 LT IM Low I Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tpl.atn.N.lvi', 'CUN.B_Insert_l_n', 'LT IM Ind I', 'TableData 93067 LT IM Low I Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tpl.atn.N.lvd', 'CUN.B_Insert_l_n', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpl.ata.G.lvn', 'CUG.B_Insert_l_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Insert.tpl.ata.G.lvi', 'CUG.B_Insert_l_a', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tpl.ata.G.lvd', 'CUG.B_Insert_l_a', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpl.ata.N.lvn', 'CUN.B_Insert_l_a', 'LT IM None', 'TableData 93067 LT IM Low I Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tpl.ata.N.lvi', 'CUN.B_Insert_l_a', 'LT IM Ind I', 'TableData 93067 LT IM Low I Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('b.Insert.tpl.ata.N.lvd', 'CUN.B_Insert_l_a', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.atn.G.lvn', 'CUG.B_Insert_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Insert.tpu.atn.G.lvi', 'CUG.B_Insert_u_n', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.atn.G.lvd', 'CUG.B_Insert_u_n', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.atn.N.lvn', 'CUN.B_Insert_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Insert.tpu.atn.N.lvi', 'CUN.B_Insert_u_n', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.atn.N.lvd', 'CUN.B_Insert_u_n', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.ata.G.lvn', 'CUG.B_Insert_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Insert.tpu.ata.G.lvi', 'CUG.B_Insert_u_a', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.ata.G.lvd', 'CUG.B_Insert_u_a', 'LT IM Dir I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.ata.N.lvn', 'CUN.B_Insert_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Insert.tpu.ata.N.lvi', 'CUN.B_Insert_u_a', 'LT IM Ind I', 'ok:', 'Dialog');
        Run('b.Insert.tpu.ata.N.lvd', 'CUN.B_Insert_u_a', 'LT IM Dir I', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_Modify are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_Modify()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.Modify.tp0.atn.G.lvn', 'CUG.B_Modify_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tp0.atn.G.lvi', 'CUG.B_Modify_0_n', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tp0.atn.G.lvd', 'CUG.B_Modify_0_n', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tp0.atn.N.lvn', 'CUN.B_Modify_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tp0.atn.N.lvi', 'CUN.B_Modify_0_n', 'LT IM Ind M', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tp0.atn.N.lvd', 'CUN.B_Modify_0_n', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tp0.ata.G.lvn', 'CUG.B_Modify_0_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Modify.tp0.ata.G.lvi', 'CUG.B_Modify_0_a', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tp0.ata.G.lvd', 'CUG.B_Modify_0_a', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tp0.ata.N.lvn', 'CUN.B_Modify_0_a', 'LT IM None', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tp0.ata.N.lvi', 'CUN.B_Modify_0_a', 'LT IM Ind M', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tp0.ata.N.lvd', 'CUN.B_Modify_0_a', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpl.atn.G.lvn', 'CUG.B_Modify_l_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Modify.tpl.atn.G.lvi', 'CUG.B_Modify_l_n', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tpl.atn.G.lvd', 'CUG.B_Modify_l_n', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpl.atn.N.lvn', 'CUN.B_Modify_l_n', 'LT IM None', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tpl.atn.N.lvi', 'CUN.B_Modify_l_n', 'LT IM Ind M', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tpl.atn.N.lvd', 'CUN.B_Modify_l_n', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpl.ata.G.lvn', 'CUG.B_Modify_l_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Modify.tpl.ata.G.lvi', 'CUG.B_Modify_l_a', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tpl.ata.G.lvd', 'CUG.B_Modify_l_a', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpl.ata.N.lvn', 'CUN.B_Modify_l_a', 'LT IM None', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tpl.ata.N.lvi', 'CUN.B_Modify_l_a', 'LT IM Ind M', 'TableData 93069 LT IM Low M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('b.Modify.tpl.ata.N.lvd', 'CUN.B_Modify_l_a', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.atn.G.lvn', 'CUG.B_Modify_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Modify.tpu.atn.G.lvi', 'CUG.B_Modify_u_n', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.atn.G.lvd', 'CUG.B_Modify_u_n', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.atn.N.lvn', 'CUN.B_Modify_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Modify.tpu.atn.N.lvi', 'CUN.B_Modify_u_n', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.atn.N.lvd', 'CUN.B_Modify_u_n', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.ata.G.lvn', 'CUG.B_Modify_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Modify.tpu.ata.G.lvi', 'CUG.B_Modify_u_a', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.ata.G.lvd', 'CUG.B_Modify_u_a', 'LT IM Dir M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.ata.N.lvn', 'CUN.B_Modify_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Modify.tpu.ata.N.lvi', 'CUN.B_Modify_u_a', 'LT IM Ind M', 'ok:', 'Dialog');
        Run('b.Modify.tpu.ata.N.lvd', 'CUN.B_Modify_u_a', 'LT IM Dir M', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_Delete are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_Delete()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.Delete.tp0.atn.G.lvn', 'CUG.B_Delete_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tp0.atn.G.lvi', 'CUG.B_Delete_0_n', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tp0.atn.G.lvd', 'CUG.B_Delete_0_n', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tp0.atn.N.lvn', 'CUN.B_Delete_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tp0.atn.N.lvi', 'CUN.B_Delete_0_n', 'LT IM Ind D', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tp0.atn.N.lvd', 'CUN.B_Delete_0_n', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tp0.ata.G.lvn', 'CUG.B_Delete_0_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Delete.tp0.ata.G.lvi', 'CUG.B_Delete_0_a', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tp0.ata.G.lvd', 'CUG.B_Delete_0_a', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tp0.ata.N.lvn', 'CUN.B_Delete_0_a', 'LT IM None', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tp0.ata.N.lvi', 'CUN.B_Delete_0_a', 'LT IM Ind D', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tp0.ata.N.lvd', 'CUN.B_Delete_0_a', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpl.atn.G.lvn', 'CUG.B_Delete_l_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Delete.tpl.atn.G.lvi', 'CUG.B_Delete_l_n', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tpl.atn.G.lvd', 'CUG.B_Delete_l_n', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpl.atn.N.lvn', 'CUN.B_Delete_l_n', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tpl.atn.N.lvi', 'CUN.B_Delete_l_n', 'LT IM Ind D', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tpl.atn.N.lvd', 'CUN.B_Delete_l_n', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpl.ata.G.lvn', 'CUG.B_Delete_l_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Delete.tpl.ata.G.lvi', 'CUG.B_Delete_l_a', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tpl.ata.G.lvd', 'CUG.B_Delete_l_a', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpl.ata.N.lvn', 'CUN.B_Delete_l_a', 'LT IM None', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tpl.ata.N.lvi', 'CUN.B_Delete_l_a', 'LT IM Ind D', 'TableData 93071 LT IM Low D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('b.Delete.tpl.ata.N.lvd', 'CUN.B_Delete_l_a', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.atn.G.lvn', 'CUG.B_Delete_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Delete.tpu.atn.G.lvi', 'CUG.B_Delete_u_n', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.atn.G.lvd', 'CUG.B_Delete_u_n', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.atn.N.lvn', 'CUN.B_Delete_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Delete.tpu.atn.N.lvi', 'CUN.B_Delete_u_n', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.atn.N.lvd', 'CUN.B_Delete_u_n', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.ata.G.lvn', 'CUG.B_Delete_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Delete.tpu.ata.G.lvi', 'CUG.B_Delete_u_a', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.ata.G.lvd', 'CUG.B_Delete_u_a', 'LT IM Dir D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.ata.N.lvn', 'CUN.B_Delete_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Delete.tpu.ata.N.lvi', 'CUN.B_Delete_u_a', 'LT IM Ind D', 'ok:', 'Dialog');
        Run('b.Delete.tpu.ata.N.lvd', 'CUN.B_Delete_u_a', 'LT IM Dir D', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_Get are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.Get.tp0.atn.G.lvn', 'CUG.B_Get_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tp0.atn.G.lvi', 'CUG.B_Get_0_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tp0.atn.G.lvd', 'CUG.B_Get_0_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tp0.atn.N.lvn', 'CUN.B_Get_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tp0.atn.N.lvi', 'CUN.B_Get_0_n', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tp0.atn.N.lvd', 'CUN.B_Get_0_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tp0.ata.G.lvn', 'CUG.B_Get_0_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Get.tp0.ata.G.lvi', 'CUG.B_Get_0_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tp0.ata.G.lvd', 'CUG.B_Get_0_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tp0.ata.N.lvn', 'CUN.B_Get_0_a', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tp0.ata.N.lvi', 'CUN.B_Get_0_a', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tp0.ata.N.lvd', 'CUN.B_Get_0_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpl.atn.G.lvn', 'CUG.B_Get_l_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Get.tpl.atn.G.lvi', 'CUG.B_Get_l_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tpl.atn.G.lvd', 'CUG.B_Get_l_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpl.atn.N.lvn', 'CUN.B_Get_l_n', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tpl.atn.N.lvi', 'CUN.B_Get_l_n', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tpl.atn.N.lvd', 'CUN.B_Get_l_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpl.ata.G.lvn', 'CUG.B_Get_l_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Get.tpl.ata.G.lvi', 'CUG.B_Get_l_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tpl.ata.G.lvd', 'CUG.B_Get_l_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpl.ata.N.lvn', 'CUN.B_Get_l_a', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tpl.ata.N.lvi', 'CUN.B_Get_l_a', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.Get.tpl.ata.N.lvd', 'CUN.B_Get_l_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpu.atn.G.lvn', 'CUG.B_Get_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Get.tpu.atn.G.lvi', 'CUG.B_Get_u_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tpu.atn.G.lvd', 'CUG.B_Get_u_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpu.atn.N.lvn', 'CUN.B_Get_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Get.tpu.atn.N.lvi', 'CUN.B_Get_u_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tpu.atn.N.lvd', 'CUN.B_Get_u_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpu.ata.G.lvn', 'CUG.B_Get_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Get.tpu.ata.G.lvi', 'CUG.B_Get_u_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tpu.ata.G.lvd', 'CUG.B_Get_u_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.Get.tpu.ata.N.lvn', 'CUN.B_Get_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.Get.tpu.ata.N.lvi', 'CUN.B_Get_u_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.Get.tpu.ata.N.lvd', 'CUN.B_Get_u_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_FindFirst are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_FindFirst()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.FindFirst.tp0.atn.G.lvn', 'CUG.B_FindFirst_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tp0.atn.G.lvi', 'CUG.B_FindFirst_0_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tp0.atn.G.lvd', 'CUG.B_FindFirst_0_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tp0.atn.N.lvn', 'CUN.B_FindFirst_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tp0.atn.N.lvi', 'CUN.B_FindFirst_0_n', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tp0.atn.N.lvd', 'CUN.B_FindFirst_0_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tp0.ata.G.lvn', 'CUG.B_FindFirst_0_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindFirst.tp0.ata.G.lvi', 'CUG.B_FindFirst_0_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tp0.ata.G.lvd', 'CUG.B_FindFirst_0_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tp0.ata.N.lvn', 'CUN.B_FindFirst_0_a', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tp0.ata.N.lvi', 'CUN.B_FindFirst_0_a', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tp0.ata.N.lvd', 'CUN.B_FindFirst_0_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.atn.G.lvn', 'CUG.B_FindFirst_l_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.atn.G.lvi', 'CUG.B_FindFirst_l_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.atn.G.lvd', 'CUG.B_FindFirst_l_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.atn.N.lvn', 'CUN.B_FindFirst_l_n', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tpl.atn.N.lvi', 'CUN.B_FindFirst_l_n', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tpl.atn.N.lvd', 'CUN.B_FindFirst_l_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.ata.G.lvn', 'CUG.B_FindFirst_l_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.ata.G.lvi', 'CUG.B_FindFirst_l_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.ata.G.lvd', 'CUG.B_FindFirst_l_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpl.ata.N.lvn', 'CUN.B_FindFirst_l_a', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tpl.ata.N.lvi', 'CUN.B_FindFirst_l_a', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindFirst.tpl.ata.N.lvd', 'CUN.B_FindFirst_l_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.atn.G.lvn', 'CUG.B_FindFirst_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.atn.G.lvi', 'CUG.B_FindFirst_u_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.atn.G.lvd', 'CUG.B_FindFirst_u_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.atn.N.lvn', 'CUN.B_FindFirst_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.atn.N.lvi', 'CUN.B_FindFirst_u_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.atn.N.lvd', 'CUN.B_FindFirst_u_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.ata.G.lvn', 'CUG.B_FindFirst_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.ata.G.lvi', 'CUG.B_FindFirst_u_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.ata.G.lvd', 'CUG.B_FindFirst_u_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.ata.N.lvn', 'CUN.B_FindFirst_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.ata.N.lvi', 'CUN.B_FindFirst_u_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindFirst.tpu.ata.N.lvd', 'CUN.B_FindFirst_u_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_FindSet are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_FindSet()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.FindSet.tp0.atn.G.lvn', 'CUG.B_FindSet_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tp0.atn.G.lvi', 'CUG.B_FindSet_0_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tp0.atn.G.lvd', 'CUG.B_FindSet_0_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tp0.atn.N.lvn', 'CUN.B_FindSet_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tp0.atn.N.lvi', 'CUN.B_FindSet_0_n', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tp0.atn.N.lvd', 'CUN.B_FindSet_0_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tp0.ata.G.lvn', 'CUG.B_FindSet_0_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindSet.tp0.ata.G.lvi', 'CUG.B_FindSet_0_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tp0.ata.G.lvd', 'CUG.B_FindSet_0_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tp0.ata.N.lvn', 'CUN.B_FindSet_0_a', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tp0.ata.N.lvi', 'CUN.B_FindSet_0_a', 'LT IM Ind R', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tp0.ata.N.lvd', 'CUN.B_FindSet_0_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.atn.G.lvn', 'CUG.B_FindSet_l_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.atn.G.lvi', 'CUG.B_FindSet_l_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.atn.G.lvd', 'CUG.B_FindSet_l_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.atn.N.lvn', 'CUN.B_FindSet_l_n', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tpl.atn.N.lvi', 'CUN.B_FindSet_l_n', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tpl.atn.N.lvd', 'CUN.B_FindSet_l_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.ata.G.lvn', 'CUG.B_FindSet_l_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.ata.G.lvi', 'CUG.B_FindSet_l_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.ata.G.lvd', 'CUG.B_FindSet_l_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpl.ata.N.lvn', 'CUN.B_FindSet_l_a', 'LT IM None', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tpl.ata.N.lvi', 'CUN.B_FindSet_l_a', 'LT IM Ind R', 'TableData 93073 LT IM Low R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FindSet.tpl.ata.N.lvd', 'CUN.B_FindSet_l_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.atn.G.lvn', 'CUG.B_FindSet_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.atn.G.lvi', 'CUG.B_FindSet_u_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.atn.G.lvd', 'CUG.B_FindSet_u_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.atn.N.lvn', 'CUN.B_FindSet_u_n', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.atn.N.lvi', 'CUN.B_FindSet_u_n', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.atn.N.lvd', 'CUN.B_FindSet_u_n', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.ata.G.lvn', 'CUG.B_FindSet_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.ata.G.lvi', 'CUG.B_FindSet_u_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.ata.G.lvd', 'CUG.B_FindSet_u_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.ata.N.lvn', 'CUN.B_FindSet_u_a', 'LT IM None', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.ata.N.lvi', 'CUN.B_FindSet_u_a', 'LT IM Ind R', 'ok:', 'Dialog');
        Run('b.FindSet.tpu.ata.N.lvd', 'CUN.B_FindSet_u_a', 'LT IM Dir R', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_CalcSums are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.CalcSums.tp0.atn.G.lvn', 'CUG.B_CalcSums_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.CalcSums.tp0.atn.G.lvi', 'CUG.B_CalcSums_0_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.atn.G.lvd', 'CUG.B_CalcSums_0_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.atn.N.lvn', 'CUN.B_CalcSums_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.CalcSums.tp0.atn.N.lvi', 'CUN.B_CalcSums_0_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.atn.N.lvd', 'CUN.B_CalcSums_0_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.ata.G.lvn', 'CUG.B_CalcSums_0_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.ata.G.lvi', 'CUG.B_CalcSums_0_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.ata.G.lvd', 'CUG.B_CalcSums_0_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.ata.N.lvn', 'CUN.B_CalcSums_0_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.ata.N.lvi', 'CUN.B_CalcSums_0_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tp0.ata.N.lvd', 'CUN.B_CalcSums_0_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.atn.G.lvn', 'CUG.B_CalcSums_l_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.atn.G.lvi', 'CUG.B_CalcSums_l_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.atn.G.lvd', 'CUG.B_CalcSums_l_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.atn.N.lvn', 'CUN.B_CalcSums_l_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.atn.N.lvi', 'CUN.B_CalcSums_l_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.atn.N.lvd', 'CUN.B_CalcSums_l_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.ata.G.lvn', 'CUG.B_CalcSums_l_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.ata.G.lvi', 'CUG.B_CalcSums_l_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.ata.G.lvd', 'CUG.B_CalcSums_l_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.ata.N.lvn', 'CUN.B_CalcSums_l_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.ata.N.lvi', 'CUN.B_CalcSums_l_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpl.ata.N.lvd', 'CUN.B_CalcSums_l_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.atn.G.lvn', 'CUG.B_CalcSums_u_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.atn.G.lvi', 'CUG.B_CalcSums_u_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.atn.G.lvd', 'CUG.B_CalcSums_u_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.atn.N.lvn', 'CUN.B_CalcSums_u_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.atn.N.lvi', 'CUN.B_CalcSums_u_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.atn.N.lvd', 'CUN.B_CalcSums_u_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.ata.G.lvn', 'CUG.B_CalcSums_u_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.ata.G.lvi', 'CUG.B_CalcSums_u_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.ata.G.lvd', 'CUG.B_CalcSums_u_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.ata.N.lvn', 'CUN.B_CalcSums_u_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.ata.N.lvi', 'CUN.B_CalcSums_u_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcSums.tpu.ata.N.lvd', 'CUN.B_CalcSums_u_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_FRCalcSum are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_FRCalcSum()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.FRCalcSum.tp0.atn.G.lvn', 'CUG.B_FRCalcSum_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FRCalcSum.tp0.atn.G.lvi', 'CUG.B_FRCalcSum_0_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.atn.G.lvd', 'CUG.B_FRCalcSum_0_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.atn.N.lvn', 'CUN.B_FRCalcSum_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.FRCalcSum.tp0.atn.N.lvi', 'CUN.B_FRCalcSum_0_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.atn.N.lvd', 'CUN.B_FRCalcSum_0_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.ata.G.lvn', 'CUG.B_FRCalcSum_0_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.ata.G.lvi', 'CUG.B_FRCalcSum_0_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.ata.G.lvd', 'CUG.B_FRCalcSum_0_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.ata.N.lvn', 'CUN.B_FRCalcSum_0_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.ata.N.lvi', 'CUN.B_FRCalcSum_0_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tp0.ata.N.lvd', 'CUN.B_FRCalcSum_0_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.atn.G.lvn', 'CUG.B_FRCalcSum_l_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.atn.G.lvi', 'CUG.B_FRCalcSum_l_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.atn.G.lvd', 'CUG.B_FRCalcSum_l_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.atn.N.lvn', 'CUN.B_FRCalcSum_l_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.atn.N.lvi', 'CUN.B_FRCalcSum_l_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.atn.N.lvd', 'CUN.B_FRCalcSum_l_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.ata.G.lvn', 'CUG.B_FRCalcSum_l_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.ata.G.lvi', 'CUG.B_FRCalcSum_l_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.ata.G.lvd', 'CUG.B_FRCalcSum_l_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.ata.N.lvn', 'CUN.B_FRCalcSum_l_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.ata.N.lvi', 'CUN.B_FRCalcSum_l_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpl.ata.N.lvd', 'CUN.B_FRCalcSum_l_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.atn.G.lvn', 'CUG.B_FRCalcSum_u_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.atn.G.lvi', 'CUG.B_FRCalcSum_u_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.atn.G.lvd', 'CUG.B_FRCalcSum_u_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.atn.N.lvn', 'CUN.B_FRCalcSum_u_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.atn.N.lvi', 'CUN.B_FRCalcSum_u_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.atn.N.lvd', 'CUN.B_FRCalcSum_u_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.ata.G.lvn', 'CUG.B_FRCalcSum_u_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.ata.G.lvi', 'CUG.B_FRCalcSum_u_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.ata.G.lvd', 'CUG.B_FRCalcSum_u_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.ata.N.lvn', 'CUN.B_FRCalcSum_u_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.ata.N.lvi', 'CUN.B_FRCalcSum_u_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.FRCalcSum.tpu.ata.N.lvd', 'CUN.B_FRCalcSum_u_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group PropertyAttributeSets_CalcFields are the ones listed per cell.
    [Test]
    procedure PropertyAttributeSets_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('b.CalcFields.tp0.atn.G.lvn', 'CUG.B_CalcFields_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.CalcFields.tp0.atn.G.lvi', 'CUG.B_CalcFields_0_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.atn.G.lvd', 'CUG.B_CalcFields_0_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.atn.N.lvn', 'CUN.B_CalcFields_0_n', 'LT IM None', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('b.CalcFields.tp0.atn.N.lvi', 'CUN.B_CalcFields_0_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.atn.N.lvd', 'CUN.B_CalcFields_0_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.ata.G.lvn', 'CUG.B_CalcFields_0_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.ata.G.lvi', 'CUG.B_CalcFields_0_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.ata.G.lvd', 'CUG.B_CalcFields_0_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.ata.N.lvn', 'CUN.B_CalcFields_0_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.ata.N.lvi', 'CUN.B_CalcFields_0_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tp0.ata.N.lvd', 'CUN.B_CalcFields_0_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.atn.G.lvn', 'CUG.B_CalcFields_l_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.atn.G.lvi', 'CUG.B_CalcFields_l_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.atn.G.lvd', 'CUG.B_CalcFields_l_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.atn.N.lvn', 'CUN.B_CalcFields_l_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.atn.N.lvi', 'CUN.B_CalcFields_l_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.atn.N.lvd', 'CUN.B_CalcFields_l_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.ata.G.lvn', 'CUG.B_CalcFields_l_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.ata.G.lvi', 'CUG.B_CalcFields_l_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.ata.G.lvd', 'CUG.B_CalcFields_l_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.ata.N.lvn', 'CUN.B_CalcFields_l_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.ata.N.lvi', 'CUN.B_CalcFields_l_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpl.ata.N.lvd', 'CUN.B_CalcFields_l_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.atn.G.lvn', 'CUG.B_CalcFields_u_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.atn.G.lvi', 'CUG.B_CalcFields_u_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.atn.G.lvd', 'CUG.B_CalcFields_u_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.atn.N.lvn', 'CUN.B_CalcFields_u_n', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.atn.N.lvi', 'CUN.B_CalcFields_u_n', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.atn.N.lvd', 'CUN.B_CalcFields_u_n', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.ata.G.lvn', 'CUG.B_CalcFields_u_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.ata.G.lvi', 'CUG.B_CalcFields_u_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.ata.G.lvd', 'CUG.B_CalcFields_u_a', 'LT IM Dir R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.ata.N.lvn', 'CUN.B_CalcFields_u_a', 'LT IM None', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.ata.N.lvi', 'CUN.B_CalcFields_u_a', 'LT IM Ind R', 'ok:10', 'Dialog');
        Run('b.CalcFields.tpu.ata.N.lvd', 'CUN.B_CalcFields_u_a', 'LT IM Dir R', 'ok:10', 'Dialog');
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
            'CUG.B_Insert_0_n':
                Error('ok:%1', WCUG.B_Insert_0_n());
            'CUN.B_Insert_0_n':
                Error('ok:%1', WCUN.B_Insert_0_n());
            'CUG.B_Insert_0_a':
                Error('ok:%1', WCUG.B_Insert_0_a());
            'CUN.B_Insert_0_a':
                Error('ok:%1', WCUN.B_Insert_0_a());
            'CUG.B_Insert_l_n':
                Error('ok:%1', WCUG.B_Insert_l_n());
            'CUN.B_Insert_l_n':
                Error('ok:%1', WCUN.B_Insert_l_n());
            'CUG.B_Insert_l_a':
                Error('ok:%1', WCUG.B_Insert_l_a());
            'CUN.B_Insert_l_a':
                Error('ok:%1', WCUN.B_Insert_l_a());
            'CUG.B_Insert_u_n':
                Error('ok:%1', WCUG.B_Insert_u_n());
            'CUN.B_Insert_u_n':
                Error('ok:%1', WCUN.B_Insert_u_n());
            'CUG.B_Insert_u_a':
                Error('ok:%1', WCUG.B_Insert_u_a());
            'CUN.B_Insert_u_a':
                Error('ok:%1', WCUN.B_Insert_u_a());
            'CUG.B_Modify_0_n':
                Error('ok:%1', WCUG.B_Modify_0_n());
            'CUN.B_Modify_0_n':
                Error('ok:%1', WCUN.B_Modify_0_n());
            'CUG.B_Modify_0_a':
                Error('ok:%1', WCUG.B_Modify_0_a());
            'CUN.B_Modify_0_a':
                Error('ok:%1', WCUN.B_Modify_0_a());
            'CUG.B_Modify_l_n':
                Error('ok:%1', WCUG.B_Modify_l_n());
            'CUN.B_Modify_l_n':
                Error('ok:%1', WCUN.B_Modify_l_n());
            'CUG.B_Modify_l_a':
                Error('ok:%1', WCUG.B_Modify_l_a());
            'CUN.B_Modify_l_a':
                Error('ok:%1', WCUN.B_Modify_l_a());
            'CUG.B_Modify_u_n':
                Error('ok:%1', WCUG.B_Modify_u_n());
            'CUN.B_Modify_u_n':
                Error('ok:%1', WCUN.B_Modify_u_n());
            'CUG.B_Modify_u_a':
                Error('ok:%1', WCUG.B_Modify_u_a());
            'CUN.B_Modify_u_a':
                Error('ok:%1', WCUN.B_Modify_u_a());
            'CUG.B_Delete_0_n':
                Error('ok:%1', WCUG.B_Delete_0_n());
            'CUN.B_Delete_0_n':
                Error('ok:%1', WCUN.B_Delete_0_n());
            'CUG.B_Delete_0_a':
                Error('ok:%1', WCUG.B_Delete_0_a());
            'CUN.B_Delete_0_a':
                Error('ok:%1', WCUN.B_Delete_0_a());
            'CUG.B_Delete_l_n':
                Error('ok:%1', WCUG.B_Delete_l_n());
            'CUN.B_Delete_l_n':
                Error('ok:%1', WCUN.B_Delete_l_n());
            'CUG.B_Delete_l_a':
                Error('ok:%1', WCUG.B_Delete_l_a());
            'CUN.B_Delete_l_a':
                Error('ok:%1', WCUN.B_Delete_l_a());
            'CUG.B_Delete_u_n':
                Error('ok:%1', WCUG.B_Delete_u_n());
            'CUN.B_Delete_u_n':
                Error('ok:%1', WCUN.B_Delete_u_n());
            'CUG.B_Delete_u_a':
                Error('ok:%1', WCUG.B_Delete_u_a());
            'CUN.B_Delete_u_a':
                Error('ok:%1', WCUN.B_Delete_u_a());
            'CUG.B_Get_0_n':
                Error('ok:%1', WCUG.B_Get_0_n());
            'CUN.B_Get_0_n':
                Error('ok:%1', WCUN.B_Get_0_n());
            'CUG.B_Get_0_a':
                Error('ok:%1', WCUG.B_Get_0_a());
            'CUN.B_Get_0_a':
                Error('ok:%1', WCUN.B_Get_0_a());
            'CUG.B_Get_l_n':
                Error('ok:%1', WCUG.B_Get_l_n());
            'CUN.B_Get_l_n':
                Error('ok:%1', WCUN.B_Get_l_n());
            'CUG.B_Get_l_a':
                Error('ok:%1', WCUG.B_Get_l_a());
            'CUN.B_Get_l_a':
                Error('ok:%1', WCUN.B_Get_l_a());
            'CUG.B_Get_u_n':
                Error('ok:%1', WCUG.B_Get_u_n());
            'CUN.B_Get_u_n':
                Error('ok:%1', WCUN.B_Get_u_n());
            'CUG.B_Get_u_a':
                Error('ok:%1', WCUG.B_Get_u_a());
            'CUN.B_Get_u_a':
                Error('ok:%1', WCUN.B_Get_u_a());
            'CUG.B_FindFirst_0_n':
                Error('ok:%1', WCUG.B_FindFirst_0_n());
            'CUN.B_FindFirst_0_n':
                Error('ok:%1', WCUN.B_FindFirst_0_n());
            'CUG.B_FindFirst_0_a':
                Error('ok:%1', WCUG.B_FindFirst_0_a());
            'CUN.B_FindFirst_0_a':
                Error('ok:%1', WCUN.B_FindFirst_0_a());
            'CUG.B_FindFirst_l_n':
                Error('ok:%1', WCUG.B_FindFirst_l_n());
            'CUN.B_FindFirst_l_n':
                Error('ok:%1', WCUN.B_FindFirst_l_n());
            'CUG.B_FindFirst_l_a':
                Error('ok:%1', WCUG.B_FindFirst_l_a());
            'CUN.B_FindFirst_l_a':
                Error('ok:%1', WCUN.B_FindFirst_l_a());
            'CUG.B_FindFirst_u_n':
                Error('ok:%1', WCUG.B_FindFirst_u_n());
            'CUN.B_FindFirst_u_n':
                Error('ok:%1', WCUN.B_FindFirst_u_n());
            'CUG.B_FindFirst_u_a':
                Error('ok:%1', WCUG.B_FindFirst_u_a());
            'CUN.B_FindFirst_u_a':
                Error('ok:%1', WCUN.B_FindFirst_u_a());
            'CUG.B_FindSet_0_n':
                Error('ok:%1', WCUG.B_FindSet_0_n());
            'CUN.B_FindSet_0_n':
                Error('ok:%1', WCUN.B_FindSet_0_n());
            'CUG.B_FindSet_0_a':
                Error('ok:%1', WCUG.B_FindSet_0_a());
            'CUN.B_FindSet_0_a':
                Error('ok:%1', WCUN.B_FindSet_0_a());
            'CUG.B_FindSet_l_n':
                Error('ok:%1', WCUG.B_FindSet_l_n());
            'CUN.B_FindSet_l_n':
                Error('ok:%1', WCUN.B_FindSet_l_n());
            'CUG.B_FindSet_l_a':
                Error('ok:%1', WCUG.B_FindSet_l_a());
            'CUN.B_FindSet_l_a':
                Error('ok:%1', WCUN.B_FindSet_l_a());
            'CUG.B_FindSet_u_n':
                Error('ok:%1', WCUG.B_FindSet_u_n());
            'CUN.B_FindSet_u_n':
                Error('ok:%1', WCUN.B_FindSet_u_n());
            'CUG.B_FindSet_u_a':
                Error('ok:%1', WCUG.B_FindSet_u_a());
            'CUN.B_FindSet_u_a':
                Error('ok:%1', WCUN.B_FindSet_u_a());
            'CUG.B_CalcSums_0_n':
                Error('ok:%1', WCUG.B_CalcSums_0_n());
            'CUN.B_CalcSums_0_n':
                Error('ok:%1', WCUN.B_CalcSums_0_n());
            'CUG.B_CalcSums_0_a':
                Error('ok:%1', WCUG.B_CalcSums_0_a());
            'CUN.B_CalcSums_0_a':
                Error('ok:%1', WCUN.B_CalcSums_0_a());
            'CUG.B_CalcSums_l_n':
                Error('ok:%1', WCUG.B_CalcSums_l_n());
            'CUN.B_CalcSums_l_n':
                Error('ok:%1', WCUN.B_CalcSums_l_n());
            'CUG.B_CalcSums_l_a':
                Error('ok:%1', WCUG.B_CalcSums_l_a());
            'CUN.B_CalcSums_l_a':
                Error('ok:%1', WCUN.B_CalcSums_l_a());
            'CUG.B_CalcSums_u_n':
                Error('ok:%1', WCUG.B_CalcSums_u_n());
            'CUN.B_CalcSums_u_n':
                Error('ok:%1', WCUN.B_CalcSums_u_n());
            'CUG.B_CalcSums_u_a':
                Error('ok:%1', WCUG.B_CalcSums_u_a());
            'CUN.B_CalcSums_u_a':
                Error('ok:%1', WCUN.B_CalcSums_u_a());
            'CUG.B_FRCalcSum_0_n':
                Error('ok:%1', WCUG.B_FRCalcSum_0_n());
            'CUN.B_FRCalcSum_0_n':
                Error('ok:%1', WCUN.B_FRCalcSum_0_n());
            'CUG.B_FRCalcSum_0_a':
                Error('ok:%1', WCUG.B_FRCalcSum_0_a());
            'CUN.B_FRCalcSum_0_a':
                Error('ok:%1', WCUN.B_FRCalcSum_0_a());
            'CUG.B_FRCalcSum_l_n':
                Error('ok:%1', WCUG.B_FRCalcSum_l_n());
            'CUN.B_FRCalcSum_l_n':
                Error('ok:%1', WCUN.B_FRCalcSum_l_n());
            'CUG.B_FRCalcSum_l_a':
                Error('ok:%1', WCUG.B_FRCalcSum_l_a());
            'CUN.B_FRCalcSum_l_a':
                Error('ok:%1', WCUN.B_FRCalcSum_l_a());
            'CUG.B_FRCalcSum_u_n':
                Error('ok:%1', WCUG.B_FRCalcSum_u_n());
            'CUN.B_FRCalcSum_u_n':
                Error('ok:%1', WCUN.B_FRCalcSum_u_n());
            'CUG.B_FRCalcSum_u_a':
                Error('ok:%1', WCUG.B_FRCalcSum_u_a());
            'CUN.B_FRCalcSum_u_a':
                Error('ok:%1', WCUN.B_FRCalcSum_u_a());
            'CUG.B_CalcFields_0_n':
                Error('ok:%1', WCUG.B_CalcFields_0_n());
            'CUN.B_CalcFields_0_n':
                Error('ok:%1', WCUN.B_CalcFields_0_n());
            'CUG.B_CalcFields_0_a':
                Error('ok:%1', WCUG.B_CalcFields_0_a());
            'CUN.B_CalcFields_0_a':
                Error('ok:%1', WCUN.B_CalcFields_0_a());
            'CUG.B_CalcFields_l_n':
                Error('ok:%1', WCUG.B_CalcFields_l_n());
            'CUN.B_CalcFields_l_n':
                Error('ok:%1', WCUN.B_CalcFields_l_n());
            'CUG.B_CalcFields_l_a':
                Error('ok:%1', WCUG.B_CalcFields_l_a());
            'CUN.B_CalcFields_l_a':
                Error('ok:%1', WCUN.B_CalcFields_l_a());
            'CUG.B_CalcFields_u_n':
                Error('ok:%1', WCUG.B_CalcFields_u_n());
            'CUN.B_CalcFields_u_n':
                Error('ok:%1', WCUN.B_CalcFields_u_n());
            'CUG.B_CalcFields_u_a':
                Error('ok:%1', WCUG.B_CalcFields_u_a());
            'CUN.B_CalcFields_u_a':
                Error('ok:%1', WCUN.B_CalcFields_u_a());
            else
                Error('no call %1', CallName);
        end;
    end;
}
