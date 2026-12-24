// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT Y19 Perm Helper (91935, record/Y19PermObjects.al); Permissions Mock (131006) from the dependency.
// Probe (al-runner issue 8066): a lower-case letter in [InherentPermissions(PermissionObjectType::TableData, T, 'x')] under a set
//   that grants nothing on T. Only upper-case letters are pinned (BiInherentPerms.al, CpPermLeads.al:155-189). Cells: letters
//   i, m, d, r; the attribute on the routine that writes and on its caller (a public procedure that calls a local writer);
//   the codeunit with Permissions = tabledata T = rimd and without it. Microsoft's No. Series ("No. Series - Stateless Impl.",
//   Permissions = tabledata "No. Series Line" = rimd, local GetNextNoInternal with 'm') has the first shape.
// Shape: each case clears the assignment, seeds T with row 1, assigns the set (Permissions Mock.Set: "LT IA None" plus All
//   Objects), runs ONE op inside asserterror that ends with the own error 'LT IA ok', observes text and code, clears it.
// Expected values: observed on BC 27.5, 28.5 and 29.0 (corpus CI run); 27.5 and 28.5 agree.
// Second probe (al-runner issue 8066, the letters m and d and the shapes beside i and r; cells c101 to c510 and c701 to c718, the last eight tests of the
//   codeunit "LT IA Inherent Lower Case"): what the first probe left out. A writer with the attribute on the public procedure that
//   writes, three procedures below it, in another codeunit than the entry; the No. Series shape (a public procedure reads the row, a
//   local procedure with the attribute modifies or deletes it); a Modify or Delete with no read before it; the sets of "LT Y19 ..."
//   (none, R, r, R and M, R and indirect d); a table whose triggers run; Permissions = ri and a Permissions property that names
//   another table; two letters and rimd in lower case; and the InherentPermissions property of a table in lower case, without an
//   attribute. Each cell runs ONE operation under one set inside asserterror that ends with the own error 'LT IL ok' (a cell that
//   raises nothing else reads 'LT IL ok' and the code Dialog) and observes text and code.
//   Third group, cells c701 to c718: the write letters one by one, each write a letter does not name against the one it names, with no read
//   before the write. Values of c101 to c510: BC 27.5, 28.5 and 29.0 agree (corpus CI);
//   c701 to c718: BC 27.5 and 28.5 agree.
// Fixtures used (second probe, besides the ones above): "LT Y19 Row" and the permission sets "LT Y19 None", "LT Y19 R", "LT Y19 Ind R",
//   "LT Y19 R M" and "LT Y19 R Ind D" (record/Y19PermObjects.al).
// BC versions: 27, 28, 29

table 97320 "LT IA Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// A set that grants nothing on "LT IA Row".

permissionset 97322 "LT IA None"
{
    Assignable = true;
    Permissions = tabledata "LT UJ Bg Row" = R;
}

// With Permissions = rimd on the table.
codeunit 97323 "LT IA With Perms"
{
    Permissions = tabledata "LT IA Row" = rimd;

    procedure InsertOnWriter() begin InsertI(5); end;
    procedure ModifyOnWriter() begin ModifyM(); end;
    procedure DeleteOnWriter() begin DeleteD(); end;
    procedure ReadOnWriter() begin ReadR(); end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'i')]
    procedure InsertOnCaller() begin InsertPlain(6); end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'm')]
    procedure ModifyOnCaller() begin ModifyPlain(); end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'i')]
    local procedure InsertI(NewId: Integer)
    var
        Row: Record "LT IA Row";
    begin
        Row.Id := NewId;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'm')]
    local procedure ModifyM()
    var
        Row: Record "LT IA Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'd')]
    local procedure DeleteD()
    var
        Row: Record "LT IA Row";
    begin
        Row.SetRange(Id, 1);
        Row.FindFirst();
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'r')]
    local procedure ReadR()
    var
        Row: Record "LT IA Row";
    begin
        Row.FindFirst();
    end;

    local procedure InsertPlain(NewId: Integer)
    var
        Row: Record "LT IA Row";
    begin
        Row.Id := NewId;
        Row.Insert();
    end;

    local procedure ModifyPlain()
    var
        Row: Record "LT IA Row";
    begin
        Row.Get(1);
        Row.Value := 8;
        Row.Modify();
    end;
}

// The same without a Permissions property.
codeunit 97324 "LT IA No Perms"
{
    procedure InsertOnWriter() begin InsertI(5); end;
    procedure ModifyOnWriter() begin ModifyM(); end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'i')]
    procedure InsertOnCaller() begin InsertPlain(6); end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'i')]
    local procedure InsertI(NewId: Integer)
    var
        Row: Record "LT IA Row";
    begin
        Row.Id := NewId;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IA Row", 'm')]
    local procedure ModifyM()
    var
        Row: Record "LT IA Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    local procedure InsertPlain(NewId: Integer)
    var
        Row: Record "LT IA Row";
    begin
        Row.Id := NewId;
        Row.Insert();
    end;
}

