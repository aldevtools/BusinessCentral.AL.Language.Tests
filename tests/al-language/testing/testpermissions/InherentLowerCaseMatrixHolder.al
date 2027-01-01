// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935) and "LT Y19 Row" (91900), record/Y19PermObjects.al;
//   Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseMatrixObjects.al.
// Probe (al-runner issue 8066), matrix part A: which object holds the lower-case letter and which object makes the access. A cell id reads a.holder.accessor.operation; "same" means the holder makes the access itself.
//   G = the object has a Permissions property on the tables, N = it does not. Each cell seeds the rows, assigns one set, runs one
//   access inside asserterror that ends with the own error 'ok:<result>', and observes the access the error text names and its code.
// Expected values: observed on BC 28.5 and, for the #if BC29PLUS lines, on BC 29.0 (standalone apps).
// 29: the access of a table extension (it declares no Permissions property) is no longer covered by the Permissions property of
//   the table it extends. Each cell with such an extension as the accessing object has its own line under #if BC29PLUS.
// BC versions: 27, 28, 29

codeunit 93087 "LT IM Matrix Holder"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: the outcomes of the group HolderCodeunit_Insert are the ones listed per cell.
    [Test]
    procedure HolderCodeunit_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.CUG.same.Insert', 'CUG.S_Insert', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUG.CUN.Insert', 'CUG.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.CUN.same.Insert', 'CUN.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.CUN.CUG.Insert', 'CUN.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.PGG.Insert', 'CUN.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.RPG.Insert', 'CUN.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.XPG.Insert', 'CUN.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.TBG.Insert', 'CUN.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.CUN.TEG.Insert', 'CUN.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.CUN.TEG.Insert', 'CUN.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderCodeunit_Get are the ones listed per cell.
    [Test]
    procedure HolderCodeunit_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.CUG.same.Get', 'CUG.S_Get', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUG.CUN.Get', 'CUG.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.CUN.same.Get', 'CUN.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.CUN.CUG.Get', 'CUN.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.PGG.Get', 'CUN.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.RPG.Get', 'CUN.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.XPG.Get', 'CUN.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.CUN.TBG.Get', 'CUN.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.CUN.TEG.Get', 'CUN.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.CUN.TEG.Get', 'CUN.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderCodeunit_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderCodeunit_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.CUG.same.CalcSums', 'CUG.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUG.CUN.CalcSums', 'CUG.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.same.CalcSums', 'CUN.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.CUG.CalcSums', 'CUN.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.PGG.CalcSums', 'CUN.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.RPG.CalcSums', 'CUN.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.XPG.CalcSums', 'CUN.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.TBG.CalcSums', 'CUN.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.TEG.CalcSums', 'CUN.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderCodeunit_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderCodeunit_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.CUG.same.CalcFields', 'CUG.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUG.CUN.CalcFields', 'CUG.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.same.CalcFields', 'CUN.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.CUG.CalcFields', 'CUN.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.PGG.CalcFields', 'CUN.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.RPG.CalcFields', 'CUN.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.XPG.CalcFields', 'CUN.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.TBG.CalcFields', 'CUN.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.CUN.TEG.CalcFields', 'CUN.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTable_Insert are the ones listed per cell.
    [Test]
    procedure HolderTable_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.TBG.same.Insert', 'TBG.S_Insert', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBG.CUN.Insert', 'TBG.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.TBN.same.Insert', 'TBN.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.TBN.CUG.Insert', 'TBN.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.CUN.Insert', 'TBN.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.TBN.PGG.Insert', 'TBN.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.RPG.Insert', 'TBN.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.XPG.Insert', 'TBN.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.TBG.Insert', 'TBN.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.TBN.TEG.Insert', 'TBN.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.TBN.TEG.Insert', 'TBN.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTable_Get are the ones listed per cell.
    [Test]
    procedure HolderTable_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.TBG.same.Get', 'TBG.S_Get', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBG.CUN.Get', 'TBG.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.TBN.same.Get', 'TBN.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.TBN.CUG.Get', 'TBN.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.CUN.Get', 'TBN.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.TBN.PGG.Get', 'TBN.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.RPG.Get', 'TBN.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.XPG.Get', 'TBN.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TBN.TBG.Get', 'TBN.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.TBN.TEG.Get', 'TBN.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.TBN.TEG.Get', 'TBN.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTable_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderTable_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.TBG.same.CalcSums', 'TBG.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBG.CUN.CalcSums', 'TBG.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.same.CalcSums', 'TBN.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.CUG.CalcSums', 'TBN.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.CUN.CalcSums', 'TBN.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.PGG.CalcSums', 'TBN.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.RPG.CalcSums', 'TBN.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.XPG.CalcSums', 'TBN.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.TBG.CalcSums', 'TBN.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.TEG.CalcSums', 'TBN.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTable_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderTable_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.TBG.same.CalcFields', 'TBG.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBG.CUN.CalcFields', 'TBG.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.same.CalcFields', 'TBN.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.CUG.CalcFields', 'TBN.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.CUN.CalcFields', 'TBN.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.PGG.CalcFields', 'TBN.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.RPG.CalcFields', 'TBN.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.XPG.CalcFields', 'TBN.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.TBG.CalcFields', 'TBN.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TBN.TEG.CalcFields', 'TBN.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPage_Insert are the ones listed per cell.
    [Test]
    procedure HolderPage_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PGG.same.Insert', 'PGG.S_Insert', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGG.CUN.Insert', 'PGG.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.PGN.same.Insert', 'PGN.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.PGN.CUG.Insert', 'PGN.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.CUN.Insert', 'PGN.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.PGN.PGG.Insert', 'PGN.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.RPG.Insert', 'PGN.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.XPG.Insert', 'PGN.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.TBG.Insert', 'PGN.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.PGN.TEG.Insert', 'PGN.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.PGN.TEG.Insert', 'PGN.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPage_Get are the ones listed per cell.
    [Test]
    procedure HolderPage_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PGG.same.Get', 'PGG.S_Get', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGG.CUN.Get', 'PGG.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.PGN.same.Get', 'PGN.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.PGN.CUG.Get', 'PGN.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.CUN.Get', 'PGN.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.PGN.PGG.Get', 'PGN.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.RPG.Get', 'PGN.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.XPG.Get', 'PGN.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PGN.TBG.Get', 'PGN.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.PGN.TEG.Get', 'PGN.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.PGN.TEG.Get', 'PGN.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPage_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderPage_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PGG.same.CalcSums', 'PGG.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGG.CUN.CalcSums', 'PGG.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.same.CalcSums', 'PGN.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.CUG.CalcSums', 'PGN.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.CUN.CalcSums', 'PGN.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.PGG.CalcSums', 'PGN.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.RPG.CalcSums', 'PGN.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.XPG.CalcSums', 'PGN.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.TBG.CalcSums', 'PGN.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.TEG.CalcSums', 'PGN.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPage_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderPage_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PGG.same.CalcFields', 'PGG.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGG.CUN.CalcFields', 'PGG.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.same.CalcFields', 'PGN.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.CUG.CalcFields', 'PGN.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.CUN.CalcFields', 'PGN.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.PGG.CalcFields', 'PGN.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.RPG.CalcFields', 'PGN.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.XPG.CalcFields', 'PGN.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.TBG.CalcFields', 'PGN.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PGN.TEG.CalcFields', 'PGN.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderReport_Insert are the ones listed per cell.
    [Test]
    procedure HolderReport_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.RPG.same.Insert', 'RPG.S_Insert', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPG.CUN.Insert', 'RPG.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.RPN.same.Insert', 'RPN.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.RPN.CUG.Insert', 'RPN.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.CUN.Insert', 'RPN.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.RPN.PGG.Insert', 'RPN.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.RPG.Insert', 'RPN.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.XPG.Insert', 'RPN.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.TBG.Insert', 'RPN.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.RPN.TEG.Insert', 'RPN.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.RPN.TEG.Insert', 'RPN.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderReport_Get are the ones listed per cell.
    [Test]
    procedure HolderReport_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.RPG.same.Get', 'RPG.S_Get', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPG.CUN.Get', 'RPG.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.RPN.same.Get', 'RPN.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.RPN.CUG.Get', 'RPN.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.CUN.Get', 'RPN.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.RPN.PGG.Get', 'RPN.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.RPG.Get', 'RPN.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.XPG.Get', 'RPN.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.RPN.TBG.Get', 'RPN.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.RPN.TEG.Get', 'RPN.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.RPN.TEG.Get', 'RPN.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderReport_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderReport_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.RPG.same.CalcSums', 'RPG.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPG.CUN.CalcSums', 'RPG.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.same.CalcSums', 'RPN.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.CUG.CalcSums', 'RPN.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.CUN.CalcSums', 'RPN.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.PGG.CalcSums', 'RPN.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.RPG.CalcSums', 'RPN.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.XPG.CalcSums', 'RPN.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.TBG.CalcSums', 'RPN.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.TEG.CalcSums', 'RPN.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderReport_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderReport_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.RPG.same.CalcFields', 'RPG.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPG.CUN.CalcFields', 'RPG.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.same.CalcFields', 'RPN.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.CUG.CalcFields', 'RPN.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.CUN.CalcFields', 'RPN.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.PGG.CalcFields', 'RPN.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.RPG.CalcFields', 'RPN.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.XPG.CalcFields', 'RPN.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.TBG.CalcFields', 'RPN.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.RPN.TEG.CalcFields', 'RPN.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderXmlPort_Insert are the ones listed per cell.
    [Test]
    procedure HolderXmlPort_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.XPG.same.Insert', 'XPG.S_Insert', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPG.CUN.Insert', 'XPG.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.XPN.same.Insert', 'XPN.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.XPN.CUG.Insert', 'XPN.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.CUN.Insert', 'XPN.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.XPN.PGG.Insert', 'XPN.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.RPG.Insert', 'XPN.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.XPG.Insert', 'XPN.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.TBG.Insert', 'XPN.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.XPN.TEG.Insert', 'XPN.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.XPN.TEG.Insert', 'XPN.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderXmlPort_Get are the ones listed per cell.
    [Test]
    procedure HolderXmlPort_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.XPG.same.Get', 'XPG.S_Get', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPG.CUN.Get', 'XPG.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.XPN.same.Get', 'XPN.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.XPN.CUG.Get', 'XPN.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.CUN.Get', 'XPN.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.XPN.PGG.Get', 'XPN.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.RPG.Get', 'XPN.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.XPG.Get', 'XPN.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.XPN.TBG.Get', 'XPN.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.XPN.TEG.Get', 'XPN.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.XPN.TEG.Get', 'XPN.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderXmlPort_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderXmlPort_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.XPG.same.CalcSums', 'XPG.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPG.CUN.CalcSums', 'XPG.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.same.CalcSums', 'XPN.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.CUG.CalcSums', 'XPN.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.CUN.CalcSums', 'XPN.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.PGG.CalcSums', 'XPN.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.RPG.CalcSums', 'XPN.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.XPG.CalcSums', 'XPN.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.TBG.CalcSums', 'XPN.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.TEG.CalcSums', 'XPN.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderXmlPort_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderXmlPort_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.XPG.same.CalcFields', 'XPG.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPG.CUN.CalcFields', 'XPG.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.same.CalcFields', 'XPN.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.CUG.CalcFields', 'XPN.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.CUN.CalcFields', 'XPN.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.PGG.CalcFields', 'XPN.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.RPG.CalcFields', 'XPN.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.XPG.CalcFields', 'XPN.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.TBG.CalcFields', 'XPN.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.XPN.TEG.CalcFields', 'XPN.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderQuery_Insert are the ones listed per cell.
    [Test]
    procedure HolderQuery_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.QYG.same.Insert', 'QYG.S_Insert', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYG.CUN.Insert', 'QYG.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.QYN.same.Insert', 'QYN.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.QYN.CUG.Insert', 'QYN.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.CUN.Insert', 'QYN.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.QYN.PGG.Insert', 'QYN.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.RPG.Insert', 'QYN.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.XPG.Insert', 'QYN.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.TBG.Insert', 'QYN.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.QYN.TEG.Insert', 'QYN.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.QYN.TEG.Insert', 'QYN.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderQuery_Get are the ones listed per cell.
    [Test]
    procedure HolderQuery_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.QYG.same.Get', 'QYG.S_Get', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYG.CUN.Get', 'QYG.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.QYN.same.Get', 'QYN.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.QYN.CUG.Get', 'QYN.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.CUN.Get', 'QYN.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.QYN.PGG.Get', 'QYN.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.RPG.Get', 'QYN.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.XPG.Get', 'QYN.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.QYN.TBG.Get', 'QYN.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.QYN.TEG.Get', 'QYN.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.QYN.TEG.Get', 'QYN.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderQuery_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderQuery_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.QYG.same.CalcSums', 'QYG.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYG.CUN.CalcSums', 'QYG.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.same.CalcSums', 'QYN.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.CUG.CalcSums', 'QYN.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.CUN.CalcSums', 'QYN.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.PGG.CalcSums', 'QYN.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.RPG.CalcSums', 'QYN.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.XPG.CalcSums', 'QYN.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.TBG.CalcSums', 'QYN.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.TEG.CalcSums', 'QYN.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderQuery_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderQuery_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.QYG.same.CalcFields', 'QYG.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYG.CUN.CalcFields', 'QYG.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.same.CalcFields', 'QYN.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.CUG.CalcFields', 'QYN.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.CUN.CalcFields', 'QYN.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.PGG.CalcFields', 'QYN.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.RPG.CalcFields', 'QYN.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.XPG.CalcFields', 'QYN.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.TBG.CalcFields', 'QYN.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.QYN.TEG.CalcFields', 'QYN.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTableExtension_Insert are the ones listed per cell.
    [Test]
    procedure HolderTableExtension_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
