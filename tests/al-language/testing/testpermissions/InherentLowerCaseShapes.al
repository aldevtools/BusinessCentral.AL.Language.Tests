// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935) and "LT Y19 Row" (91900), record/Y19PermObjects.al;
//   Permissions Mock (131006) from the dependency; own objects LT IR (79266-79297, 79298).
// Probe (al-runner issue 8066): the shapes beside a lower-case InherentPermissions letter. Which object makes the access (codeunit,
//   page, report, table extension, page extension, query), which operation, Record or RecordRef, another company, and a
//   permission set that gives the indirect level next to the letter. A cell id reads kind.object.operation.route.letters,
//   where G is an object with a Permissions property on the tables and N one without; TH and PH extend a table or page that has
//   the property. Each cell seeds the rows, assigns one set, runs one operation inside asserterror that ends with the own error
//   'ok:<result>' and observes the part of the error text that names the access, and the error code.
// Expected values: observed on BC 28.5 and, for the #if BC29PLUS lines, on BC 29.0 (standalone apps).
// 29: the access of a table extension (it declares no Permissions property) is no longer covered by the Permissions property of
//   the table it extends. Each cell with such an extension as the accessing object has its own line under #if BC29PLUS.
// BC versions: 27, 28, 29

codeunit 79298 "LT IR Lower Letter Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: a lower-case letter on a write is allowed when the Permissions property of the codeunit that writes names the table, on Record and RecordRef.
    [Test]
    procedure LowerLetterWrite_CodeunitWithPermissions_Allowed()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('w.CU.G.Insert.Rec.i', 'ok:', 'Dialog');
        Run('w.CU.G.Insert.Ref.i', 'ok:', 'Dialog');
        Run('w.CU.G.Modify.Rec.m', 'ok:', 'Dialog');
        Run('w.CU.G.Modify.Ref.m', 'ok:', 'Dialog');
        Run('w.CU.G.Delete.Rec.d', 'ok:', 'Dialog');
        Run('w.CU.G.Delete.Ref.d', 'ok:', 'Dialog');
        Run('w.CU.G.Rename.Rec.m', 'ok:', 'Dialog');
        Run('w.CU.G.Rename.Ref.m', 'ok:', 'Dialog');
        Run('w.CU.G.ModifyAll.Rec.m', 'ok:', 'Dialog');
        Run('w.CU.G.DeleteAll.Rec.d', 'ok:', 'Dialog');
        Run('w.CU.G.DeleteAll.Ref.d', 'ok:', 'Dialog');
        Run('w.CU.G.Truncate.Rec.d', 'ok:', 'Dialog');
        Run('w.CU.G.Truncate.Ref.d', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: without a Permissions property the same write is denied with Insert, Modify or Delete (no Indirect word); Rename and ModifyAll name Modify, DeleteAll and Truncate name Delete.
    [Test]
    procedure LowerLetterWrite_CodeunitWithoutPermissions_DeniedDirect()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('w.CU.N.Insert.Rec.i', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.CU.N.Insert.Ref.i', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.CU.N.Modify.Rec.m', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.N.Modify.Ref.m', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.N.Delete.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.CU.N.Delete.Ref.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.CU.N.Rename.Rec.m', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.N.Rename.Ref.m', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.N.ModifyAll.Rec.m', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.N.DeleteAll.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.CU.N.DeleteAll.Ref.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.CU.N.Truncate.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.CU.N.Truncate.Ref.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: page and report procedures behave like codeunits; a table or page extension has no Permissions property of its own and uses that of the object it extends; on 29 this no longer holds for the table extension.
    [Test]
    procedure LowerLetterWrite_PageReportAndExtensions()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('w.PG.G.Insert.Rec.i', 'ok:', 'Dialog');
        Run('w.PG.G.Delete.Rec.d', 'ok:', 'Dialog');
        Run('w.PG.N.Insert.Rec.i', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.PG.N.Delete.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.RP.G.Insert.Rec.i', 'ok:', 'Dialog');
        Run('w.RP.G.Delete.Rec.d', 'ok:', 'Dialog');
        Run('w.RP.N.Insert.Rec.i', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.RP.N.Delete.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.TE.N.Insert.Rec.i', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.TE.N.Delete.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.PE.N.Insert.Rec.i', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.PE.N.Delete.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
#if BC29PLUS
        Run('w.TH.G.Insert.Rec.i', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('w.TH.G.Insert.Rec.i', 'ok:', 'Dialog');
#endif
#if BC29PLUS
        Run('w.TH.G.Delete.Rec.d', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
#else
        Run('w.TH.G.Delete.Rec.d', 'ok:', 'Dialog');
#endif
        Run('w.PH.G.Insert.Rec.i', 'ok:', 'Dialog');
        Run('w.PH.G.Delete.Rec.d', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: control: with no attribute the write is denied; the text says Indirect when the writing object has the Permissions property (Rename names Modify, DeleteAll names Delete) and no Indirect word without it, and on 29 also none for the table extension; CalcFields and CalcSums say IndirectRead with and without it.
    [Test]
    procedure NoAttribute_DeniedIndirectWithPermissions()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('w.CU.G.Insert.Rec.', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.CU.G.Insert.Ref.', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('w.CU.G.Modify.Rec.', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.G.Modify.Ref.', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.G.Delete.Rec.', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.CU.G.Delete.Ref.', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
#if BC29PLUS
        Run('w.TH.G.Insert.Rec.', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('w.TH.G.Insert.Rec.', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#endif
#if BC29PLUS
        Run('w.TH.G.Insert.Ref.', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#else
        Run('w.TH.G.Insert.Ref.', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
#endif
#if BC29PLUS
        Run('w.TH.G.Modify.Rec.', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
#else
        Run('w.TH.G.Modify.Rec.', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
#endif
#if BC29PLUS
        Run('w.TH.G.Modify.Ref.', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
#else
        Run('w.TH.G.Modify.Ref.', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
#endif
#if BC29PLUS
        Run('w.TH.G.Delete.Rec.', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
#else
        Run('w.TH.G.Delete.Rec.', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
#endif
#if BC29PLUS
        Run('w.TH.G.Delete.Ref.', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
#else
        Run('w.TH.G.Delete.Ref.', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
#endif
        Run('w.CU.G.CalcFields.Rec.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.G.CalcFields.Ref.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.G.CalcSums.Rec.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.G.CalcSums.Ref.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.N.CalcFields.Rec.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.N.CalcFields.Ref.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.N.CalcSums.Rec.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.N.CalcSums.Ref.', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('w.CU.G.Rename.Rec.', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('w.CU.G.DeleteAll.Rec.', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('w.CU.N.Insert.Rec.', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: a lower-case r allows CalcFields and CalcSums with and without a Permissions property.
    [Test]
    procedure LowerLetterR_CalcFieldsAndCalcSums_NeedNoPermissionsProperty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('w.CU.G.CalcFields.Rec.r', 'ok:10', 'Dialog');
        Run('w.CU.G.CalcFields.Ref.r', 'ok:10', 'Dialog');
        Run('w.CU.G.CalcSums.Rec.r', 'ok:10', 'Dialog');
        Run('w.CU.G.CalcSums.Ref.r', 'ok:10', 'Dialog');
        Run('w.CU.N.CalcFields.Rec.r', 'ok:10', 'Dialog');
        Run('w.CU.N.CalcFields.Ref.r', 'ok:10', 'Dialog');
        Run('w.CU.N.CalcSums.Rec.r', 'ok:10', 'Dialog');
        Run('w.CU.N.CalcSums.Ref.r', 'ok:10', 'Dialog');
        Run('w.PG.N.CalcFields.Rec.r', 'ok:10', 'Dialog');
        Run('w.PG.N.CalcFields.Ref.r', 'ok:10', 'Dialog');
        Run('w.PG.N.CalcSums.Rec.r', 'ok:10', 'Dialog');
        Run('w.PG.N.CalcSums.Ref.r', 'ok:10', 'Dialog');
        Run('w.RP.N.CalcFields.Rec.r', 'ok:10', 'Dialog');
        Run('w.RP.N.CalcFields.Ref.r', 'ok:10', 'Dialog');
        Run('w.RP.N.CalcSums.Rec.r', 'ok:10', 'Dialog');
        Run('w.RP.N.CalcSums.Ref.r', 'ok:10', 'Dialog');
        Run('w.TE.N.CalcFields.Rec.r', 'ok:10', 'Dialog');
        Run('w.TE.N.CalcFields.Ref.r', 'ok:10', 'Dialog');
        Run('w.TE.N.CalcSums.Rec.r', 'ok:10', 'Dialog');
        Run('w.TE.N.CalcSums.Ref.r', 'ok:10', 'Dialog');
        Run('w.PE.N.CalcFields.Rec.r', 'ok:10', 'Dialog');
        Run('w.PE.N.CalcFields.Ref.r', 'ok:10', 'Dialog');
        Run('w.PE.N.CalcSums.Rec.r', 'ok:10', 'Dialog');
        Run('w.PE.N.CalcSums.Ref.r', 'ok:10', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: ReadPermission and WritePermission answer Yes only for a lower-case letter completed by the Permissions property; WritePermission needs i, m and d together.
    [Test]
    procedure LowerLetter_ReadPermissionAndWritePermission()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('w.CU.G.ReadPermission.Rec.r', 'ok:Yes', 'Dialog');
        Run('w.CU.G.ReadPermission.Rec.', 'ok:No', 'Dialog');
        Run('w.CU.G.ReadPermission.Ref.r', 'ok:Yes', 'Dialog');
        Run('w.CU.G.ReadPermission.Ref.', 'ok:No', 'Dialog');
        Run('w.CU.N.ReadPermission.Rec.r', 'ok:No', 'Dialog');
        Run('w.CU.N.ReadPermission.Rec.', 'ok:No', 'Dialog');
        Run('w.CU.N.ReadPermission.Ref.r', 'ok:No', 'Dialog');
        Run('w.CU.N.ReadPermission.Ref.', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Rec.i', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Rec.m', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Rec.d', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Rec.imd', 'ok:Yes', 'Dialog');
        Run('w.CU.G.WritePermission.Rec.', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Ref.i', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Ref.m', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Ref.d', 'ok:No', 'Dialog');
        Run('w.CU.G.WritePermission.Ref.imd', 'ok:Yes', 'Dialog');
        Run('w.CU.G.WritePermission.Ref.', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Rec.i', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Rec.m', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Rec.d', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Rec.imd', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Rec.', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Ref.i', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Ref.m', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Ref.d', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Ref.imd', 'ok:No', 'Dialog');
        Run('w.CU.N.WritePermission.Ref.', 'ok:No', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: with no InherentPermissions anywhere, every read method of code whose Permissions property names the table is denied as IndirectRead (on 29, from the table extension, as Read); a FindFirst on an empty table raises the empty-table error instead.
    [Test]
    procedure NoAttribute_ReadByObjectWithPermissions_IndirectRead()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('r.CU.G.Get.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.Get.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindEq.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindEq.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirst.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirst.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindDash.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindDash.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindSet.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindSet.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.Next.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.Next.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.GetBySystemId.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.GetBySystemId.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirstNoMatch.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirstNoMatch.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirstNoRow.Rec.cur', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.CU.G.FindFirstNoRow.Ref.cur', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.PG.G.Get.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.PG.G.Get.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.PG.G.FindSet.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.PG.G.FindSet.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.RP.G.Get.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.RP.G.Get.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.RP.G.FindSet.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.RP.G.FindSet.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
#if BC29PLUS
        Run('r.TH.G.Get.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('r.TH.G.Get.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
#endif
#if BC29PLUS
        Run('r.TH.G.Get.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('r.TH.G.Get.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
#endif
#if BC29PLUS
        Run('r.TH.G.FindSet.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('r.TH.G.FindSet.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
#endif
#if BC29PLUS
        Run('r.TH.G.FindSet.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
#else
        Run('r.TH.G.FindSet.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
#endif
        Run('r.PH.G.Get.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.PH.G.Get.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.PH.G.FindSet.Rec.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.PH.G.FindSet.Ref.cur', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: control: without the property the same reads are denied as Read, in a codeunit, page, report and extension.
    [Test]
    procedure NoAttribute_ReadByObjectWithoutPermissions_Read()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('r.CU.N.Get.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.Get.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindEq.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindEq.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirst.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirst.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindDash.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindDash.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindSet.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindSet.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.Next.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.Next.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.GetBySystemId.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.GetBySystemId.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirstNoMatch.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirstNoMatch.Ref.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirstNoRow.Rec.cur', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.CU.N.FindFirstNoRow.Ref.cur', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.PG.N.Get.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.RP.N.Get.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.TE.N.Get.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('r.PE.N.Get.Rec.cur', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: after ChangeCompany the denial names the company, as IndirectRead with the Permissions property and as Read without it (on 29 also Read from the table extension).
    [Test]
    procedure NoAttribute_ReadInAnotherCompany_NamesTheCompany()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('r.CU.G.Get.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.Get.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindEq.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindEq.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirst.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirst.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindDash.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindDash.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindSet.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindSet.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.Next.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.Next.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.GetBySystemId.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.GetBySystemId.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirstNoMatch.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirstNoMatch.Ref.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.G.FindFirstNoRow.Rec.oth', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.CU.G.FindFirstNoRow.Ref.oth', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.CU.N.Get.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.Get.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindEq.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindEq.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirst.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirst.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindDash.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindDash.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindSet.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindSet.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.Next.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.Next.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.GetBySystemId.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.GetBySystemId.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirstNoMatch.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirstNoMatch.Ref.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.CU.N.FindFirstNoRow.Rec.oth', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.CU.N.FindFirstNoRow.Ref.oth', 'The LT Y19 Row table is empty.', 'DB:TableIsEmpty');
        Run('r.PG.G.Get.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Run('r.RP.G.Get.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
#if BC29PLUS
        Run('r.TH.G.Get.Rec.oth', 'TableData 91900 LT Y19 Row: Read for company <OTHER>', 'DB:ClientReadDenied');
#else
        Run('r.TH.G.Get.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
#endif
        Run('r.PH.G.Get.Rec.oth', 'TableData 91900 LT Y19 Row: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: without the Permissions property the access is denied with the direct word, whatever a set, an attribute or a table property gives; with it the access runs when a lower-case attribute, a lower-case table property or the indirect level of a set allows it, and is denied with the Indirect word when none does.
    [Test]
    procedure LevelFromSets_NextToLowerLetter_DecidesNothingWithoutPermissions()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('m.G.attr.i.Rec.none', 'ok:', 'Dialog');
        Run('m.G.attr.i.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.attr.i.Rec.none', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('m.N.attr.i.Rec.ind', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('m.G.prop.i.Rec.none', 'ok:', 'Dialog');
        Run('m.G.prop.i.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.prop.i.Rec.none', 'TableData 79266 LT IR Prop I Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('m.N.prop.i.Rec.ind', 'TableData 79266 LT IR Prop I Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('m.G.none.i.Rec.none', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('m.G.none.i.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.none.i.Rec.none', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('m.N.none.i.Rec.ind', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Run('m.G.attr.m.Rec.none', 'ok:', 'Dialog');
        Run('m.G.attr.m.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.attr.m.Rec.none', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('m.N.attr.m.Rec.ind', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('m.G.prop.m.Rec.none', 'ok:', 'Dialog');
        Run('m.G.prop.m.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.prop.m.Rec.none', 'TableData 79267 LT IR Prop M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('m.N.prop.m.Rec.ind', 'TableData 79267 LT IR Prop M Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('m.G.none.m.Rec.none', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('m.G.none.m.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.none.m.Rec.none', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('m.N.none.m.Rec.ind', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Run('m.G.attr.d.Rec.none', 'ok:', 'Dialog');
        Run('m.G.attr.d.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.attr.d.Rec.none', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('m.N.attr.d.Rec.ind', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('m.G.prop.d.Rec.none', 'ok:', 'Dialog');
        Run('m.G.prop.d.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.prop.d.Rec.none', 'TableData 79268 LT IR Prop D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('m.N.prop.d.Rec.ind', 'TableData 79268 LT IR Prop D Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('m.G.none.d.Rec.none', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('m.G.none.d.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.none.d.Rec.none', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('m.N.none.d.Rec.ind', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Run('m.G.attr.r.Rec.none', 'ok:', 'Dialog');
        Run('m.G.attr.r.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.attr.r.Rec.none', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('m.N.attr.r.Rec.ind', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('m.G.prop.r.Rec.none', 'ok:', 'Dialog');
        Run('m.G.prop.r.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.prop.r.Rec.none', 'TableData 79269 LT IR Prop R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('m.N.prop.r.Rec.ind', 'TableData 79269 LT IR Prop R Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('m.G.none.r.Rec.none', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('m.G.none.r.Rec.ind', 'ok:', 'Dialog');
        Run('m.N.none.r.Rec.none', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('m.N.none.r.Rec.ind', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: for a query the Permissions property of the query or of the calling codeunit completes the lower-case r.
    [Test]
    procedure Query_LowerLetterR_EitherPermissionsProperty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Run('q.queryG.callerG.attr', 'ok:Yes', 'Dialog');
        Run('q.queryG.callerG.noattr', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('q.queryG.callerN.attr', 'ok:Yes', 'Dialog');
        Run('q.queryG.callerN.noattr', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('q.queryN.callerG.attr', 'ok:Yes', 'Dialog');
        Run('q.queryN.callerG.noattr', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('q.queryN.callerN.attr', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Run('q.queryN.callerN.noattr', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    local procedure Run(Cell: Text; What: Text; Code: Text)
    var
        Company: Text;
        Sys: Guid;
    begin
        if Cell.EndsWith('.oth') then
            Company := OtherCompany();
        Sys := Seed(Company, Cell.Contains('FindFirstNoRow'));
        Mock.Set(SetOf(Cell));
        asserterror Access(Cell, Company, Sys);
        Observer.Expect(Cell + '|what', What);
        Observer.Expect(Cell + '|code', Code);
        Observe(Cell, Company);
    end;

    // One branch per cell: the call that makes the access, ending with the own error 'ok:<result>' when it was allowed.
    local procedure Access(Cell: Text; Company: Text; Sys: Guid)
    var
        WCUG: Codeunit "LT IR CU G";
        WCUN: Codeunit "LT IR CU N";
        WPGG: Page "LT IR PG G";
        WPGN: Page "LT IR PG N";
        WRPG: Report "LT IR RP G";
        WRPN: Report "LT IR RP N";
        WHost: Record "LT IR Host";
        WHostPage: Page "LT IR Host Page";
        WHostP: Record "LT IR Host P";
        WHostPageP: Page "LT IR Host Page P";
        WMEDG: Codeunit "LT IR MED G";
        WMEDN: Codeunit "LT IR MED N";
        WQCG: Codeunit "LT IR QC G";
        WQCN: Codeunit "LT IR QC N";
    begin
        case Cell of
            'w.CU.G.Insert.Rec.i':
                Error('ok:%1', WCUG.Insert_Rec_i_CUG());
            'w.CU.G.Insert.Ref.i':
                Error('ok:%1', WCUG.Insert_Ref_i_CUG());
            'w.CU.G.Modify.Rec.m':
                Error('ok:%1', WCUG.Modify_Rec_m_CUG());
            'w.CU.G.Modify.Ref.m':
                Error('ok:%1', WCUG.Modify_Ref_m_CUG());
            'w.CU.G.Delete.Rec.d':
                Error('ok:%1', WCUG.Delete_Rec_d_CUG());
            'w.CU.G.Delete.Ref.d':
                Error('ok:%1', WCUG.Delete_Ref_d_CUG());
            'w.CU.G.Rename.Rec.m':
                Error('ok:%1', WCUG.Rename_Rec_m_CUG());
            'w.CU.G.Rename.Ref.m':
                Error('ok:%1', WCUG.Rename_Ref_m_CUG());
            'w.CU.G.ModifyAll.Rec.m':
                Error('ok:%1', WCUG.ModifyAll_Rec_m_CUG());
            'w.CU.G.DeleteAll.Rec.d':
                Error('ok:%1', WCUG.DeleteAll_Rec_d_CUG());
            'w.CU.G.DeleteAll.Ref.d':
                Error('ok:%1', WCUG.DeleteAll_Ref_d_CUG());
            'w.CU.G.Truncate.Rec.d':
                Error('ok:%1', WCUG.Truncate_Rec_d_CUG());
            'w.CU.G.Truncate.Ref.d':
                Error('ok:%1', WCUG.Truncate_Ref_d_CUG());
            'w.CU.N.Insert.Rec.i':
                Error('ok:%1', WCUN.Insert_Rec_i_CUN());
            'w.CU.N.Insert.Ref.i':
                Error('ok:%1', WCUN.Insert_Ref_i_CUN());
            'w.CU.N.Modify.Rec.m':
                Error('ok:%1', WCUN.Modify_Rec_m_CUN());
            'w.CU.N.Modify.Ref.m':
                Error('ok:%1', WCUN.Modify_Ref_m_CUN());
            'w.CU.N.Delete.Rec.d':
                Error('ok:%1', WCUN.Delete_Rec_d_CUN());
            'w.CU.N.Delete.Ref.d':
                Error('ok:%1', WCUN.Delete_Ref_d_CUN());
            'w.CU.N.Rename.Rec.m':
                Error('ok:%1', WCUN.Rename_Rec_m_CUN());
            'w.CU.N.Rename.Ref.m':
                Error('ok:%1', WCUN.Rename_Ref_m_CUN());
            'w.CU.N.ModifyAll.Rec.m':
                Error('ok:%1', WCUN.ModifyAll_Rec_m_CUN());
            'w.CU.N.DeleteAll.Rec.d':
                Error('ok:%1', WCUN.DeleteAll_Rec_d_CUN());
            'w.CU.N.DeleteAll.Ref.d':
                Error('ok:%1', WCUN.DeleteAll_Ref_d_CUN());
            'w.CU.N.Truncate.Rec.d':
                Error('ok:%1', WCUN.Truncate_Rec_d_CUN());
            'w.CU.N.Truncate.Ref.d':
                Error('ok:%1', WCUN.Truncate_Ref_d_CUN());
            'w.PG.G.Insert.Rec.i':
                Error('ok:%1', WPGG.Insert_Rec_i_PGG());
            'w.PG.G.Delete.Rec.d':
                Error('ok:%1', WPGG.Delete_Rec_d_PGG());
            'w.PG.N.Insert.Rec.i':
                Error('ok:%1', WPGN.Insert_Rec_i_PGN());
            'w.PG.N.Delete.Rec.d':
                Error('ok:%1', WPGN.Delete_Rec_d_PGN());
            'w.RP.G.Insert.Rec.i':
                Error('ok:%1', WRPG.Insert_Rec_i_RPG());
            'w.RP.G.Delete.Rec.d':
                Error('ok:%1', WRPG.Delete_Rec_d_RPG());
            'w.RP.N.Insert.Rec.i':
                Error('ok:%1', WRPN.Insert_Rec_i_RPN());
            'w.RP.N.Delete.Rec.d':
                Error('ok:%1', WRPN.Delete_Rec_d_RPN());
            'w.TE.N.Insert.Rec.i':
                Error('ok:%1', WHost.Insert_Rec_i_TEN());
            'w.TE.N.Delete.Rec.d':
                Error('ok:%1', WHost.Delete_Rec_d_TEN());
            'w.PE.N.Insert.Rec.i':
                Error('ok:%1', WHostPage.Insert_Rec_i_PEN());
            'w.PE.N.Delete.Rec.d':
                Error('ok:%1', WHostPage.Delete_Rec_d_PEN());
            'w.TH.G.Insert.Rec.i':
                Error('ok:%1', WHostP.Insert_Rec_i_THG());
            'w.TH.G.Delete.Rec.d':
                Error('ok:%1', WHostP.Delete_Rec_d_THG());
            'w.PH.G.Insert.Rec.i':
                Error('ok:%1', WHostPageP.Insert_Rec_i_PHG());
            'w.PH.G.Delete.Rec.d':
                Error('ok:%1', WHostPageP.Delete_Rec_d_PHG());
            'w.CU.G.Insert.Rec.':
                Error('ok:%1', WCUG.Insert_Rec__CUG());
            'w.CU.G.Insert.Ref.':
                Error('ok:%1', WCUG.Insert_Ref__CUG());
            'w.CU.G.Modify.Rec.':
                Error('ok:%1', WCUG.Modify_Rec__CUG());
            'w.CU.G.Modify.Ref.':
                Error('ok:%1', WCUG.Modify_Ref__CUG());
            'w.CU.G.Delete.Rec.':
                Error('ok:%1', WCUG.Delete_Rec__CUG());
            'w.CU.G.Delete.Ref.':
                Error('ok:%1', WCUG.Delete_Ref__CUG());
            'w.TH.G.Insert.Rec.':
                Error('ok:%1', WHostP.Insert_Rec__THG());
            'w.TH.G.Insert.Ref.':
                Error('ok:%1', WHostP.Insert_Ref__THG());
            'w.TH.G.Modify.Rec.':
                Error('ok:%1', WHostP.Modify_Rec__THG());
            'w.TH.G.Modify.Ref.':
                Error('ok:%1', WHostP.Modify_Ref__THG());
            'w.TH.G.Delete.Rec.':
                Error('ok:%1', WHostP.Delete_Rec__THG());
            'w.TH.G.Delete.Ref.':
                Error('ok:%1', WHostP.Delete_Ref__THG());
            'w.CU.G.CalcFields.Rec.':
                Error('ok:%1', WCUG.CalcFields_Rec__CUG());
            'w.CU.G.CalcFields.Ref.':
                Error('ok:%1', WCUG.CalcFields_Ref__CUG());
            'w.CU.G.CalcSums.Rec.':
                Error('ok:%1', WCUG.CalcSums_Rec__CUG());
            'w.CU.G.CalcSums.Ref.':
                Error('ok:%1', WCUG.CalcSums_Ref__CUG());
            'w.CU.N.CalcFields.Rec.':
                Error('ok:%1', WCUN.CalcFields_Rec__CUN());
            'w.CU.N.CalcFields.Ref.':
                Error('ok:%1', WCUN.CalcFields_Ref__CUN());
            'w.CU.N.CalcSums.Rec.':
                Error('ok:%1', WCUN.CalcSums_Rec__CUN());
            'w.CU.N.CalcSums.Ref.':
                Error('ok:%1', WCUN.CalcSums_Ref__CUN());
            'w.CU.G.Rename.Rec.':
                Error('ok:%1', WCUG.Rename_Rec__CUG());
            'w.CU.G.DeleteAll.Rec.':
                Error('ok:%1', WCUG.DeleteAll_Rec__CUG());
            'w.CU.N.Insert.Rec.':
                Error('ok:%1', WCUN.Insert_Rec__CUN());
            'w.CU.G.CalcFields.Rec.r':
                Error('ok:%1', WCUG.CalcFields_Rec_r_CUG());
            'w.CU.G.CalcFields.Ref.r':
                Error('ok:%1', WCUG.CalcFields_Ref_r_CUG());
            'w.CU.G.CalcSums.Rec.r':
                Error('ok:%1', WCUG.CalcSums_Rec_r_CUG());
            'w.CU.G.CalcSums.Ref.r':
                Error('ok:%1', WCUG.CalcSums_Ref_r_CUG());
            'w.CU.N.CalcFields.Rec.r':
                Error('ok:%1', WCUN.CalcFields_Rec_r_CUN());
            'w.CU.N.CalcFields.Ref.r':
                Error('ok:%1', WCUN.CalcFields_Ref_r_CUN());
            'w.CU.N.CalcSums.Rec.r':
                Error('ok:%1', WCUN.CalcSums_Rec_r_CUN());
            'w.CU.N.CalcSums.Ref.r':
                Error('ok:%1', WCUN.CalcSums_Ref_r_CUN());
            'w.PG.N.CalcFields.Rec.r':
                Error('ok:%1', WPGN.CalcFields_Rec_r_PGN());
            'w.PG.N.CalcFields.Ref.r':
                Error('ok:%1', WPGN.CalcFields_Ref_r_PGN());
            'w.PG.N.CalcSums.Rec.r':
                Error('ok:%1', WPGN.CalcSums_Rec_r_PGN());
            'w.PG.N.CalcSums.Ref.r':
                Error('ok:%1', WPGN.CalcSums_Ref_r_PGN());
            'w.RP.N.CalcFields.Rec.r':
                Error('ok:%1', WRPN.CalcFields_Rec_r_RPN());
            'w.RP.N.CalcFields.Ref.r':
                Error('ok:%1', WRPN.CalcFields_Ref_r_RPN());
            'w.RP.N.CalcSums.Rec.r':
                Error('ok:%1', WRPN.CalcSums_Rec_r_RPN());
            'w.RP.N.CalcSums.Ref.r':
                Error('ok:%1', WRPN.CalcSums_Ref_r_RPN());
            'w.TE.N.CalcFields.Rec.r':
                Error('ok:%1', WHost.CalcFields_Rec_r_TEN());
            'w.TE.N.CalcFields.Ref.r':
                Error('ok:%1', WHost.CalcFields_Ref_r_TEN());
            'w.TE.N.CalcSums.Rec.r':
                Error('ok:%1', WHost.CalcSums_Rec_r_TEN());
            'w.TE.N.CalcSums.Ref.r':
                Error('ok:%1', WHost.CalcSums_Ref_r_TEN());
            'w.PE.N.CalcFields.Rec.r':
                Error('ok:%1', WHostPage.CalcFields_Rec_r_PEN());
            'w.PE.N.CalcFields.Ref.r':
                Error('ok:%1', WHostPage.CalcFields_Ref_r_PEN());
            'w.PE.N.CalcSums.Rec.r':
                Error('ok:%1', WHostPage.CalcSums_Rec_r_PEN());
            'w.PE.N.CalcSums.Ref.r':
                Error('ok:%1', WHostPage.CalcSums_Ref_r_PEN());
            'w.CU.G.ReadPermission.Rec.r':
                Error('ok:%1', WCUG.ReadPermission_Rec_r_CUG());
            'w.CU.G.ReadPermission.Rec.':
                Error('ok:%1', WCUG.ReadPermission_Rec__CUG());
            'w.CU.G.ReadPermission.Ref.r':
                Error('ok:%1', WCUG.ReadPermission_Ref_r_CUG());
            'w.CU.G.ReadPermission.Ref.':
                Error('ok:%1', WCUG.ReadPermission_Ref__CUG());
            'w.CU.N.ReadPermission.Rec.r':
                Error('ok:%1', WCUN.ReadPermission_Rec_r_CUN());
            'w.CU.N.ReadPermission.Rec.':
                Error('ok:%1', WCUN.ReadPermission_Rec__CUN());
            'w.CU.N.ReadPermission.Ref.r':
                Error('ok:%1', WCUN.ReadPermission_Ref_r_CUN());
            'w.CU.N.ReadPermission.Ref.':
                Error('ok:%1', WCUN.ReadPermission_Ref__CUN());
            'w.CU.G.WritePermission.Rec.i':
                Error('ok:%1', WCUG.WritePermission_Rec_i_CUG());
            'w.CU.G.WritePermission.Rec.m':
                Error('ok:%1', WCUG.WritePermission_Rec_m_CUG());
            'w.CU.G.WritePermission.Rec.d':
                Error('ok:%1', WCUG.WritePermission_Rec_d_CUG());
            'w.CU.G.WritePermission.Rec.imd':
                Error('ok:%1', WCUG.WritePermission_Rec_imd_CUG());
            'w.CU.G.WritePermission.Rec.':
                Error('ok:%1', WCUG.WritePermission_Rec__CUG());
            'w.CU.G.WritePermission.Ref.i':
                Error('ok:%1', WCUG.WritePermission_Ref_i_CUG());
            'w.CU.G.WritePermission.Ref.m':
                Error('ok:%1', WCUG.WritePermission_Ref_m_CUG());
            'w.CU.G.WritePermission.Ref.d':
                Error('ok:%1', WCUG.WritePermission_Ref_d_CUG());
            'w.CU.G.WritePermission.Ref.imd':
                Error('ok:%1', WCUG.WritePermission_Ref_imd_CUG());
            'w.CU.G.WritePermission.Ref.':
                Error('ok:%1', WCUG.WritePermission_Ref__CUG());
            'w.CU.N.WritePermission.Rec.i':
                Error('ok:%1', WCUN.WritePermission_Rec_i_CUN());
            'w.CU.N.WritePermission.Rec.m':
                Error('ok:%1', WCUN.WritePermission_Rec_m_CUN());
            'w.CU.N.WritePermission.Rec.d':
                Error('ok:%1', WCUN.WritePermission_Rec_d_CUN());
            'w.CU.N.WritePermission.Rec.imd':
                Error('ok:%1', WCUN.WritePermission_Rec_imd_CUN());
            'w.CU.N.WritePermission.Rec.':
                Error('ok:%1', WCUN.WritePermission_Rec__CUN());
            'w.CU.N.WritePermission.Ref.i':
                Error('ok:%1', WCUN.WritePermission_Ref_i_CUN());
            'w.CU.N.WritePermission.Ref.m':
                Error('ok:%1', WCUN.WritePermission_Ref_m_CUN());
            'w.CU.N.WritePermission.Ref.d':
                Error('ok:%1', WCUN.WritePermission_Ref_d_CUN());
            'w.CU.N.WritePermission.Ref.imd':
                Error('ok:%1', WCUN.WritePermission_Ref_imd_CUN());
            'w.CU.N.WritePermission.Ref.':
                Error('ok:%1', WCUN.WritePermission_Ref__CUN());
            'r.CU.G.Get.Rec.cur':
                Error('ok:%1', WCUG.RGet_Rec_CUG(Company, Sys));
            'r.CU.G.Get.Ref.cur':
                Error('ok:%1', WCUG.RGet_Ref_CUG(Company, Sys));
            'r.CU.G.FindEq.Rec.cur':
                Error('ok:%1', WCUG.RFindEq_Rec_CUG(Company, Sys));
            'r.CU.G.FindEq.Ref.cur':
                Error('ok:%1', WCUG.RFindEq_Ref_CUG(Company, Sys));
            'r.CU.G.FindFirst.Rec.cur':
                Error('ok:%1', WCUG.RFindFirst_Rec_CUG(Company, Sys));
            'r.CU.G.FindFirst.Ref.cur':
                Error('ok:%1', WCUG.RFindFirst_Ref_CUG(Company, Sys));
            'r.CU.G.FindDash.Rec.cur':
                Error('ok:%1', WCUG.RFindDash_Rec_CUG(Company, Sys));
            'r.CU.G.FindDash.Ref.cur':
                Error('ok:%1', WCUG.RFindDash_Ref_CUG(Company, Sys));
            'r.CU.G.FindSet.Rec.cur':
                Error('ok:%1', WCUG.RFindSet_Rec_CUG(Company, Sys));
            'r.CU.G.FindSet.Ref.cur':
                Error('ok:%1', WCUG.RFindSet_Ref_CUG(Company, Sys));
            'r.CU.G.Next.Rec.cur':
                Error('ok:%1', WCUG.RNext_Rec_CUG(Company, Sys));
            'r.CU.G.Next.Ref.cur':
                Error('ok:%1', WCUG.RNext_Ref_CUG(Company, Sys));
            'r.CU.G.GetBySystemId.Rec.cur':
                Error('ok:%1', WCUG.RGetBySystemId_Rec_CUG(Company, Sys));
            'r.CU.G.GetBySystemId.Ref.cur':
                Error('ok:%1', WCUG.RGetBySystemId_Ref_CUG(Company, Sys));
            'r.CU.G.FindFirstNoMatch.Rec.cur':
                Error('ok:%1', WCUG.RFindFirstNoMatch_Rec_CUG(Company, Sys));
            'r.CU.G.FindFirstNoMatch.Ref.cur':
                Error('ok:%1', WCUG.RFindFirstNoMatch_Ref_CUG(Company, Sys));
            'r.CU.G.FindFirstNoRow.Rec.cur':
                Error('ok:%1', WCUG.RFindFirstNoRow_Rec_CUG(Company, Sys));
            'r.CU.G.FindFirstNoRow.Ref.cur':
                Error('ok:%1', WCUG.RFindFirstNoRow_Ref_CUG(Company, Sys));
            'r.PG.G.Get.Rec.cur':
                Error('ok:%1', WPGG.RGet_Rec_PGG(Company, Sys));
            'r.PG.G.Get.Ref.cur':
                Error('ok:%1', WPGG.RGet_Ref_PGG(Company, Sys));
            'r.PG.G.FindSet.Rec.cur':
                Error('ok:%1', WPGG.RFindSet_Rec_PGG(Company, Sys));
            'r.PG.G.FindSet.Ref.cur':
                Error('ok:%1', WPGG.RFindSet_Ref_PGG(Company, Sys));
            'r.RP.G.Get.Rec.cur':
                Error('ok:%1', WRPG.RGet_Rec_RPG(Company, Sys));
            'r.RP.G.Get.Ref.cur':
                Error('ok:%1', WRPG.RGet_Ref_RPG(Company, Sys));
            'r.RP.G.FindSet.Rec.cur':
                Error('ok:%1', WRPG.RFindSet_Rec_RPG(Company, Sys));
            'r.RP.G.FindSet.Ref.cur':
                Error('ok:%1', WRPG.RFindSet_Ref_RPG(Company, Sys));
            'r.TH.G.Get.Rec.cur':
                Error('ok:%1', WHostP.RGet_Rec_THG(Company, Sys));
            'r.TH.G.Get.Ref.cur':
                Error('ok:%1', WHostP.RGet_Ref_THG(Company, Sys));
            'r.TH.G.FindSet.Rec.cur':
                Error('ok:%1', WHostP.RFindSet_Rec_THG(Company, Sys));
            'r.TH.G.FindSet.Ref.cur':
                Error('ok:%1', WHostP.RFindSet_Ref_THG(Company, Sys));
            'r.PH.G.Get.Rec.cur':
                Error('ok:%1', WHostPageP.RGet_Rec_PHG(Company, Sys));
            'r.PH.G.Get.Ref.cur':
                Error('ok:%1', WHostPageP.RGet_Ref_PHG(Company, Sys));
            'r.PH.G.FindSet.Rec.cur':
                Error('ok:%1', WHostPageP.RFindSet_Rec_PHG(Company, Sys));
            'r.PH.G.FindSet.Ref.cur':
                Error('ok:%1', WHostPageP.RFindSet_Ref_PHG(Company, Sys));
            'r.CU.N.Get.Rec.cur':
                Error('ok:%1', WCUN.RGet_Rec_CUN(Company, Sys));
            'r.CU.N.Get.Ref.cur':
                Error('ok:%1', WCUN.RGet_Ref_CUN(Company, Sys));
            'r.CU.N.FindEq.Rec.cur':
                Error('ok:%1', WCUN.RFindEq_Rec_CUN(Company, Sys));
            'r.CU.N.FindEq.Ref.cur':
                Error('ok:%1', WCUN.RFindEq_Ref_CUN(Company, Sys));
            'r.CU.N.FindFirst.Rec.cur':
                Error('ok:%1', WCUN.RFindFirst_Rec_CUN(Company, Sys));
            'r.CU.N.FindFirst.Ref.cur':
                Error('ok:%1', WCUN.RFindFirst_Ref_CUN(Company, Sys));
            'r.CU.N.FindDash.Rec.cur':
                Error('ok:%1', WCUN.RFindDash_Rec_CUN(Company, Sys));
            'r.CU.N.FindDash.Ref.cur':
                Error('ok:%1', WCUN.RFindDash_Ref_CUN(Company, Sys));
            'r.CU.N.FindSet.Rec.cur':
                Error('ok:%1', WCUN.RFindSet_Rec_CUN(Company, Sys));
            'r.CU.N.FindSet.Ref.cur':
                Error('ok:%1', WCUN.RFindSet_Ref_CUN(Company, Sys));
            'r.CU.N.Next.Rec.cur':
                Error('ok:%1', WCUN.RNext_Rec_CUN(Company, Sys));
            'r.CU.N.Next.Ref.cur':
                Error('ok:%1', WCUN.RNext_Ref_CUN(Company, Sys));
            'r.CU.N.GetBySystemId.Rec.cur':
                Error('ok:%1', WCUN.RGetBySystemId_Rec_CUN(Company, Sys));
            'r.CU.N.GetBySystemId.Ref.cur':
                Error('ok:%1', WCUN.RGetBySystemId_Ref_CUN(Company, Sys));
            'r.CU.N.FindFirstNoMatch.Rec.cur':
                Error('ok:%1', WCUN.RFindFirstNoMatch_Rec_CUN(Company, Sys));
            'r.CU.N.FindFirstNoMatch.Ref.cur':
                Error('ok:%1', WCUN.RFindFirstNoMatch_Ref_CUN(Company, Sys));
            'r.CU.N.FindFirstNoRow.Rec.cur':
                Error('ok:%1', WCUN.RFindFirstNoRow_Rec_CUN(Company, Sys));
            'r.CU.N.FindFirstNoRow.Ref.cur':
                Error('ok:%1', WCUN.RFindFirstNoRow_Ref_CUN(Company, Sys));
            'r.PG.N.Get.Rec.cur':
                Error('ok:%1', WPGN.RGet_Rec_PGN(Company, Sys));
            'r.RP.N.Get.Rec.cur':
                Error('ok:%1', WRPN.RGet_Rec_RPN(Company, Sys));
            'r.TE.N.Get.Rec.cur':
                Error('ok:%1', WHost.RGet_Rec_TEN(Company, Sys));
            'r.PE.N.Get.Rec.cur':
                Error('ok:%1', WHostPage.RGet_Rec_PEN(Company, Sys));
            'r.CU.G.Get.Rec.oth':
                Error('ok:%1', WCUG.RGet_Rec_CUG(Company, Sys));
            'r.CU.G.Get.Ref.oth':
                Error('ok:%1', WCUG.RGet_Ref_CUG(Company, Sys));
            'r.CU.G.FindEq.Rec.oth':
                Error('ok:%1', WCUG.RFindEq_Rec_CUG(Company, Sys));
            'r.CU.G.FindEq.Ref.oth':
                Error('ok:%1', WCUG.RFindEq_Ref_CUG(Company, Sys));
            'r.CU.G.FindFirst.Rec.oth':
                Error('ok:%1', WCUG.RFindFirst_Rec_CUG(Company, Sys));
            'r.CU.G.FindFirst.Ref.oth':
                Error('ok:%1', WCUG.RFindFirst_Ref_CUG(Company, Sys));
            'r.CU.G.FindDash.Rec.oth':
                Error('ok:%1', WCUG.RFindDash_Rec_CUG(Company, Sys));
            'r.CU.G.FindDash.Ref.oth':
                Error('ok:%1', WCUG.RFindDash_Ref_CUG(Company, Sys));
            'r.CU.G.FindSet.Rec.oth':
                Error('ok:%1', WCUG.RFindSet_Rec_CUG(Company, Sys));
            'r.CU.G.FindSet.Ref.oth':
                Error('ok:%1', WCUG.RFindSet_Ref_CUG(Company, Sys));
            'r.CU.G.Next.Rec.oth':
                Error('ok:%1', WCUG.RNext_Rec_CUG(Company, Sys));
            'r.CU.G.Next.Ref.oth':
                Error('ok:%1', WCUG.RNext_Ref_CUG(Company, Sys));
            'r.CU.G.GetBySystemId.Rec.oth':
                Error('ok:%1', WCUG.RGetBySystemId_Rec_CUG(Company, Sys));
            'r.CU.G.GetBySystemId.Ref.oth':
                Error('ok:%1', WCUG.RGetBySystemId_Ref_CUG(Company, Sys));
            'r.CU.G.FindFirstNoMatch.Rec.oth':
                Error('ok:%1', WCUG.RFindFirstNoMatch_Rec_CUG(Company, Sys));
            'r.CU.G.FindFirstNoMatch.Ref.oth':
                Error('ok:%1', WCUG.RFindFirstNoMatch_Ref_CUG(Company, Sys));
            'r.CU.G.FindFirstNoRow.Rec.oth':
                Error('ok:%1', WCUG.RFindFirstNoRow_Rec_CUG(Company, Sys));
            'r.CU.G.FindFirstNoRow.Ref.oth':
                Error('ok:%1', WCUG.RFindFirstNoRow_Ref_CUG(Company, Sys));
            'r.CU.N.Get.Rec.oth':
                Error('ok:%1', WCUN.RGet_Rec_CUN(Company, Sys));
            'r.CU.N.Get.Ref.oth':
                Error('ok:%1', WCUN.RGet_Ref_CUN(Company, Sys));
            'r.CU.N.FindEq.Rec.oth':
                Error('ok:%1', WCUN.RFindEq_Rec_CUN(Company, Sys));
            'r.CU.N.FindEq.Ref.oth':
                Error('ok:%1', WCUN.RFindEq_Ref_CUN(Company, Sys));
            'r.CU.N.FindFirst.Rec.oth':
                Error('ok:%1', WCUN.RFindFirst_Rec_CUN(Company, Sys));
            'r.CU.N.FindFirst.Ref.oth':
                Error('ok:%1', WCUN.RFindFirst_Ref_CUN(Company, Sys));
            'r.CU.N.FindDash.Rec.oth':
                Error('ok:%1', WCUN.RFindDash_Rec_CUN(Company, Sys));
            'r.CU.N.FindDash.Ref.oth':
                Error('ok:%1', WCUN.RFindDash_Ref_CUN(Company, Sys));
            'r.CU.N.FindSet.Rec.oth':
                Error('ok:%1', WCUN.RFindSet_Rec_CUN(Company, Sys));
            'r.CU.N.FindSet.Ref.oth':
                Error('ok:%1', WCUN.RFindSet_Ref_CUN(Company, Sys));
            'r.CU.N.Next.Rec.oth':
                Error('ok:%1', WCUN.RNext_Rec_CUN(Company, Sys));
            'r.CU.N.Next.Ref.oth':
                Error('ok:%1', WCUN.RNext_Ref_CUN(Company, Sys));
            'r.CU.N.GetBySystemId.Rec.oth':
                Error('ok:%1', WCUN.RGetBySystemId_Rec_CUN(Company, Sys));
            'r.CU.N.GetBySystemId.Ref.oth':
                Error('ok:%1', WCUN.RGetBySystemId_Ref_CUN(Company, Sys));
            'r.CU.N.FindFirstNoMatch.Rec.oth':
                Error('ok:%1', WCUN.RFindFirstNoMatch_Rec_CUN(Company, Sys));
            'r.CU.N.FindFirstNoMatch.Ref.oth':
                Error('ok:%1', WCUN.RFindFirstNoMatch_Ref_CUN(Company, Sys));
            'r.CU.N.FindFirstNoRow.Rec.oth':
                Error('ok:%1', WCUN.RFindFirstNoRow_Rec_CUN(Company, Sys));
            'r.CU.N.FindFirstNoRow.Ref.oth':
                Error('ok:%1', WCUN.RFindFirstNoRow_Ref_CUN(Company, Sys));
            'r.PG.G.Get.Rec.oth':
                Error('ok:%1', WPGG.RGet_Rec_PGG(Company, Sys));
            'r.RP.G.Get.Rec.oth':
                Error('ok:%1', WRPG.RGet_Rec_RPG(Company, Sys));
            'r.TH.G.Get.Rec.oth':
                Error('ok:%1', WHostP.RGet_Rec_THG(Company, Sys));
            'r.PH.G.Get.Rec.oth':
                Error('ok:%1', WHostPageP.RGet_Rec_PHG(Company, Sys));
            'm.G.attr.i.Rec.none':
                Error('ok:%1', WMEDG.M_attr_i_Rec_G());
            'm.G.attr.i.Rec.ind':
                Error('ok:%1', WMEDG.M_attr_i_Rec_G());
            'm.N.attr.i.Rec.none':
                Error('ok:%1', WMEDN.M_attr_i_Rec_N());
            'm.N.attr.i.Rec.ind':
                Error('ok:%1', WMEDN.M_attr_i_Rec_N());
            'm.G.prop.i.Rec.none':
                Error('ok:%1', WMEDG.M_prop_i_Rec_G());
            'm.G.prop.i.Rec.ind':
                Error('ok:%1', WMEDG.M_prop_i_Rec_G());
            'm.N.prop.i.Rec.none':
                Error('ok:%1', WMEDN.M_prop_i_Rec_N());
            'm.N.prop.i.Rec.ind':
                Error('ok:%1', WMEDN.M_prop_i_Rec_N());
            'm.G.none.i.Rec.none':
                Error('ok:%1', WMEDG.M_none_i_Rec_G());
            'm.G.none.i.Rec.ind':
                Error('ok:%1', WMEDG.M_none_i_Rec_G());
            'm.N.none.i.Rec.none':
                Error('ok:%1', WMEDN.M_none_i_Rec_N());
            'm.N.none.i.Rec.ind':
                Error('ok:%1', WMEDN.M_none_i_Rec_N());
            'm.G.attr.m.Rec.none':
                Error('ok:%1', WMEDG.M_attr_m_Rec_G());
            'm.G.attr.m.Rec.ind':
                Error('ok:%1', WMEDG.M_attr_m_Rec_G());
            'm.N.attr.m.Rec.none':
                Error('ok:%1', WMEDN.M_attr_m_Rec_N());
            'm.N.attr.m.Rec.ind':
                Error('ok:%1', WMEDN.M_attr_m_Rec_N());
            'm.G.prop.m.Rec.none':
                Error('ok:%1', WMEDG.M_prop_m_Rec_G());
            'm.G.prop.m.Rec.ind':
                Error('ok:%1', WMEDG.M_prop_m_Rec_G());
            'm.N.prop.m.Rec.none':
                Error('ok:%1', WMEDN.M_prop_m_Rec_N());
            'm.N.prop.m.Rec.ind':
                Error('ok:%1', WMEDN.M_prop_m_Rec_N());
            'm.G.none.m.Rec.none':
                Error('ok:%1', WMEDG.M_none_m_Rec_G());
            'm.G.none.m.Rec.ind':
                Error('ok:%1', WMEDG.M_none_m_Rec_G());
            'm.N.none.m.Rec.none':
                Error('ok:%1', WMEDN.M_none_m_Rec_N());
            'm.N.none.m.Rec.ind':
                Error('ok:%1', WMEDN.M_none_m_Rec_N());
            'm.G.attr.d.Rec.none':
                Error('ok:%1', WMEDG.M_attr_d_Rec_G());
            'm.G.attr.d.Rec.ind':
                Error('ok:%1', WMEDG.M_attr_d_Rec_G());
            'm.N.attr.d.Rec.none':
                Error('ok:%1', WMEDN.M_attr_d_Rec_N());
            'm.N.attr.d.Rec.ind':
                Error('ok:%1', WMEDN.M_attr_d_Rec_N());
            'm.G.prop.d.Rec.none':
                Error('ok:%1', WMEDG.M_prop_d_Rec_G());
            'm.G.prop.d.Rec.ind':
                Error('ok:%1', WMEDG.M_prop_d_Rec_G());
            'm.N.prop.d.Rec.none':
                Error('ok:%1', WMEDN.M_prop_d_Rec_N());
            'm.N.prop.d.Rec.ind':
                Error('ok:%1', WMEDN.M_prop_d_Rec_N());
            'm.G.none.d.Rec.none':
                Error('ok:%1', WMEDG.M_none_d_Rec_G());
            'm.G.none.d.Rec.ind':
                Error('ok:%1', WMEDG.M_none_d_Rec_G());
            'm.N.none.d.Rec.none':
                Error('ok:%1', WMEDN.M_none_d_Rec_N());
            'm.N.none.d.Rec.ind':
                Error('ok:%1', WMEDN.M_none_d_Rec_N());
            'm.G.attr.r.Rec.none':
                Error('ok:%1', WMEDG.M_attr_r_Rec_G());
            'm.G.attr.r.Rec.ind':
                Error('ok:%1', WMEDG.M_attr_r_Rec_G());
            'm.N.attr.r.Rec.none':
                Error('ok:%1', WMEDN.M_attr_r_Rec_N());
            'm.N.attr.r.Rec.ind':
                Error('ok:%1', WMEDN.M_attr_r_Rec_N());
            'm.G.prop.r.Rec.none':
                Error('ok:%1', WMEDG.M_prop_r_Rec_G());
            'm.G.prop.r.Rec.ind':
                Error('ok:%1', WMEDG.M_prop_r_Rec_G());
            'm.N.prop.r.Rec.none':
                Error('ok:%1', WMEDN.M_prop_r_Rec_N());
            'm.N.prop.r.Rec.ind':
                Error('ok:%1', WMEDN.M_prop_r_Rec_N());
            'm.G.none.r.Rec.none':
                Error('ok:%1', WMEDG.M_none_r_Rec_G());
            'm.G.none.r.Rec.ind':
                Error('ok:%1', WMEDG.M_none_r_Rec_G());
            'm.N.none.r.Rec.none':
                Error('ok:%1', WMEDN.M_none_r_Rec_N());
            'm.N.none.r.Rec.ind':
                Error('ok:%1', WMEDN.M_none_r_Rec_N());
            'q.queryG.callerG.attr':
                Error('ok:%1', WQCG.Q_G_r_G());
            'q.queryG.callerG.noattr':
                Error('ok:%1', WQCG.Q_G_R0_G());
            'q.queryG.callerN.attr':
                Error('ok:%1', WQCN.Q_G_r_N());
            'q.queryG.callerN.noattr':
                Error('ok:%1', WQCN.Q_G_R0_N());
            'q.queryN.callerG.attr':
                Error('ok:%1', WQCG.Q_N_r_G());
            'q.queryN.callerG.noattr':
                Error('ok:%1', WQCG.Q_N_R0_G());
            'q.queryN.callerN.attr':
                Error('ok:%1', WQCN.Q_N_r_N());
            'q.queryN.callerN.noattr':
                Error('ok:%1', WQCN.Q_N_R0_N());
        end;
    end;

    local procedure Initialize() WasStarted: Boolean
    begin
        WasStarted := Helper.StartMock(Mock);
        Mock.ClearAssignments();
        Helper.ClearRecordLinks();
    end;

    local procedure SetOf(Cell: Text): Text
    var
        Parts: List of [Text];
    begin
        Parts := Cell.Split('.');
        if Cell.EndsWith('.ind') then
            exit('LT IR Ind ' + UpperCase(Parts.Get(4)));
        exit('LT IR None');
    end;

    local procedure OtherCompany(): Text
    var
        C: Record Company;
    begin
        C.SetFilter(Name, '<>%1', CompanyName());
        C.FindFirst();
        exit(C.Name);
    end;

    local procedure Seed(Company: Text; NoRow: Boolean) Sys: Guid
    var
        Row: Record "LT Y19 Row";
        PI: Record "LT IR Prop I Row";
        PM: Record "LT IR Prop M Row";
        PD: Record "LT IR Prop D Row";
        PR: Record "LT IR Prop R Row";
        Head: Record "LT IR Head";
    begin
        Mock.ClearAssignments();
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.DeleteAll();
        if not NoRow then begin
            Row.Id := 1;
            Row.Value := 10;
            Row.Insert();
            Sys := Row.SystemId;
        end else
            Sys := CreateGuid();
        PI.DeleteAll();
        PI.Id := 1;
        PI.Insert();
        PM.DeleteAll();
        PM.Id := 1;
        PM.Insert();
        PD.DeleteAll();
        PD.Id := 1;
        PD.Insert();
        PR.DeleteAll();
        PR.Id := 1;
        PR.Insert();
        Head.DeleteAll();
        Head.Id := 1;
        Head.Insert();
    end;

    local procedure Observe(Cell: Text; Company: Text)
    var
        What: Text;
        Code: Text;
        At: Integer;
    begin
        What := GetLastErrorText();
        Code := GetLastErrorCode();
        ClearLastError();
        Mock.ClearAssignments();
        At := StrPos(What, 'TableData ');
        if At > 0 then begin
            What := CopyStr(What, At);
            if Company <> '' then begin
                What := What.Replace(Company, '<OTHER>');
                What := CopyStr(What, 1, StrPos(What, '<OTHER>') + 6);
            end else
                What := CopyStr(What, 1, StrPos(What, ')') - 1);
        end;
        Observer.Observe(Cell + '|what', What);
        Observer.Observe(Cell + '|code', Code);
    end;
}