codeunit 97325 "LT IA Inherent Lower Case"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";

    [Test]
    procedure IA_LowerCaseAttribute()
    var
        WasStarted: Boolean;
        Ops: List of [Integer];
        Which: Integer;
    begin
        WasStarted := Helper.StartMock(Mock);
        // 1-4 with Permissions: i, m, d, r on the writer; 5-6 with Permissions: i, m on the caller;
        // 11-12 without Permissions: i, m on the writer; 13 without Permissions: i on the caller.
        Ops.AddRange(1, 2, 3, 4, 5, 6, 11, 12, 13);
        foreach Which in Ops do
            RunCase('op' + Format(Which), Which);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('op1|text', 'LT IA ok');
        Observer.Expect('op1|code', 'Dialog');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 97320 LT IA Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientReadDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 97320 LT IA Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientReadDenied');
        Observer.Expect('op4|text', 'LT IA ok');
        Observer.Expect('op4|code', 'Dialog');
        Observer.Expect('op5|text', 'LT IA ok');
        Observer.Expect('op5|code', 'Dialog');
        Observer.Expect('op6|text', 'Sorry, the current permissions prevented the action. (TableData 97320 LT IA Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('op6|code', 'DB:ClientReadDenied');
        Observer.Expect('op11|text', 'Sorry, the current permissions prevented the action. (TableData 97320 LT IA Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op11|code', 'DB:ClientInsertDenied');
        Observer.Expect('op12|text', 'Sorry, the current permissions prevented the action. (TableData 97320 LT IA Row Read: AL Language Coverage Tests)');
        Observer.Expect('op12|code', 'DB:ClientReadDenied');
        Observer.Expect('op13|text', 'Sorry, the current permissions prevented the action. (TableData 97320 LT IA Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op13|code', 'DB:ClientInsertDenied');
        Observer.Verify();
    end;



    local procedure RunCase(Name: Text; Which: Integer)
    var
        Row: Record "LT IA Row";
    begin
        Mock.ClearAssignments();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Value := 10;
        Row.Insert();
        Mock.Set('LT IA None');
        asserterror Op(Which);
        Observer.ObserveError(Name);
        Mock.ClearAssignments();
    end;

    local procedure Op(Which: Integer)
    var
        WithPerms: Codeunit "LT IA With Perms";
        NoPerms: Codeunit "LT IA No Perms";
    begin
        case Which of
            1:
                WithPerms.InsertOnWriter();
            2:
                WithPerms.ModifyOnWriter();
            3:
                WithPerms.DeleteOnWriter();
            4:
                WithPerms.ReadOnWriter();
            5:
                WithPerms.InsertOnCaller();
            6:
                WithPerms.ModifyOnCaller();
            11:
                NoPerms.InsertOnWriter();
            12:
                NoPerms.ModifyOnWriter();
            13:
                NoPerms.InsertOnCaller();
        end;
        Error('LT IA ok');
    end;

    [Test]
    procedure InherentPermissions_LowerCaseInsert_WriterShapes()
    // CLAIM: a lower-case i in the attribute gives the indirect insert level wherever the attribute stands on the call stack (the public writer, a
    // procedure two calls below, the entry of a chain of two codeunits), whatever the set gives; it is denied when the Permissions property of the code that
    // runs the insert does not name the table or stands only on the caller (c101 to c110).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c101', 'LT Y19 None', 101);
        RunCell('c102', 'LT Y19 None', 102);
        RunCell('c103', 'LT Y19 None', 103);
        RunCell('c104', 'LT Y19 None', 104);
        RunCell('c105', 'LT Y19 None', 105);
        RunCell('c106', 'LT Y19 None', 106);
        RunCell('c107', 'LT Y19 None', 107);
        RunCell('c108', 'LT Y19 R', 101);
        RunCell('c109', 'LT Y19 Ind R', 101);
        RunCell('c110', 'LT Y19 None', 108);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c101|what', 'LT IL ok');
        Observer.Expect('c101|code', 'Dialog');
        Observer.Expect('c102|what', 'LT IL ok');
        Observer.Expect('c102|code', 'Dialog');
        Observer.Expect('c103|what', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests');
        Observer.Expect('c103|code', 'DB:ClientInsertDenied');
        Observer.Expect('c104|what', 'LT IL ok');
        Observer.Expect('c104|code', 'Dialog');
        Observer.Expect('c105|what', 'LT IL ok');
        Observer.Expect('c105|code', 'Dialog');
        Observer.Expect('c106|what', 'LT IL ok');
        Observer.Expect('c106|code', 'Dialog');
        Observer.Expect('c107|what', 'TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests');
        Observer.Expect('c107|code', 'DB:ClientInsertDenied');
        Observer.Expect('c108|what', 'LT IL ok');
        Observer.Expect('c108|code', 'Dialog');
        Observer.Expect('c109|what', 'LT IL ok');
        Observer.Expect('c109|code', 'Dialog');
        Observer.Expect('c110|what', 'LT IL ok');
        Observer.Expect('c110|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure InherentPermissions_LowerCaseModify_SetsAndShapes()
    // CLAIM: a lower-case m gives the indirect modify level, not a read: a Modify after a Get or Find is denied with IndirectRead under a set that gives
    // nothing on the table, and succeeds under R, r and R with M; a Modify with no read before it succeeds (c201 to c209).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c201', 'LT Y19 R', 201);
        RunCell('c202', 'LT Y19 None', 201);
        RunCell('c203', 'LT Y19 Ind R', 201);
        RunCell('c204', 'LT Y19 None', 202);
        RunCell('c205', 'LT Y19 R', 202);
        RunCell('c206', 'LT Y19 R', 203);
        RunCell('c207', 'LT Y19 None', 203);
        RunCell('c208', 'LT Y19 Ind R', 203);
        RunCell('c209', 'LT Y19 R M', 203);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c201|what', 'LT IL ok');
        Observer.Expect('c201|code', 'Dialog');
        Observer.Expect('c202|what', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c202|code', 'DB:ClientReadDenied');
        Observer.Expect('c203|what', 'LT IL ok');
        Observer.Expect('c203|code', 'Dialog');
        Observer.Expect('c204|what', 'LT IL ok');
        Observer.Expect('c204|code', 'Dialog');
        Observer.Expect('c205|what', 'LT IL ok');
        Observer.Expect('c205|code', 'Dialog');
        Observer.Expect('c206|what', 'LT IL ok');
        Observer.Expect('c206|code', 'Dialog');
        Observer.Expect('c207|what', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c207|code', 'DB:ClientReadDenied');
        Observer.Expect('c208|what', 'LT IL ok');
        Observer.Expect('c208|code', 'Dialog');
        Observer.Expect('c209|what', 'LT IL ok');
        Observer.Expect('c209|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure InherentPermissions_LowerCaseModify_ChainsTriggersAndProperties()
    // CLAIM: the m shapes hold in a chain of two codeunits, with a table whose triggers run and with the letters rm; the Permissions property of the code
    // that runs the Modify decides: none, or ri (insert only), is denied with the Modify text, and the property of the caller does not count (c210 to c217).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c210', 'LT IL Trig R', 204);
        RunCell('c211', 'LT Y19 None', 205);
        RunCell('c212', 'LT Y19 R', 206);
        RunCell('c213', 'LT Y19 None', 206);
        RunCell('c214', 'LT Y19 Ind R', 206);
        RunCell('c215', 'LT Y19 R', 207);
        RunCell('c216', 'LT Y19 R', 208);
        RunCell('c217', 'LT Y19 R', 209);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c210|what', 'LT IL ok');
        Observer.Expect('c210|code', 'Dialog');
        Observer.Expect('c211|what', 'LT IL ok');
        Observer.Expect('c211|code', 'Dialog');
        Observer.Expect('c212|what', 'LT IL ok');
        Observer.Expect('c212|code', 'Dialog');
        Observer.Expect('c213|what', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c213|code', 'DB:ClientReadDenied');
        Observer.Expect('c214|what', 'LT IL ok');
        Observer.Expect('c214|code', 'Dialog');
        Observer.Expect('c215|what', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests');
        Observer.Expect('c215|code', 'DB:ClientModifyDenied');
        Observer.Expect('c216|what', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests');
        Observer.Expect('c216|code', 'DB:ClientModifyDenied');
        Observer.Expect('c217|what', 'TableData 91900 LT Y19 Row Modify: AL Language Coverage Tests');
        Observer.Expect('c217|code', 'DB:ClientModifyDenied');
        Observer.Verify();
    end;

    [Test]
    procedure InherentPermissions_LowerCaseModify_UpdLockAndPassedRecord()
    // CLAIM: ReadIsolation(UpdLock) before the read changes nothing (R allows the Modify, no grant gives IndirectRead), and an entry without a Permissions
    // property that reads and hands the record to an implementation with rimd and m on its public procedure succeeds under R (c218 to c220).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c218', 'LT Y19 R', 210);
        RunCell('c219', 'LT Y19 None', 210);
        RunCell('c220', 'LT Y19 R', 211);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c218|what', 'LT IL ok');
        Observer.Expect('c218|code', 'Dialog');
        Observer.Expect('c219|what', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c219|code', 'DB:ClientReadDenied');
        Observer.Expect('c220|what', 'LT IL ok');
        Observer.Expect('c220|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure InherentPermissions_LowerCaseDelete_SetsAndShapes()
    // CLAIM: a lower-case d gives the indirect delete level, not a read: a Delete after a Get or Find is denied with IndirectRead under a set that gives nothing on the
    // table, and succeeds when the set allows the read; a Delete with no read before it succeeds; Permissions = ri does not allow it (c301 to c310).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c301', 'LT Y19 R', 301);
        RunCell('c302', 'LT Y19 None', 301);
        RunCell('c303', 'LT Y19 None', 302);
        RunCell('c304', 'LT Y19 R', 302);
        RunCell('c305', 'LT Y19 R', 303);
        RunCell('c306', 'LT Y19 None', 303);
        RunCell('c307', 'LT Y19 R', 304);
        RunCell('c308', 'LT Y19 R Ind D', 303);
        RunCell('c309', 'LT IL Trig R', 305);
        RunCell('c310', 'LT Y19 R', 306);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c301|what', 'LT IL ok');
        Observer.Expect('c301|code', 'Dialog');
        Observer.Expect('c302|what', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c302|code', 'DB:ClientReadDenied');
        Observer.Expect('c303|what', 'LT IL ok');
        Observer.Expect('c303|code', 'Dialog');
        Observer.Expect('c304|what', 'LT IL ok');
        Observer.Expect('c304|code', 'Dialog');
        Observer.Expect('c305|what', 'LT IL ok');
        Observer.Expect('c305|code', 'Dialog');
        Observer.Expect('c306|what', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c306|code', 'DB:ClientReadDenied');
        Observer.Expect('c307|what', 'LT IL ok');
        Observer.Expect('c307|code', 'Dialog');
        Observer.Expect('c308|what', 'LT IL ok');
        Observer.Expect('c308|code', 'Dialog');
        Observer.Expect('c309|what', 'LT IL ok');
        Observer.Expect('c309|code', 'Dialog');
        Observer.Expect('c310|what', 'TableData 91900 LT Y19 Row Delete: AL Language Coverage Tests');
        Observer.Expect('c310|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure InherentPermissions_LowerCaseRead_AndLetterCombinations()
    // CLAIM: a lower-case r gives the indirect read level, and only for code with a Permissions property naming the table; rimd gives every level; im covers
    // Insert but not the read before a Modify, and rm covers both (c401 to c409).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c401', 'LT Y19 None', 401);
        RunCell('c402', 'LT Y19 None', 402);
        RunCell('c403', 'LT Y19 None', 403);
        RunCell('c404', 'LT Y19 R', 404);
        RunCell('c405', 'LT Y19 None', 404);
        RunCell('c406', 'LT Y19 R', 405);
        RunCell('c407', 'LT Y19 None', 406);
        RunCell('c408', 'LT Y19 None', 407);
        RunCell('c409', 'LT Y19 None', 408);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c401|what', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests');
        Observer.Expect('c401|code', 'DB:ClientReadDenied');
        Observer.Expect('c402|what', 'TableData 91900 LT Y19 Row Read: AL Language Coverage Tests');
        Observer.Expect('c402|code', 'DB:ClientReadDenied');
        Observer.Expect('c403|what', 'LT IL ok');
        Observer.Expect('c403|code', 'Dialog');
        Observer.Expect('c404|what', 'LT IL ok');
        Observer.Expect('c404|code', 'Dialog');
        Observer.Expect('c405|what', 'LT IL ok');
        Observer.Expect('c405|code', 'Dialog');
        Observer.Expect('c406|what', 'LT IL ok');
        Observer.Expect('c406|code', 'Dialog');
        Observer.Expect('c407|what', 'LT IL ok');
        Observer.Expect('c407|code', 'Dialog');
        Observer.Expect('c408|what', 'TableData 91900 LT Y19 Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c408|code', 'DB:ClientReadDenied');
        Observer.Expect('c409|what', 'LT IL ok');
        Observer.Expect('c409|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure InherentPermissions_TableProperty_LowerCase()
    // CLAIM: the InherentPermissions property of a table in lower case works like the attribute: rimd covers insert, modify, delete and read of code whose
    // Permissions property names the table (c501 to c504), m alone covers the Modify and not the read before it (c507 to c509), and code without that
    // property, even the test method itself under R, is denied (c505, c506, c510).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c501', 'LT Y19 None', 501);
        RunCell('c502', 'LT Y19 None', 502);
        RunCell('c503', 'LT Y19 None', 503);
        RunCell('c504', 'LT Y19 None', 504);
        RunCell('c505', 'LT Y19 None', 505);
        RunCell('c506', 'LT Y19 None', 506);
        RunCell('c507', 'LT Y19 None', 507);
        RunCell('c508', 'LT IL Prop R', 507);
        RunCell('c509', 'LT Y19 None', 508);
        RunCell('c510', 'LT IL Prop R', 509);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c501|what', 'LT IL ok');
        Observer.Expect('c501|code', 'Dialog');
        Observer.Expect('c502|what', 'LT IL ok');
        Observer.Expect('c502|code', 'Dialog');
        Observer.Expect('c503|what', 'LT IL ok');
        Observer.Expect('c503|code', 'Dialog');
        Observer.Expect('c504|what', 'LT IL ok');
        Observer.Expect('c504|code', 'Dialog');
        Observer.Expect('c505|what', 'TableData 85381 LT IL Prop Row Insert: AL Language Coverage Tests');
        Observer.Expect('c505|code', 'DB:ClientInsertDenied');
        Observer.Expect('c506|what', 'TableData 85381 LT IL Prop Row Insert: AL Language Coverage Tests');
        Observer.Expect('c506|code', 'DB:ClientInsertDenied');
        Observer.Expect('c507|what', 'TableData 85382 LT IL Prop M Row IndirectRead: AL Language Coverage Tests');
        Observer.Expect('c507|code', 'DB:ClientReadDenied');
        Observer.Expect('c508|what', 'LT IL ok');
        Observer.Expect('c508|code', 'Dialog');
        Observer.Expect('c509|what', 'LT IL ok');
        Observer.Expect('c509|code', 'Dialog');
        Observer.Expect('c510|what', 'TableData 85381 LT IL Prop Row Modify: AL Language Coverage Tests');
        Observer.Expect('c510|code', 'DB:ClientModifyDenied');
        Observer.Verify();
    end;

    [Test]
    procedure InherentPermissions_LowerCaseLetter_CoversOnlyTheNamedWrite()
    // CLAIM: a lower-case write letter covers only the write it names, whether it stands in the attribute or in the table property. With
    // Permissions = rimd on the writer, a set that gives nothing on the table and no read before the write, the two other writes are denied with
    // the indirect text of that write (c701 to c712); the named write succeeds in the same place (c713 to c718).
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        RunCell('c701', 'LT Y19 None', 701);
        RunCell('c702', 'LT Y19 None', 702);
        RunCell('c703', 'LT Y19 None', 703);
        RunCell('c704', 'LT Y19 None', 704);
        RunCell('c705', 'LT Y19 None', 705);
        RunCell('c706', 'LT Y19 None', 706);
        RunCell('c707', 'LT Y19 None', 707);
        RunCell('c708', 'LT Y19 None', 708);
        RunCell('c709', 'LT Y19 None', 709);
        RunCell('c710', 'LT Y19 None', 710);
        RunCell('c711', 'LT Y19 None', 711);
        RunCell('c712', 'LT Y19 None', 712);
        RunCell('c713', 'LT Y19 None', 713);
        RunCell('c714', 'LT Y19 None', 714);
        RunCell('c715', 'LT Y19 None', 715);
        RunCell('c716', 'LT Y19 None', 716);
        RunCell('c717', 'LT Y19 None', 717);
        RunCell('c718', 'LT Y19 None', 718);
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('c701|what', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests');
        Observer.Expect('c701|code', 'DB:ClientModifyDenied');
        Observer.Expect('c702|what', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests');
        Observer.Expect('c702|code', 'DB:ClientDeleteDenied');
        Observer.Expect('c703|what', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests');
        Observer.Expect('c703|code', 'DB:ClientInsertDenied');
        Observer.Expect('c704|what', 'TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests');
        Observer.Expect('c704|code', 'DB:ClientDeleteDenied');
        Observer.Expect('c705|what', 'TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests');
        Observer.Expect('c705|code', 'DB:ClientInsertDenied');
        Observer.Expect('c706|what', 'TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests');
        Observer.Expect('c706|code', 'DB:ClientModifyDenied');
        Observer.Expect('c707|what', 'TableData 85393 LT IL Prop I Row IndirectModify: AL Language Coverage Tests');
        Observer.Expect('c707|code', 'DB:ClientModifyDenied');
        Observer.Expect('c708|what', 'TableData 85393 LT IL Prop I Row IndirectDelete: AL Language Coverage Tests');
        Observer.Expect('c708|code', 'DB:ClientDeleteDenied');
        Observer.Expect('c709|what', 'TableData 85382 LT IL Prop M Row IndirectInsert: AL Language Coverage Tests');
        Observer.Expect('c709|code', 'DB:ClientInsertDenied');
        Observer.Expect('c710|what', 'TableData 85382 LT IL Prop M Row IndirectDelete: AL Language Coverage Tests');
        Observer.Expect('c710|code', 'DB:ClientDeleteDenied');
        Observer.Expect('c711|what', 'TableData 85394 LT IL Prop D Row IndirectInsert: AL Language Coverage Tests');
        Observer.Expect('c711|code', 'DB:ClientInsertDenied');
        Observer.Expect('c712|what', 'TableData 85394 LT IL Prop D Row IndirectModify: AL Language Coverage Tests');
        Observer.Expect('c712|code', 'DB:ClientModifyDenied');
        Observer.Expect('c713|what', 'LT IL ok');
        Observer.Expect('c713|code', 'Dialog');
        Observer.Expect('c714|what', 'LT IL ok');
        Observer.Expect('c714|code', 'Dialog');
        Observer.Expect('c715|what', 'LT IL ok');
        Observer.Expect('c715|code', 'Dialog');
        Observer.Expect('c716|what', 'LT IL ok');
        Observer.Expect('c716|code', 'Dialog');
        Observer.Expect('c717|what', 'LT IL ok');
        Observer.Expect('c717|code', 'Dialog');
        Observer.Expect('c718|what', 'LT IL ok');
        Observer.Expect('c718|code', 'Dialog');
        Observer.Verify();
    end;

    local procedure Initialize() WasStarted: Boolean
    var
        Row: Record "LT Y19 Row";
        TrigRow: Record "LT IL Trigger Row";
        PropRow: Record "LT IL Prop Row";
        PropMRow: Record "LT IL Prop M Row";
        PropIRow: Record "LT IL Prop I Row";
        PropDRow: Record "LT IL Prop D Row";
    begin
        WasStarted := Helper.StartMock(Mock);
        Mock.ClearAssignments();
        Row.DeleteAll();
        TrigRow.DeleteAll();
        PropRow.DeleteAll();
        PropMRow.DeleteAll();
        PropIRow.DeleteAll();
        PropDRow.DeleteAll();
    end;

    // Seeds row 1 (value 10) in the four tables, assigns the set, runs ONE operation inside asserterror (it ends with the own error 'LT IL ok')
    // and observes text and code.
    local procedure RunCell(Name: Text; SetName: Text; Which: Integer)
    var
        Row: Record "LT Y19 Row";
        TrigRow: Record "LT IL Trigger Row";
        PropRow: Record "LT IL Prop Row";
        PropMRow: Record "LT IL Prop M Row";
        PropIRow: Record "LT IL Prop I Row";
        PropDRow: Record "LT IL Prop D Row";
    begin
        Mock.ClearAssignments();
        Row.DeleteAll();
        TrigRow.DeleteAll();
        PropRow.DeleteAll();
        PropMRow.DeleteAll();
        PropIRow.DeleteAll();
        PropDRow.DeleteAll();
        Row.Id := 1;
        Row.Value := 10;
        Row.Insert();
        TrigRow.Id := 1;
        TrigRow.Value := 10;
        TrigRow.Insert();
        PropRow.Id := 1;
        PropRow.Value := 10;
        PropRow.Insert();
        PropMRow.Id := 1;
        PropMRow.Value := 10;
        PropMRow.Insert();
        PropIRow.Id := 1;
        PropIRow.Value := 10;
        PropIRow.Insert();
        PropDRow.Id := 1;
        PropDRow.Value := 10;
        PropDRow.Insert();
        Mock.Set(SetName);
        asserterror OpIl(Which);
        ObserveCell(Name);
        Mock.ClearAssignments();
    end;

    // The part of the error text in parentheses (what was denied and which app), or the whole text of an error that has none: the text
    // before it is the language of the tier.
    local procedure ObserveCell(Name: Text)
    var
        ErrorText: Text;
        FromPos: Integer;
        ToPos: Integer;
    begin
        ErrorText := GetLastErrorText();
        FromPos := ErrorText.IndexOf('(');
        ToPos := ErrorText.LastIndexOf(')');
        if (FromPos > 0) and (ToPos > FromPos) then
            ErrorText := ErrorText.Substring(FromPos + 1, ToPos - FromPos - 1);
        Observer.Observe(Name + '|what', ErrorText);
        Observer.Observe(Name + '|code', GetLastErrorCode());
        ClearLastError();
    end;

    local procedure OpIl(Which: Integer)
    var
        Writer: Codeunit "LT IL Writer";
        WriterRI: Codeunit "LT IL Writer RI";
        WriterNone: Codeunit "LT IL Writer None";
        WriterOther: Codeunit "LT IL Writer Other";
        ChainEntry: Codeunit "LT IL Chain Entry";
        ChainEntryPerms: Codeunit "LT IL Chain Entry Perms";
        WriterUnnamed: Codeunit "LT IL Writer Unnamed";
    begin
        case Which of
            101:
                Writer.SelfInsert();
            102:
                WriterRI.SelfInsert();
            103:
                WriterOther.SelfInsert();
            104:
                Writer.DeepInsert();
            105:
                Writer.SelfInsertTrigger();
            106:
                ChainEntry.InsertViaImpl();
            107:
                ChainEntryPerms.InsertViaImpl();
            108:
                ChainEntry.InsertAttrOuter();
            201:
                Writer.SelfModifyGet();
            202:
                Writer.SelfModifyBlind();
            203:
                Writer.FindThenModify();
            204:
                Writer.FindThenModifyTrigger();
            205:
                Writer.FindThenModifyRm();
            206:
                ChainEntry.ModifyViaImpl();
            207:
                ChainEntryPerms.ModifyViaImpl();
            208:
                WriterNone.FindThenModify();
            209:
                WriterRI.SelfModifyGet();
            210:
                Writer.FindUpdLockThenModify();
            211:
                ChainEntry.ReadThenModifyPassed();
            301:
                Writer.SelfDeleteGet();
            302:
                Writer.SelfDeleteBlind();
            303:
                Writer.FindThenDelete();
            304:
                ChainEntry.DeleteViaImpl();
            305:
                Writer.FindThenDeleteTrigger();
            306:
                WriterRI.SelfDeleteGet();
            401:
                WriterNone.ReadR();
            402:
                WriterOther.ReadR();
            403:
                Writer.ReadRimd();
            404:
                Writer.SelfInsertRimd();
            405:
                Writer.SelfModifyGetRimd();
            406:
                Writer.SelfInsertIm();
            407:
                Writer.SelfModifyGetIm();
            408:
                Writer.SelfModifyGetRm();
            501:
                Writer.PropInsert();
            502:
                Writer.PropModifyGet();
            503:
                Writer.PropDeleteGet();
            504:
                Writer.PropRead();
            505:
                WriterNone.PropInsert();
            507:
                Writer.PropMModifyGet();
            508:
                Writer.PropMModifyBlind();
            506:
                DirectPropInsert();
            509:
                DirectPropModify();
            701:
                WriterUnnamed.AttrIModify();
            702:
                WriterUnnamed.AttrIDelete();
            703:
                WriterUnnamed.AttrMInsert();
            704:
                WriterUnnamed.AttrMDelete();
            705:
                WriterUnnamed.AttrDInsert();
            706:
                WriterUnnamed.AttrDModify();
            707:
                WriterUnnamed.PropIModify();
            708:
                WriterUnnamed.PropIDelete();
            709:
                WriterUnnamed.PropMInsert();
            710:
                WriterUnnamed.PropMDelete();
            711:
                WriterUnnamed.PropDInsert();
            712:
                WriterUnnamed.PropDModify();
            713:
                WriterUnnamed.AttrIInsert();
            714:
                WriterUnnamed.AttrMModify();
            715:
                WriterUnnamed.AttrDDelete();
            716:
                WriterUnnamed.PropIInsert();
            717:
                WriterUnnamed.PropMModify();
            718:
                WriterUnnamed.PropDDelete();
        end;
        Error('LT IL ok');
    end;

    // The test method itself writes the table whose InherentPermissions property is in lower case (no codeunit between).
    local procedure DirectPropInsert()
    var
        PropRow: Record "LT IL Prop Row";
    begin
        PropRow.Id := 5;
        PropRow.Insert();
    end;

    local procedure DirectPropModify()
    var
        PropRow: Record "LT IL Prop Row";
    begin
        PropRow.Get(1);
        PropRow.Value := 7;
        PropRow.Modify();
    end;
}

// Objects of the cells that follow the first test (al-runner issue 8066, the letters m and d and the shapes beside i and r).
// They reuse "LT Y19 Row" and the permission sets of Y19PermObjects.al ("LT Y19 None": R on another table, "LT Y19 R", "LT Y19 Ind R",
// "LT Y19 R M", "LT Y19 R Ind D"); the objects below are new.

// local object: a table whose OnInsert, OnModify and OnDelete run (the triggers are what the cells vary; they write no other table).
table 85380 "LT IL Trigger Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        if Value < 0 then
            Error('LT IL negative');
    end;

    trigger OnModify()
    begin
        if Value < 0 then
            Error('LT IL negative');
    end;

    trigger OnDelete()
    begin
        if Value < 0 then
            Error('LT IL negative');
    end;
}

// local object: the InherentPermissions property of the table, in lower case, is what the cells check.
table 85381 "LT IL Prop Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = rimd;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: the InherentPermissions property of the table, in lower case with the letter m alone, is what the cells check.
table 85382 "LT IL Prop M Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = m;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: grants R on the table with triggers only, to show the read level the set gives without any inherent letter.
permissionset 85383 "LT IL Trig R"
{
    Assignable = true;
    Permissions = tabledata "LT IL Trigger Row" = R;
}

// local object: grants R on the two tables whose InherentPermissions property is in lower case, to show the read level the set gives beside the property.
permissionset 85384 "LT IL Prop R"
{
    Assignable = true;
    Permissions = tabledata "LT IL Prop Row" = R, tabledata "LT IL Prop M Row" = R;
}

// local object: the attribute letters and the Permissions property of the codeunit are what the cells vary.
// Permissions = rimd on all four tables. Every procedure writes one row (the seeded row 1, or a new row 5).
codeunit 85385 "LT IL Writer"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IL Trigger Row" = rimd, tabledata "LT IL Prop Row" = rimd, tabledata "LT IL Prop M Row" = rimd;

    // The attribute on the public procedure that writes.
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure SelfInsert()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IL Trigger Row", 'i')]
    procedure SelfInsertTrigger()
    var
        Row: Record "LT IL Trigger Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    // The attribute three procedures below the public one.
    procedure DeepInsert()
    begin
        DeepInsertOuter();
    end;

    local procedure DeepInsertOuter()
    begin
        DeepInsertInner();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    local procedure DeepInsertInner()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure SelfModifyGet()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    // A Modify with no read before it.
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure SelfModifyBlind()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    // The No. Series shape: the public procedure reads the row, a local procedure with the attribute modifies it.
    procedure FindThenModify()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Find();
        ModifyM(Row);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    local procedure ModifyM(var Row: Record "LT Y19 Row")
    begin
        Row.Value := 7;
        Row.Modify();
    end;

    // The same with ReadIsolation UpdLock before the read, as No. Series does.
    procedure FindUpdLockThenModify()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.Id := 1;
        Row.Find();
        ModifyM(Row);
    end;

    procedure FindThenModifyTrigger()
    var
        Row: Record "LT IL Trigger Row";
    begin
        Row.Id := 1;
        Row.Find();
        ModifyMTrigger(Row);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IL Trigger Row", 'm')]
    local procedure ModifyMTrigger(var Row: Record "LT IL Trigger Row")
    begin
        Row.Value := 7;
        Row.Modify();
    end;

    // Two letters: the local procedure reads and modifies.
    procedure FindThenModifyRm()
    begin
        ModifyRm();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'rm')]
    local procedure ModifyRm()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure SelfDeleteGet()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure SelfDeleteBlind()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure FindThenDelete()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Find();
        DeleteD(Row);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    local procedure DeleteD(var Row: Record "LT Y19 Row")
    begin
        Row.Delete();
    end;

    procedure FindThenDeleteTrigger()
    var
        Row: Record "LT IL Trigger Row";
    begin
        Row.Id := 1;
        Row.Find();
        DeleteDTrigger(Row);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT IL Trigger Row", 'd')]
    local procedure DeleteDTrigger(var Row: Record "LT IL Trigger Row")
    begin
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure ReadR()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;

    // All four letters in lower case on a read, an insert and a modify.
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'rimd')]
    procedure ReadRimd()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'rimd')]
    procedure SelfInsertRimd()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'rimd')]
    procedure SelfModifyGetRimd()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    // Two letters on an insert, and on a modify that reads first.
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'im')]
    procedure SelfInsertIm()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'im')]
    procedure SelfModifyGetIm()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'rm')]
    procedure SelfModifyGetRm()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    // No attribute: the lower-case InherentPermissions property of the tables is the only source.
    procedure PropInsert()
    var
        Row: Record "LT IL Prop Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure PropModifyGet()
    var
        Row: Record "LT IL Prop Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    procedure PropDeleteGet()
    var
        Row: Record "LT IL Prop Row";
    begin
        Row.Get(1);
        Row.Delete();
    end;

    procedure PropRead()
    var
        Row: Record "LT IL Prop Row";
    begin
        Row.FindFirst();
    end;

    procedure PropMModifyGet()
    var
        Row: Record "LT IL Prop M Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    procedure PropMModifyBlind()
    var
        Row: Record "LT IL Prop M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;
}