#if BC29PLUS
        Run('a.TEG.same.Insert', 'HoldP.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.TEG.same.Insert', 'HoldP.S_Insert', 'LT IM None', 'ok:', 'Dialog');
#endif
        Run('a.TEG.CUN.Insert', 'HoldP.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.TEN.same.Insert', 'Hold.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.TEN.CUG.Insert', 'Hold.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.CUN.Insert', 'Hold.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.TEN.PGG.Insert', 'Hold.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.RPG.Insert', 'Hold.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.XPG.Insert', 'Hold.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.TBG.Insert', 'Hold.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.TEN.TEG.Insert', 'Hold.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.TEN.TEG.Insert', 'Hold.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTableExtension_Get are the ones listed per cell.
    [Test]
    procedure HolderTableExtension_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
#if BC29PLUS
        Run('a.TEG.same.Get', 'HoldP.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.TEG.same.Get', 'HoldP.S_Get', 'LT IM None', 'ok:', 'Dialog');
#endif
        Run('a.TEG.CUN.Get', 'HoldP.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.TEN.same.Get', 'Hold.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.TEN.CUG.Get', 'Hold.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.CUN.Get', 'Hold.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.TEN.PGG.Get', 'Hold.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.RPG.Get', 'Hold.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.XPG.Get', 'Hold.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.TEN.TBG.Get', 'Hold.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.TEN.TEG.Get', 'Hold.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.TEN.TEG.Get', 'Hold.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTableExtension_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderTableExtension_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.TEG.same.CalcSums', 'HoldP.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEG.CUN.CalcSums', 'HoldP.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.same.CalcSums', 'Hold.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.CUG.CalcSums', 'Hold.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.CUN.CalcSums', 'Hold.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.PGG.CalcSums', 'Hold.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.RPG.CalcSums', 'Hold.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.XPG.CalcSums', 'Hold.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.TBG.CalcSums', 'Hold.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.TEG.CalcSums', 'Hold.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderTableExtension_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderTableExtension_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.TEG.same.CalcFields', 'HoldP.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEG.CUN.CalcFields', 'HoldP.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.same.CalcFields', 'Hold.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.CUG.CalcFields', 'Hold.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.CUN.CalcFields', 'Hold.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.PGG.CalcFields', 'Hold.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.RPG.CalcFields', 'Hold.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.XPG.CalcFields', 'Hold.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.TBG.CalcFields', 'Hold.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.TEN.TEG.CalcFields', 'Hold.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPageExtension_Insert are the ones listed per cell.
    [Test]
    procedure HolderPageExtension_Insert()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PEG.same.Insert', 'HoldPPage.S_Insert', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEG.CUN.Insert', 'HoldPPage.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.PEN.same.Insert', 'HoldPage.S_Insert', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.PEN.CUG.Insert', 'HoldPage.C_Insert_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.CUN.Insert', 'HoldPage.C_Insert_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('a.PEN.PGG.Insert', 'HoldPage.C_Insert_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.RPG.Insert', 'HoldPage.C_Insert_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.XPG.Insert', 'HoldPage.C_Insert_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.TBG.Insert', 'HoldPage.C_Insert_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.PEN.TEG.Insert', 'HoldPage.C_Insert_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('a.PEN.TEG.Insert', 'HoldPage.C_Insert_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPageExtension_Get are the ones listed per cell.
    [Test]
    procedure HolderPageExtension_Get()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PEG.same.Get', 'HoldPPage.S_Get', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEG.CUN.Get', 'HoldPPage.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.PEN.same.Get', 'HoldPage.S_Get', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.PEN.CUG.Get', 'HoldPage.C_Get_CUG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.CUN.Get', 'HoldPage.C_Get_CUN', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('a.PEN.PGG.Get', 'HoldPage.C_Get_PGG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.RPG.Get', 'HoldPage.C_Get_RPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.XPG.Get', 'HoldPage.C_Get_XPG', 'LT IM None', 'ok:', 'Dialog');
        Run('a.PEN.TBG.Get', 'HoldPage.C_Get_TBG', 'LT IM None', 'ok:', 'Dialog');
#if BC29PLUS
        Run('a.PEN.TEG.Get', 'HoldPage.C_Get_TEG', 'LT IM None', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('a.PEN.TEG.Get', 'HoldPage.C_Get_TEG', 'LT IM None', 'ok:', 'Dialog');
#endif
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPageExtension_CalcSums are the ones listed per cell.
    [Test]
    procedure HolderPageExtension_CalcSums()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PEG.same.CalcSums', 'HoldPPage.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEG.CUN.CalcSums', 'HoldPPage.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.same.CalcSums', 'HoldPage.S_CalcSums', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.CUG.CalcSums', 'HoldPage.C_CalcSums_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.CUN.CalcSums', 'HoldPage.C_CalcSums_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.PGG.CalcSums', 'HoldPage.C_CalcSums_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.RPG.CalcSums', 'HoldPage.C_CalcSums_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.XPG.CalcSums', 'HoldPage.C_CalcSums_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.TBG.CalcSums', 'HoldPage.C_CalcSums_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.TEG.CalcSums', 'HoldPage.C_CalcSums_TEG', 'LT IM None', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the group HolderPageExtension_CalcFields are the ones listed per cell.
    [Test]
    procedure HolderPageExtension_CalcFields()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('a.PEG.same.CalcFields', 'HoldPPage.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEG.CUN.CalcFields', 'HoldPPage.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.same.CalcFields', 'HoldPage.S_CalcFields', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.CUG.CalcFields', 'HoldPage.C_CalcFields_CUG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.CUN.CalcFields', 'HoldPage.C_CalcFields_CUN', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.PGG.CalcFields', 'HoldPage.C_CalcFields_PGG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.RPG.CalcFields', 'HoldPage.C_CalcFields_RPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.XPG.CalcFields', 'HoldPage.C_CalcFields_XPG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.TBG.CalcFields', 'HoldPage.C_CalcFields_TBG', 'LT IM None', 'ok:10', 'Dialog');
        Run('a.PEN.TEG.CalcFields', 'HoldPage.C_CalcFields_TEG', 'LT IM None', 'ok:10', 'Dialog');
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
        WHold: Record "LT IM Hold";
        WHoldP: Record "LT IM Hold P";
        WHoldPPage: Page "LT IM Hold P Page";
        WHoldPage: Page "LT IM Hold Page";
        WPGG: Page "LT IM PG G";
        WPGN: Page "LT IM PG N";
        WQYG: Query "LT IM QY G";
        WQYN: Query "LT IM QY N";
        WRPG: Report "LT IM RP G";
        WRPN: Report "LT IM RP N";
        WTBG: Record "LT IM TB G";
        WTBN: Record "LT IM TB N";
        WXPG: XmlPort "LT IM XP G";
        WXPN: XmlPort "LT IM XP N";
    begin
        case CallName of
            'CUG.S_Insert':
                Error('ok:%1', WCUG.S_Insert());
            'CUG.C_Insert_CUN':
                Error('ok:%1', WCUG.C_Insert_CUN());
            'CUN.S_Insert':
                Error('ok:%1', WCUN.S_Insert());
            'CUN.C_Insert_CUG':
                Error('ok:%1', WCUN.C_Insert_CUG());
            'CUN.C_Insert_PGG':
                Error('ok:%1', WCUN.C_Insert_PGG());
            'CUN.C_Insert_RPG':
                Error('ok:%1', WCUN.C_Insert_RPG());
            'CUN.C_Insert_XPG':
                Error('ok:%1', WCUN.C_Insert_XPG());
            'CUN.C_Insert_TBG':
                Error('ok:%1', WCUN.C_Insert_TBG());
            'CUN.C_Insert_TEG':
                Error('ok:%1', WCUN.C_Insert_TEG());
            'CUG.S_Get':
                Error('ok:%1', WCUG.S_Get());
            'CUG.C_Get_CUN':
                Error('ok:%1', WCUG.C_Get_CUN());
            'CUN.S_Get':
                Error('ok:%1', WCUN.S_Get());
            'CUN.C_Get_CUG':
                Error('ok:%1', WCUN.C_Get_CUG());
            'CUN.C_Get_PGG':
                Error('ok:%1', WCUN.C_Get_PGG());
            'CUN.C_Get_RPG':
                Error('ok:%1', WCUN.C_Get_RPG());
            'CUN.C_Get_XPG':
                Error('ok:%1', WCUN.C_Get_XPG());
            'CUN.C_Get_TBG':
                Error('ok:%1', WCUN.C_Get_TBG());
            'CUN.C_Get_TEG':
                Error('ok:%1', WCUN.C_Get_TEG());
            'CUG.S_CalcSums':
                Error('ok:%1', WCUG.S_CalcSums());
            'CUG.C_CalcSums_CUN':
                Error('ok:%1', WCUG.C_CalcSums_CUN());
            'CUN.S_CalcSums':
                Error('ok:%1', WCUN.S_CalcSums());
            'CUN.C_CalcSums_CUG':
                Error('ok:%1', WCUN.C_CalcSums_CUG());
            'CUN.C_CalcSums_PGG':
                Error('ok:%1', WCUN.C_CalcSums_PGG());
            'CUN.C_CalcSums_RPG':
                Error('ok:%1', WCUN.C_CalcSums_RPG());
            'CUN.C_CalcSums_XPG':
                Error('ok:%1', WCUN.C_CalcSums_XPG());
            'CUN.C_CalcSums_TBG':
                Error('ok:%1', WCUN.C_CalcSums_TBG());
            'CUN.C_CalcSums_TEG':
                Error('ok:%1', WCUN.C_CalcSums_TEG());
            'CUG.S_CalcFields':
                Error('ok:%1', WCUG.S_CalcFields());
            'CUG.C_CalcFields_CUN':
                Error('ok:%1', WCUG.C_CalcFields_CUN());
            'CUN.S_CalcFields':
                Error('ok:%1', WCUN.S_CalcFields());
            'CUN.C_CalcFields_CUG':
                Error('ok:%1', WCUN.C_CalcFields_CUG());
            'CUN.C_CalcFields_PGG':
                Error('ok:%1', WCUN.C_CalcFields_PGG());
            'CUN.C_CalcFields_RPG':
                Error('ok:%1', WCUN.C_CalcFields_RPG());
            'CUN.C_CalcFields_XPG':
                Error('ok:%1', WCUN.C_CalcFields_XPG());
            'CUN.C_CalcFields_TBG':
                Error('ok:%1', WCUN.C_CalcFields_TBG());
            'CUN.C_CalcFields_TEG':
                Error('ok:%1', WCUN.C_CalcFields_TEG());
            'TBG.S_Insert':
                Error('ok:%1', WTBG.S_Insert());
            'TBG.C_Insert_CUN':
                Error('ok:%1', WTBG.C_Insert_CUN());
            'TBN.S_Insert':
                Error('ok:%1', WTBN.S_Insert());
            'TBN.C_Insert_CUG':
                Error('ok:%1', WTBN.C_Insert_CUG());
            'TBN.C_Insert_CUN':
                Error('ok:%1', WTBN.C_Insert_CUN());
            'TBN.C_Insert_PGG':
                Error('ok:%1', WTBN.C_Insert_PGG());
            'TBN.C_Insert_RPG':
                Error('ok:%1', WTBN.C_Insert_RPG());
            'TBN.C_Insert_XPG':
                Error('ok:%1', WTBN.C_Insert_XPG());
            'TBN.C_Insert_TBG':
                Error('ok:%1', WTBN.C_Insert_TBG());
            'TBN.C_Insert_TEG':
                Error('ok:%1', WTBN.C_Insert_TEG());
            'TBG.S_Get':
                Error('ok:%1', WTBG.S_Get());
            'TBG.C_Get_CUN':
                Error('ok:%1', WTBG.C_Get_CUN());
            'TBN.S_Get':
                Error('ok:%1', WTBN.S_Get());
            'TBN.C_Get_CUG':
                Error('ok:%1', WTBN.C_Get_CUG());
            'TBN.C_Get_CUN':
                Error('ok:%1', WTBN.C_Get_CUN());
            'TBN.C_Get_PGG':
                Error('ok:%1', WTBN.C_Get_PGG());
            'TBN.C_Get_RPG':
                Error('ok:%1', WTBN.C_Get_RPG());
            'TBN.C_Get_XPG':
                Error('ok:%1', WTBN.C_Get_XPG());
            'TBN.C_Get_TBG':
                Error('ok:%1', WTBN.C_Get_TBG());
            'TBN.C_Get_TEG':
                Error('ok:%1', WTBN.C_Get_TEG());
            'TBG.S_CalcSums':
                Error('ok:%1', WTBG.S_CalcSums());
            'TBG.C_CalcSums_CUN':
                Error('ok:%1', WTBG.C_CalcSums_CUN());
            'TBN.S_CalcSums':
                Error('ok:%1', WTBN.S_CalcSums());
            'TBN.C_CalcSums_CUG':
                Error('ok:%1', WTBN.C_CalcSums_CUG());
            'TBN.C_CalcSums_CUN':
                Error('ok:%1', WTBN.C_CalcSums_CUN());
            'TBN.C_CalcSums_PGG':
                Error('ok:%1', WTBN.C_CalcSums_PGG());
            'TBN.C_CalcSums_RPG':
                Error('ok:%1', WTBN.C_CalcSums_RPG());
            'TBN.C_CalcSums_XPG':
                Error('ok:%1', WTBN.C_CalcSums_XPG());
            'TBN.C_CalcSums_TBG':
                Error('ok:%1', WTBN.C_CalcSums_TBG());
            'TBN.C_CalcSums_TEG':
                Error('ok:%1', WTBN.C_CalcSums_TEG());
            'TBG.S_CalcFields':
                Error('ok:%1', WTBG.S_CalcFields());
            'TBG.C_CalcFields_CUN':
                Error('ok:%1', WTBG.C_CalcFields_CUN());
            'TBN.S_CalcFields':
                Error('ok:%1', WTBN.S_CalcFields());
            'TBN.C_CalcFields_CUG':
                Error('ok:%1', WTBN.C_CalcFields_CUG());
            'TBN.C_CalcFields_CUN':
                Error('ok:%1', WTBN.C_CalcFields_CUN());
            'TBN.C_CalcFields_PGG':
                Error('ok:%1', WTBN.C_CalcFields_PGG());
            'TBN.C_CalcFields_RPG':
                Error('ok:%1', WTBN.C_CalcFields_RPG());
            'TBN.C_CalcFields_XPG':
                Error('ok:%1', WTBN.C_CalcFields_XPG());
            'TBN.C_CalcFields_TBG':
                Error('ok:%1', WTBN.C_CalcFields_TBG());
            'TBN.C_CalcFields_TEG':
                Error('ok:%1', WTBN.C_CalcFields_TEG());
            'PGG.S_Insert':
                Error('ok:%1', WPGG.S_Insert());
            'PGG.C_Insert_CUN':
                Error('ok:%1', WPGG.C_Insert_CUN());
            'PGN.S_Insert':
                Error('ok:%1', WPGN.S_Insert());
            'PGN.C_Insert_CUG':
                Error('ok:%1', WPGN.C_Insert_CUG());
            'PGN.C_Insert_CUN':
                Error('ok:%1', WPGN.C_Insert_CUN());
            'PGN.C_Insert_PGG':
                Error('ok:%1', WPGN.C_Insert_PGG());
            'PGN.C_Insert_RPG':
                Error('ok:%1', WPGN.C_Insert_RPG());
            'PGN.C_Insert_XPG':
                Error('ok:%1', WPGN.C_Insert_XPG());
            'PGN.C_Insert_TBG':
                Error('ok:%1', WPGN.C_Insert_TBG());
            'PGN.C_Insert_TEG':
                Error('ok:%1', WPGN.C_Insert_TEG());
            'PGG.S_Get':
                Error('ok:%1', WPGG.S_Get());
            'PGG.C_Get_CUN':
                Error('ok:%1', WPGG.C_Get_CUN());
            'PGN.S_Get':
                Error('ok:%1', WPGN.S_Get());
            'PGN.C_Get_CUG':
                Error('ok:%1', WPGN.C_Get_CUG());
            'PGN.C_Get_CUN':
                Error('ok:%1', WPGN.C_Get_CUN());
            'PGN.C_Get_PGG':
                Error('ok:%1', WPGN.C_Get_PGG());
            'PGN.C_Get_RPG':
                Error('ok:%1', WPGN.C_Get_RPG());
            'PGN.C_Get_XPG':
                Error('ok:%1', WPGN.C_Get_XPG());
            'PGN.C_Get_TBG':
                Error('ok:%1', WPGN.C_Get_TBG());
            'PGN.C_Get_TEG':
                Error('ok:%1', WPGN.C_Get_TEG());
            'PGG.S_CalcSums':
                Error('ok:%1', WPGG.S_CalcSums());
            'PGG.C_CalcSums_CUN':
                Error('ok:%1', WPGG.C_CalcSums_CUN());
            'PGN.S_CalcSums':
                Error('ok:%1', WPGN.S_CalcSums());
            'PGN.C_CalcSums_CUG':
                Error('ok:%1', WPGN.C_CalcSums_CUG());
            'PGN.C_CalcSums_CUN':
                Error('ok:%1', WPGN.C_CalcSums_CUN());
            'PGN.C_CalcSums_PGG':
                Error('ok:%1', WPGN.C_CalcSums_PGG());
            'PGN.C_CalcSums_RPG':
                Error('ok:%1', WPGN.C_CalcSums_RPG());
            'PGN.C_CalcSums_XPG':
                Error('ok:%1', WPGN.C_CalcSums_XPG());
            'PGN.C_CalcSums_TBG':
                Error('ok:%1', WPGN.C_CalcSums_TBG());
            'PGN.C_CalcSums_TEG':
                Error('ok:%1', WPGN.C_CalcSums_TEG());
            'PGG.S_CalcFields':
                Error('ok:%1', WPGG.S_CalcFields());
            'PGG.C_CalcFields_CUN':
                Error('ok:%1', WPGG.C_CalcFields_CUN());
            'PGN.S_CalcFields':
                Error('ok:%1', WPGN.S_CalcFields());
            'PGN.C_CalcFields_CUG':
                Error('ok:%1', WPGN.C_CalcFields_CUG());
            'PGN.C_CalcFields_CUN':
                Error('ok:%1', WPGN.C_CalcFields_CUN());
            'PGN.C_CalcFields_PGG':
                Error('ok:%1', WPGN.C_CalcFields_PGG());
            'PGN.C_CalcFields_RPG':
                Error('ok:%1', WPGN.C_CalcFields_RPG());
            'PGN.C_CalcFields_XPG':
                Error('ok:%1', WPGN.C_CalcFields_XPG());
            'PGN.C_CalcFields_TBG':
                Error('ok:%1', WPGN.C_CalcFields_TBG());
            'PGN.C_CalcFields_TEG':
                Error('ok:%1', WPGN.C_CalcFields_TEG());
            'RPG.S_Insert':
                Error('ok:%1', WRPG.S_Insert());
            'RPG.C_Insert_CUN':
                Error('ok:%1', WRPG.C_Insert_CUN());
            'RPN.S_Insert':
                Error('ok:%1', WRPN.S_Insert());
            'RPN.C_Insert_CUG':
                Error('ok:%1', WRPN.C_Insert_CUG());
            'RPN.C_Insert_CUN':
                Error('ok:%1', WRPN.C_Insert_CUN());
            'RPN.C_Insert_PGG':
                Error('ok:%1', WRPN.C_Insert_PGG());
            'RPN.C_Insert_RPG':
                Error('ok:%1', WRPN.C_Insert_RPG());
            'RPN.C_Insert_XPG':
                Error('ok:%1', WRPN.C_Insert_XPG());
            'RPN.C_Insert_TBG':
                Error('ok:%1', WRPN.C_Insert_TBG());
            'RPN.C_Insert_TEG':
                Error('ok:%1', WRPN.C_Insert_TEG());
            'RPG.S_Get':
                Error('ok:%1', WRPG.S_Get());
            'RPG.C_Get_CUN':
                Error('ok:%1', WRPG.C_Get_CUN());
            'RPN.S_Get':
                Error('ok:%1', WRPN.S_Get());
            'RPN.C_Get_CUG':
                Error('ok:%1', WRPN.C_Get_CUG());
            'RPN.C_Get_CUN':
                Error('ok:%1', WRPN.C_Get_CUN());
            'RPN.C_Get_PGG':
                Error('ok:%1', WRPN.C_Get_PGG());
            'RPN.C_Get_RPG':
                Error('ok:%1', WRPN.C_Get_RPG());
            'RPN.C_Get_XPG':
                Error('ok:%1', WRPN.C_Get_XPG());
            'RPN.C_Get_TBG':
                Error('ok:%1', WRPN.C_Get_TBG());
            'RPN.C_Get_TEG':
                Error('ok:%1', WRPN.C_Get_TEG());
            'RPG.S_CalcSums':
                Error('ok:%1', WRPG.S_CalcSums());
            'RPG.C_CalcSums_CUN':
                Error('ok:%1', WRPG.C_CalcSums_CUN());
            'RPN.S_CalcSums':
                Error('ok:%1', WRPN.S_CalcSums());
            'RPN.C_CalcSums_CUG':
                Error('ok:%1', WRPN.C_CalcSums_CUG());
            'RPN.C_CalcSums_CUN':
                Error('ok:%1', WRPN.C_CalcSums_CUN());
            'RPN.C_CalcSums_PGG':
                Error('ok:%1', WRPN.C_CalcSums_PGG());
            'RPN.C_CalcSums_RPG':
                Error('ok:%1', WRPN.C_CalcSums_RPG());
            'RPN.C_CalcSums_XPG':
                Error('ok:%1', WRPN.C_CalcSums_XPG());
            'RPN.C_CalcSums_TBG':
                Error('ok:%1', WRPN.C_CalcSums_TBG());
            'RPN.C_CalcSums_TEG':
                Error('ok:%1', WRPN.C_CalcSums_TEG());
            'RPG.S_CalcFields':
                Error('ok:%1', WRPG.S_CalcFields());
            'RPG.C_CalcFields_CUN':
                Error('ok:%1', WRPG.C_CalcFields_CUN());
            'RPN.S_CalcFields':
                Error('ok:%1', WRPN.S_CalcFields());
            'RPN.C_CalcFields_CUG':
                Error('ok:%1', WRPN.C_CalcFields_CUG());
            'RPN.C_CalcFields_CUN':
                Error('ok:%1', WRPN.C_CalcFields_CUN());
            'RPN.C_CalcFields_PGG':
                Error('ok:%1', WRPN.C_CalcFields_PGG());
            'RPN.C_CalcFields_RPG':
                Error('ok:%1', WRPN.C_CalcFields_RPG());
            'RPN.C_CalcFields_XPG':
                Error('ok:%1', WRPN.C_CalcFields_XPG());
            'RPN.C_CalcFields_TBG':
                Error('ok:%1', WRPN.C_CalcFields_TBG());
            'RPN.C_CalcFields_TEG':
                Error('ok:%1', WRPN.C_CalcFields_TEG());
            'XPG.S_Insert':
                Error('ok:%1', WXPG.S_Insert());
            'XPG.C_Insert_CUN':
                Error('ok:%1', WXPG.C_Insert_CUN());
            'XPN.S_Insert':
                Error('ok:%1', WXPN.S_Insert());
            'XPN.C_Insert_CUG':
                Error('ok:%1', WXPN.C_Insert_CUG());
            'XPN.C_Insert_CUN':
                Error('ok:%1', WXPN.C_Insert_CUN());
            'XPN.C_Insert_PGG':
                Error('ok:%1', WXPN.C_Insert_PGG());
            'XPN.C_Insert_RPG':
                Error('ok:%1', WXPN.C_Insert_RPG());
            'XPN.C_Insert_XPG':
                Error('ok:%1', WXPN.C_Insert_XPG());
            'XPN.C_Insert_TBG':
                Error('ok:%1', WXPN.C_Insert_TBG());
            'XPN.C_Insert_TEG':
                Error('ok:%1', WXPN.C_Insert_TEG());
            'XPG.S_Get':
                Error('ok:%1', WXPG.S_Get());
            'XPG.C_Get_CUN':
                Error('ok:%1', WXPG.C_Get_CUN());
            'XPN.S_Get':
                Error('ok:%1', WXPN.S_Get());
            'XPN.C_Get_CUG':
                Error('ok:%1', WXPN.C_Get_CUG());
            'XPN.C_Get_CUN':
                Error('ok:%1', WXPN.C_Get_CUN());
            'XPN.C_Get_PGG':
                Error('ok:%1', WXPN.C_Get_PGG());
            'XPN.C_Get_RPG':
                Error('ok:%1', WXPN.C_Get_RPG());
            'XPN.C_Get_XPG':
                Error('ok:%1', WXPN.C_Get_XPG());
            'XPN.C_Get_TBG':
                Error('ok:%1', WXPN.C_Get_TBG());
            'XPN.C_Get_TEG':
                Error('ok:%1', WXPN.C_Get_TEG());
            'XPG.S_CalcSums':
                Error('ok:%1', WXPG.S_CalcSums());
            'XPG.C_CalcSums_CUN':
                Error('ok:%1', WXPG.C_CalcSums_CUN());
            'XPN.S_CalcSums':
                Error('ok:%1', WXPN.S_CalcSums());
            'XPN.C_CalcSums_CUG':
                Error('ok:%1', WXPN.C_CalcSums_CUG());
            'XPN.C_CalcSums_CUN':
                Error('ok:%1', WXPN.C_CalcSums_CUN());
            'XPN.C_CalcSums_PGG':
                Error('ok:%1', WXPN.C_CalcSums_PGG());
            'XPN.C_CalcSums_RPG':
                Error('ok:%1', WXPN.C_CalcSums_RPG());
            'XPN.C_CalcSums_XPG':
                Error('ok:%1', WXPN.C_CalcSums_XPG());
            'XPN.C_CalcSums_TBG':
                Error('ok:%1', WXPN.C_CalcSums_TBG());
            'XPN.C_CalcSums_TEG':
                Error('ok:%1', WXPN.C_CalcSums_TEG());
            'XPG.S_CalcFields':
                Error('ok:%1', WXPG.S_CalcFields());
            'XPG.C_CalcFields_CUN':
                Error('ok:%1', WXPG.C_CalcFields_CUN());
            'XPN.S_CalcFields':
                Error('ok:%1', WXPN.S_CalcFields());
            'XPN.C_CalcFields_CUG':
                Error('ok:%1', WXPN.C_CalcFields_CUG());
            'XPN.C_CalcFields_CUN':
                Error('ok:%1', WXPN.C_CalcFields_CUN());
            'XPN.C_CalcFields_PGG':
                Error('ok:%1', WXPN.C_CalcFields_PGG());
            'XPN.C_CalcFields_RPG':
                Error('ok:%1', WXPN.C_CalcFields_RPG());
            'XPN.C_CalcFields_XPG':
                Error('ok:%1', WXPN.C_CalcFields_XPG());
            'XPN.C_CalcFields_TBG':
                Error('ok:%1', WXPN.C_CalcFields_TBG());
            'XPN.C_CalcFields_TEG':
                Error('ok:%1', WXPN.C_CalcFields_TEG());
            'QYG.S_Insert':
                Error('ok:%1', WQYG.S_Insert());
            'QYG.C_Insert_CUN':
                Error('ok:%1', WQYG.C_Insert_CUN());
            'QYN.S_Insert':
                Error('ok:%1', WQYN.S_Insert());
            'QYN.C_Insert_CUG':
                Error('ok:%1', WQYN.C_Insert_CUG());
            'QYN.C_Insert_CUN':
                Error('ok:%1', WQYN.C_Insert_CUN());
            'QYN.C_Insert_PGG':
                Error('ok:%1', WQYN.C_Insert_PGG());
            'QYN.C_Insert_RPG':
                Error('ok:%1', WQYN.C_Insert_RPG());
            'QYN.C_Insert_XPG':
                Error('ok:%1', WQYN.C_Insert_XPG());
            'QYN.C_Insert_TBG':
                Error('ok:%1', WQYN.C_Insert_TBG());
            'QYN.C_Insert_TEG':
                Error('ok:%1', WQYN.C_Insert_TEG());
            'QYG.S_Get':
                Error('ok:%1', WQYG.S_Get());
            'QYG.C_Get_CUN':
                Error('ok:%1', WQYG.C_Get_CUN());
            'QYN.S_Get':
                Error('ok:%1', WQYN.S_Get());
            'QYN.C_Get_CUG':
                Error('ok:%1', WQYN.C_Get_CUG());
            'QYN.C_Get_CUN':
                Error('ok:%1', WQYN.C_Get_CUN());
            'QYN.C_Get_PGG':
                Error('ok:%1', WQYN.C_Get_PGG());
            'QYN.C_Get_RPG':
                Error('ok:%1', WQYN.C_Get_RPG());
            'QYN.C_Get_XPG':
                Error('ok:%1', WQYN.C_Get_XPG());
            'QYN.C_Get_TBG':
                Error('ok:%1', WQYN.C_Get_TBG());
            'QYN.C_Get_TEG':
                Error('ok:%1', WQYN.C_Get_TEG());
            'QYG.S_CalcSums':
                Error('ok:%1', WQYG.S_CalcSums());
            'QYG.C_CalcSums_CUN':
                Error('ok:%1', WQYG.C_CalcSums_CUN());
            'QYN.S_CalcSums':
                Error('ok:%1', WQYN.S_CalcSums());
            'QYN.C_CalcSums_CUG':
                Error('ok:%1', WQYN.C_CalcSums_CUG());
            'QYN.C_CalcSums_CUN':
                Error('ok:%1', WQYN.C_CalcSums_CUN());
            'QYN.C_CalcSums_PGG':
                Error('ok:%1', WQYN.C_CalcSums_PGG());
            'QYN.C_CalcSums_RPG':
                Error('ok:%1', WQYN.C_CalcSums_RPG());
            'QYN.C_CalcSums_XPG':
                Error('ok:%1', WQYN.C_CalcSums_XPG());
            'QYN.C_CalcSums_TBG':
                Error('ok:%1', WQYN.C_CalcSums_TBG());
            'QYN.C_CalcSums_TEG':
                Error('ok:%1', WQYN.C_CalcSums_TEG());
            'QYG.S_CalcFields':
                Error('ok:%1', WQYG.S_CalcFields());
            'QYG.C_CalcFields_CUN':
                Error('ok:%1', WQYG.C_CalcFields_CUN());
            'QYN.S_CalcFields':
                Error('ok:%1', WQYN.S_CalcFields());
            'QYN.C_CalcFields_CUG':
                Error('ok:%1', WQYN.C_CalcFields_CUG());
            'QYN.C_CalcFields_CUN':
                Error('ok:%1', WQYN.C_CalcFields_CUN());
            'QYN.C_CalcFields_PGG':
                Error('ok:%1', WQYN.C_CalcFields_PGG());
            'QYN.C_CalcFields_RPG':
                Error('ok:%1', WQYN.C_CalcFields_RPG());
            'QYN.C_CalcFields_XPG':
                Error('ok:%1', WQYN.C_CalcFields_XPG());
            'QYN.C_CalcFields_TBG':
                Error('ok:%1', WQYN.C_CalcFields_TBG());
            'QYN.C_CalcFields_TEG':
                Error('ok:%1', WQYN.C_CalcFields_TEG());
            'HoldP.S_Insert':
                Error('ok:%1', WHoldP.S_Insert());
            'HoldP.C_Insert_CUN':
                Error('ok:%1', WHoldP.C_Insert_CUN());
            'Hold.S_Insert':
                Error('ok:%1', WHold.S_Insert());
            'Hold.C_Insert_CUG':
                Error('ok:%1', WHold.C_Insert_CUG());
            'Hold.C_Insert_CUN':
                Error('ok:%1', WHold.C_Insert_CUN());
            'Hold.C_Insert_PGG':
                Error('ok:%1', WHold.C_Insert_PGG());
            'Hold.C_Insert_RPG':
                Error('ok:%1', WHold.C_Insert_RPG());
            'Hold.C_Insert_XPG':
                Error('ok:%1', WHold.C_Insert_XPG());
            'Hold.C_Insert_TBG':
                Error('ok:%1', WHold.C_Insert_TBG());
            'Hold.C_Insert_TEG':
                Error('ok:%1', WHold.C_Insert_TEG());
            'HoldP.S_Get':
                Error('ok:%1', WHoldP.S_Get());
            'HoldP.C_Get_CUN':
                Error('ok:%1', WHoldP.C_Get_CUN());
            'Hold.S_Get':
                Error('ok:%1', WHold.S_Get());
            'Hold.C_Get_CUG':
                Error('ok:%1', WHold.C_Get_CUG());
            'Hold.C_Get_CUN':
                Error('ok:%1', WHold.C_Get_CUN());
            'Hold.C_Get_PGG':
                Error('ok:%1', WHold.C_Get_PGG());
            'Hold.C_Get_RPG':
                Error('ok:%1', WHold.C_Get_RPG());
            'Hold.C_Get_XPG':
                Error('ok:%1', WHold.C_Get_XPG());
            'Hold.C_Get_TBG':
                Error('ok:%1', WHold.C_Get_TBG());
            'Hold.C_Get_TEG':
                Error('ok:%1', WHold.C_Get_TEG());
            'HoldP.S_CalcSums':
                Error('ok:%1', WHoldP.S_CalcSums());
            'HoldP.C_CalcSums_CUN':
                Error('ok:%1', WHoldP.C_CalcSums_CUN());
            'Hold.S_CalcSums':
                Error('ok:%1', WHold.S_CalcSums());
            'Hold.C_CalcSums_CUG':
                Error('ok:%1', WHold.C_CalcSums_CUG());
            'Hold.C_CalcSums_CUN':
                Error('ok:%1', WHold.C_CalcSums_CUN());
            'Hold.C_CalcSums_PGG':
                Error('ok:%1', WHold.C_CalcSums_PGG());
            'Hold.C_CalcSums_RPG':
                Error('ok:%1', WHold.C_CalcSums_RPG());
            'Hold.C_CalcSums_XPG':
                Error('ok:%1', WHold.C_CalcSums_XPG());
            'Hold.C_CalcSums_TBG':
                Error('ok:%1', WHold.C_CalcSums_TBG());
            'Hold.C_CalcSums_TEG':
                Error('ok:%1', WHold.C_CalcSums_TEG());
            'HoldP.S_CalcFields':
                Error('ok:%1', WHoldP.S_CalcFields());
            'HoldP.C_CalcFields_CUN':
                Error('ok:%1', WHoldP.C_CalcFields_CUN());
            'Hold.S_CalcFields':
                Error('ok:%1', WHold.S_CalcFields());
            'Hold.C_CalcFields_CUG':
                Error('ok:%1', WHold.C_CalcFields_CUG());
            'Hold.C_CalcFields_CUN':
                Error('ok:%1', WHold.C_CalcFields_CUN());
            'Hold.C_CalcFields_PGG':
                Error('ok:%1', WHold.C_CalcFields_PGG());
            'Hold.C_CalcFields_RPG':
                Error('ok:%1', WHold.C_CalcFields_RPG());
            'Hold.C_CalcFields_XPG':
                Error('ok:%1', WHold.C_CalcFields_XPG());
            'Hold.C_CalcFields_TBG':
                Error('ok:%1', WHold.C_CalcFields_TBG());
            'Hold.C_CalcFields_TEG':
                Error('ok:%1', WHold.C_CalcFields_TEG());
            'HoldPPage.S_Insert':
                Error('ok:%1', WHoldPPage.S_Insert());
            'HoldPPage.C_Insert_CUN':
                Error('ok:%1', WHoldPPage.C_Insert_CUN());
            'HoldPage.S_Insert':
                Error('ok:%1', WHoldPage.S_Insert());
            'HoldPage.C_Insert_CUG':
                Error('ok:%1', WHoldPage.C_Insert_CUG());
            'HoldPage.C_Insert_CUN':
                Error('ok:%1', WHoldPage.C_Insert_CUN());
            'HoldPage.C_Insert_PGG':
                Error('ok:%1', WHoldPage.C_Insert_PGG());
            'HoldPage.C_Insert_RPG':
                Error('ok:%1', WHoldPage.C_Insert_RPG());
            'HoldPage.C_Insert_XPG':
                Error('ok:%1', WHoldPage.C_Insert_XPG());
            'HoldPage.C_Insert_TBG':
                Error('ok:%1', WHoldPage.C_Insert_TBG());
            'HoldPage.C_Insert_TEG':
                Error('ok:%1', WHoldPage.C_Insert_TEG());
            'HoldPPage.S_Get':
                Error('ok:%1', WHoldPPage.S_Get());
            'HoldPPage.C_Get_CUN':
                Error('ok:%1', WHoldPPage.C_Get_CUN());
            'HoldPage.S_Get':
                Error('ok:%1', WHoldPage.S_Get());
            'HoldPage.C_Get_CUG':
                Error('ok:%1', WHoldPage.C_Get_CUG());
            'HoldPage.C_Get_CUN':
                Error('ok:%1', WHoldPage.C_Get_CUN());
            'HoldPage.C_Get_PGG':
                Error('ok:%1', WHoldPage.C_Get_PGG());
            'HoldPage.C_Get_RPG':
                Error('ok:%1', WHoldPage.C_Get_RPG());
            'HoldPage.C_Get_XPG':
                Error('ok:%1', WHoldPage.C_Get_XPG());
            'HoldPage.C_Get_TBG':
                Error('ok:%1', WHoldPage.C_Get_TBG());
            'HoldPage.C_Get_TEG':
                Error('ok:%1', WHoldPage.C_Get_TEG());
            'HoldPPage.S_CalcSums':
                Error('ok:%1', WHoldPPage.S_CalcSums());
            'HoldPPage.C_CalcSums_CUN':
                Error('ok:%1', WHoldPPage.C_CalcSums_CUN());
            'HoldPage.S_CalcSums':
                Error('ok:%1', WHoldPage.S_CalcSums());
            'HoldPage.C_CalcSums_CUG':
                Error('ok:%1', WHoldPage.C_CalcSums_CUG());
            'HoldPage.C_CalcSums_CUN':
                Error('ok:%1', WHoldPage.C_CalcSums_CUN());
            'HoldPage.C_CalcSums_PGG':
                Error('ok:%1', WHoldPage.C_CalcSums_PGG());
            'HoldPage.C_CalcSums_RPG':
                Error('ok:%1', WHoldPage.C_CalcSums_RPG());
            'HoldPage.C_CalcSums_XPG':
                Error('ok:%1', WHoldPage.C_CalcSums_XPG());
            'HoldPage.C_CalcSums_TBG':
                Error('ok:%1', WHoldPage.C_CalcSums_TBG());
            'HoldPage.C_CalcSums_TEG':
                Error('ok:%1', WHoldPage.C_CalcSums_TEG());
            'HoldPPage.S_CalcFields':
                Error('ok:%1', WHoldPPage.S_CalcFields());
            'HoldPPage.C_CalcFields_CUN':
                Error('ok:%1', WHoldPPage.C_CalcFields_CUN());
            'HoldPage.S_CalcFields':
                Error('ok:%1', WHoldPage.S_CalcFields());
            'HoldPage.C_CalcFields_CUG':
                Error('ok:%1', WHoldPage.C_CalcFields_CUG());
            'HoldPage.C_CalcFields_CUN':
                Error('ok:%1', WHoldPage.C_CalcFields_CUN());
            'HoldPage.C_CalcFields_PGG':
                Error('ok:%1', WHoldPage.C_CalcFields_PGG());
            'HoldPage.C_CalcFields_RPG':
                Error('ok:%1', WHoldPage.C_CalcFields_RPG());
            'HoldPage.C_CalcFields_XPG':
                Error('ok:%1', WHoldPage.C_CalcFields_XPG());
            'HoldPage.C_CalcFields_TBG':
                Error('ok:%1', WHoldPage.C_CalcFields_TBG());
            'HoldPage.C_CalcFields_TEG':
                Error('ok:%1', WHoldPage.C_CalcFields_TEG());
            else
                Error('no call %1', CallName);
        end;
    end;
}

// The rows the cells start from, the other company, and the part of an error text that names the access.
codeunit 93091 "LT IM Cell Helper"
{
    procedure OtherCompany(): Text
    var
        C: Record Company;
    begin
        C.SetFilter(Name, '<>%1', CompanyName());
        C.FindFirst();
        exit(C.Name);
    end;

    procedure Seed(Company: Text)
    var
        P0: Record "LT Y19 Row";
        P1: Record "LT IM Low I Row";
        P2: Record "LT IM Low M Row";
        P3: Record "LT IM Low D Row";
        P4: Record "LT IM Low R Row";
        P5: Record "LT IM Up I Row";
        P6: Record "LT IM Up M Row";
        P7: Record "LT IM Up D Row";
        P8: Record "LT IM Up R Row";
        H0: Record "LT IM Head 0";
        H1: Record "LT IM Head lr";
        H2: Record "LT IM Head ur";
    begin
        if Company <> '' then
            P0.ChangeCompany(Company);
        P0.DeleteAll();
        P0.Id := 1;
        P0.Value := 10;
        P0.Insert();
        if Company <> '' then
            P1.ChangeCompany(Company);
        P1.DeleteAll();
        P1.Id := 1;
        P1.Value := 10;
        P1.Insert();
        if Company <> '' then
            P2.ChangeCompany(Company);
        P2.DeleteAll();
        P2.Id := 1;
        P2.Value := 10;
        P2.Insert();
        if Company <> '' then
            P3.ChangeCompany(Company);
        P3.DeleteAll();
        P3.Id := 1;
        P3.Value := 10;
        P3.Insert();
        if Company <> '' then
            P4.ChangeCompany(Company);
        P4.DeleteAll();
        P4.Id := 1;
        P4.Value := 10;
        P4.Insert();
        if Company <> '' then
            P5.ChangeCompany(Company);
        P5.DeleteAll();
        P5.Id := 1;
        P5.Value := 10;
        P5.Insert();
        if Company <> '' then
            P6.ChangeCompany(Company);
        P6.DeleteAll();
        P6.Id := 1;
        P6.Value := 10;
        P6.Insert();
        if Company <> '' then
            P7.ChangeCompany(Company);
        P7.DeleteAll();
        P7.Id := 1;
        P7.Value := 10;
        P7.Insert();
        if Company <> '' then
            P8.ChangeCompany(Company);
        P8.DeleteAll();
        P8.Id := 1;
        P8.Value := 10;
        P8.Insert();
        if Company <> '' then
            H0.ChangeCompany(Company);
        H0.DeleteAll();
        H0.Id := 1;
        H0.Insert();
        if Company <> '' then
            H1.ChangeCompany(Company);
        H1.DeleteAll();
        H1.Id := 1;
        H1.Insert();
        if Company <> '' then
            H2.ChangeCompany(Company);
        H2.DeleteAll();
        H2.Id := 1;
        H2.Insert();
    end;

    procedure EmptyRows(Company: Text)
    var
        P0: Record "LT Y19 Row";
        P1: Record "LT IM Low I Row";
        P2: Record "LT IM Low M Row";
        P3: Record "LT IM Low D Row";
        P4: Record "LT IM Low R Row";
        P5: Record "LT IM Up I Row";
        P6: Record "LT IM Up M Row";
        P7: Record "LT IM Up D Row";
        P8: Record "LT IM Up R Row";
        H0: Record "LT IM Head 0";
        H1: Record "LT IM Head lr";
        H2: Record "LT IM Head ur";
    begin
        if Company <> '' then
            P0.ChangeCompany(Company);
        P0.DeleteAll();
        if Company <> '' then
            P1.ChangeCompany(Company);
        P1.DeleteAll();
        if Company <> '' then
            P2.ChangeCompany(Company);
        P2.DeleteAll();
        if Company <> '' then
            P3.ChangeCompany(Company);
        P3.DeleteAll();
        if Company <> '' then
            P4.ChangeCompany(Company);
        P4.DeleteAll();
        if Company <> '' then
            P5.ChangeCompany(Company);
        P5.DeleteAll();
        if Company <> '' then
            P6.ChangeCompany(Company);
        P6.DeleteAll();
        if Company <> '' then
            P7.ChangeCompany(Company);
        P7.DeleteAll();
        if Company <> '' then
            P8.ChangeCompany(Company);
        P8.DeleteAll();
    end;

    procedure ErrorAccess(Company: Text) What: Text
    var
        At: Integer;
    begin
        What := GetLastErrorText();
        At := StrPos(What, 'TableData ');
        if At > 0 then begin
            What := CopyStr(What, At);
            if Company = '' then
                exit(CopyStr(What, 1, StrPos(What, ')') - 1));
            What := What.Replace(Company, '<OTHER>');
            exit(CopyStr(What, 1, StrPos(What, '<OTHER>') + 6));
        end;
        At := StrPos(What, '\');
        if At > 0 then
            What := CopyStr(What, 1, At - 1);
    end;
}