// local object: as "LT IL Writer", with Permissions = ri on the table (the Permissions property names the insert, not the modify).
codeunit 85386 "LT IL Writer RI"
{
    Permissions = tabledata "LT Y19 Row" = ri;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure SelfInsert()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure SelfModifyGet()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure SelfDeleteGet()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Delete();
    end;
}

// local object: as "LT IL Writer", with no Permissions property.
codeunit 85387 "LT IL Writer None"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure ReadR()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;

    procedure FindThenModify()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Find();
        ModifyM(Row);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    local procedure ModifyM(var Row: Record "LT Y19 Row")
    begin
        Row.Value := 7;
        Row.Modify();
    end;

    procedure PropInsert()
    var
        Row: Record "LT IL Prop Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;
}

// local object: as "LT IL Writer", with a Permissions property that names another table only.
codeunit 85388 "LT IL Writer Other"
{
    Permissions = tabledata "LT Y19 Trig B" = rimd;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure SelfInsert()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'r')]
    procedure ReadR()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.FindFirst();
    end;
}

// local object: the chain of two codeunits (the shape of No. Series: a public codeunit calls an implementation that holds the
// Permissions property and the attribute). The entry has no property.
codeunit 85389 "LT IL Chain Entry"
{
    procedure InsertViaImpl()
    var
        Impl: Codeunit "LT IL Chain Impl";
    begin
        Impl.InsertAttr();
    end;

    procedure ModifyViaImpl()
    var
        Impl: Codeunit "LT IL Chain Impl";
    begin
        Impl.GetNextModify();
    end;

    procedure DeleteViaImpl()
    var
        Impl: Codeunit "LT IL Chain Impl";
    begin
        Impl.GetNextDelete();
    end;

    // The attribute is on the public procedure of the entry; the insert is in the implementation, which has the Permissions property and no attribute.
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure InsertAttrOuter()
    var
        Impl: Codeunit "LT IL Chain Impl";
    begin
        Impl.InsertPlain();
    end;

    // The entry reads the row, the implementation modifies the record it is passed.
    procedure ReadThenModifyPassed()
    var
        Row: Record "LT Y19 Row";
        Impl: Codeunit "LT IL Chain Impl";
    begin
        Row.Id := 1;
        Row.Find();
        Impl.ModifyPassed(Row);
    end;
}

// local object: the implementation of the chain, with Permissions = rimd and the attributes.
codeunit 85390 "LT IL Chain Impl"
{
    Permissions = tabledata "LT Y19 Row" = rimd;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure InsertAttr()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure GetNextModify()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Find();
        ModifyM(Row);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    local procedure ModifyM(var Row: Record "LT Y19 Row")
    begin
        Row.Value := 7;
        Row.Modify();
    end;

    procedure InsertPlain()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure ModifyPassed(var Row: Record "LT Y19 Row")
    begin
        Row.Value := 7;
        Row.Modify();
    end;

    procedure GetNextDelete()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Find();
        DeleteD(Row);
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    local procedure DeleteD(var Row: Record "LT Y19 Row")
    begin
        Row.Delete();
    end;
}

// local object: the chain the other way round: the entry has the Permissions property and reads, the implementation has the attribute and
// no property.
codeunit 85391 "LT IL Chain Entry Perms"
{
    Permissions = tabledata "LT Y19 Row" = rimd;

    procedure InsertViaImpl()
    var
        Impl: Codeunit "LT IL Chain Impl Plain";
    begin
        Impl.InsertAttr();
    end;

    procedure ModifyViaImpl()
    var
        Row: Record "LT Y19 Row";
        Impl: Codeunit "LT IL Chain Impl Plain";
    begin
        Row.Id := 1;
        Row.Find();
        Impl.ModifyM(Row);
    end;
}

// local object: the implementation of the second chain, with the attributes and no Permissions property.
codeunit 85392 "LT IL Chain Impl Plain"
{
    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure InsertAttr()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure ModifyM(var Row: Record "LT Y19 Row")
    begin
        Row.Value := 7;
        Row.Modify();
    end;
}

// local object: the InherentPermissions property of the table, the lower-case letter i alone, is what the cells check.
table 85393 "LT IL Prop I Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = i;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: the InherentPermissions property of the table, the lower-case letter d alone, is what the cells check.
table 85394 "LT IL Prop D Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = d;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: writes one row with no read before it; Permissions = rimd, so only the lower-case letter and the set vary.
codeunit 85395 "LT IL Writer Unnamed"
{
    Permissions = tabledata "LT Y19 Row" = rimd, tabledata "LT IL Prop I Row" = rimd, tabledata "LT IL Prop M Row" = rimd, tabledata "LT IL Prop D Row" = rimd;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure AttrIModify()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure AttrIDelete()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure AttrMInsert()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure AttrMDelete()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure AttrDInsert()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure AttrDModify()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure PropIModify()
    var
        Row: Record "LT IL Prop I Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure PropIDelete()
    var
        Row: Record "LT IL Prop I Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure PropMInsert()
    var
        Row: Record "LT IL Prop M Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure PropMDelete()
    var
        Row: Record "LT IL Prop M Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure PropDInsert()
    var
        Row: Record "LT IL Prop D Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure PropDModify()
    var
        Row: Record "LT IL Prop D Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'i')]
    procedure AttrIInsert()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'm')]
    procedure AttrMModify()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"LT Y19 Row", 'd')]
    procedure AttrDDelete()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    procedure PropIInsert()
    var
        Row: Record "LT IL Prop I Row";
    begin
        Row.Id := 5;
        Row.Insert();
    end;

    procedure PropMModify()
    var
        Row: Record "LT IL Prop M Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify();
    end;

    procedure PropDDelete()
    var
        Row: Record "LT IL Prop D Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;
}
