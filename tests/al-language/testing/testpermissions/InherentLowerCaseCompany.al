// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935), record/Y19PermObjects.al; "LT IM Cell Helper"
//   (InherentLowerCaseMatrix*.al); Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseEventsObjects.al.
// Probe (al-runner issue 8066, pull request 11117): writes, reads and FlowFields under a lowered set on a per-company table and on a
//   DataPerCompany = false table, in the own and in another company (ChangeCompany).
// Cell id: data per company or for all.company.operation.set, and host table.source table.company.calcfields.set for FlowFields.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93381 "LT IX Company Data"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";
        OtherName: Text;

    // Claim: the outcomes of the cells per.same.* are the ones listed per cell.
    [Test]
    procedure Cells_PerSame()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act1();
        Check('per.same.insnew.none', '', 'TableData 93382 LT IX DC Per Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act1();
        Check('per.same.insnew.ind', '', 'TableData 93382 LT IX DC Per Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act2();
        Check('per.same.insdup.none', '', 'TableData 93382 LT IX DC Per Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act2();
        Check('per.same.insdup.ind', '', 'TableData 93382 LT IX DC Per Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act3();
        Check('per.same.modhit.none', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act3();
        Check('per.same.modhit.ind', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act4();
        Check('per.same.modmiss.none', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act4();
        Check('per.same.modmiss.ind', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act5();
        Check('per.same.delhit.none', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act5();
        Check('per.same.delhit.ind', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act6();
        Check('per.same.delmiss.none', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act6();
        Check('per.same.delmiss.ind', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act7();
        Check('per.same.renhit.none', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act7();
        Check('per.same.renhit.ind', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act8();
        Check('per.same.modall.none', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act8();
        Check('per.same.modall.ind', '', 'TableData 93382 LT IX DC Per Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act9();
        Check('per.same.delall.none', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act9();
        Check('per.same.delall.ind', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act10();
        Check('per.same.trunc.none', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act10();
        Check('per.same.trunc.ind', '', 'TableData 93382 LT IX DC Per Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act11();
        Check('per.same.get.none', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act11();
        Check('per.same.get.ind', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act12();
        Check('per.same.findfirst.none', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act12();
        Check('per.same.findfirst.ind', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act13();
        Check('per.same.findset.none', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act13();
        Check('per.same.findset.ind', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act14();
        Check('per.same.findlast.none', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act14();
        Check('per.same.findlast.ind', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act15();
        Check('per.same.findnone.none', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act15();
        Check('per.same.findnone.ind', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act16();
        Check('per.same.count.none', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act16();
        Check('per.same.count.ind', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act17();
        Check('per.same.isempty.none', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act17();
        Check('per.same.isempty.ind', '', 'TableData 93382 LT IX DC Per Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act18();
        Check('per.same.calcsums.none', '', 'TableData 93382 LT IX DC Per IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act18();
        Check('per.same.calcsums.ind', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells per.other.* are the ones listed per cell.
    [Test]
    procedure Cells_PerOther()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act19();
        Check('per.other.insnew.none', OtherName, 'TableData 93382 LT IX DC Per: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act19();
        Check('per.other.insnew.ind', OtherName, 'TableData 93382 LT IX DC Per: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act20();
        Check('per.other.insdup.none', OtherName, 'TableData 93382 LT IX DC Per: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act20();
        Check('per.other.insdup.ind', OtherName, 'TableData 93382 LT IX DC Per: Insert for company <OTHER>', 'DB:ClientInsertDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act21();
        Check('per.other.modhit.none', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act21();
        Check('per.other.modhit.ind', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act22();
        Check('per.other.modmiss.none', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act22();
        Check('per.other.modmiss.ind', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act23();
        Check('per.other.delhit.none', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act23();
        Check('per.other.delhit.ind', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act24();
        Check('per.other.delmiss.none', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act24();
        Check('per.other.delmiss.ind', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act25();
        Check('per.other.renhit.none', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act25();
        Check('per.other.renhit.ind', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act26();
        Check('per.other.modall.none', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act26();
        Check('per.other.modall.ind', OtherName, 'TableData 93382 LT IX DC Per: Modify for company <OTHER>', 'DB:ClientModifyDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act27();
        Check('per.other.delall.none', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act27();
        Check('per.other.delall.ind', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act28();
        Check('per.other.trunc.none', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act28();
        Check('per.other.trunc.ind', OtherName, 'TableData 93382 LT IX DC Per: Delete for company <OTHER>', 'DB:ClientDeleteDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act29();
        Check('per.other.get.none', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act29();
        Check('per.other.get.ind', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act30();
        Check('per.other.findfirst.none', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act30();
        Check('per.other.findfirst.ind', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act31();
        Check('per.other.findset.none', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act31();
        Check('per.other.findset.ind', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act32();
        Check('per.other.findlast.none', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act32();
        Check('per.other.findlast.ind', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act33();
        Check('per.other.findnone.none', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act33();
        Check('per.other.findnone.ind', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act34();
        Check('per.other.count.none', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act34();
        Check('per.other.count.ind', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act35();
        Check('per.other.isempty.none', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act35();
        Check('per.other.isempty.ind', OtherName, 'TableData 93382 LT IX DC Per: Read for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act36();
        Check('per.other.calcsums.none', OtherName, 'TableData 93382 LT IX DC Per: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Seed2();
        Mock.Set('LT IX Ind All');
        asserterror Act36();
        Check('per.other.calcsums.ind', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells all.same.* are the ones listed per cell.
    [Test]
    procedure Cells_AllSame()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act37();
        Check('all.same.insnew.none', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act37();
        Check('all.same.insnew.ind', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act38();
        Check('all.same.insdup.none', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act38();
        Check('all.same.insdup.ind', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act39();
        Check('all.same.modhit.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act39();
        Check('all.same.modhit.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act40();
        Check('all.same.modmiss.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act40();
        Check('all.same.modmiss.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act41();
        Check('all.same.delhit.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act41();
        Check('all.same.delhit.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act42();
        Check('all.same.delmiss.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act42();
        Check('all.same.delmiss.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act43();
        Check('all.same.renhit.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act43();
        Check('all.same.renhit.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act44();
        Check('all.same.modall.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act44();
        Check('all.same.modall.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act45();
        Check('all.same.delall.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act45();
        Check('all.same.delall.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act46();
        Check('all.same.trunc.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act46();
        Check('all.same.trunc.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act47();
        Check('all.same.get.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act47();
        Check('all.same.get.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act48();
        Check('all.same.findfirst.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act48();
        Check('all.same.findfirst.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act49();
        Check('all.same.findset.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act49();
        Check('all.same.findset.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act50();
        Check('all.same.findlast.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act50();
        Check('all.same.findlast.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act51();
        Check('all.same.findnone.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act51();
        Check('all.same.findnone.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act52();
        Check('all.same.count.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act52();
        Check('all.same.count.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act53();
        Check('all.same.isempty.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act53();
        Check('all.same.isempty.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act54();
        Check('all.same.calcsums.none', '', 'TableData 93383 LT IX DC All IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act54();
        Check('all.same.calcsums.ind', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells all.other.* are the ones listed per cell.
    [Test]
    procedure Cells_AllOther()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act55();
        Check('all.other.insnew.none', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act55();
        Check('all.other.insnew.ind', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act56();
        Check('all.other.insdup.none', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act56();
        Check('all.other.insdup.ind', '', 'TableData 93383 LT IX DC All Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act57();
        Check('all.other.modhit.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act57();
        Check('all.other.modhit.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act58();
        Check('all.other.modmiss.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act58();
        Check('all.other.modmiss.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act59();
        Check('all.other.delhit.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act59();
        Check('all.other.delhit.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act60();
        Check('all.other.delmiss.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act60();
        Check('all.other.delmiss.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act61();
        Check('all.other.renhit.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act61();
        Check('all.other.renhit.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act62();
        Check('all.other.modall.none', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act62();
        Check('all.other.modall.ind', '', 'TableData 93383 LT IX DC All Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act63();
        Check('all.other.delall.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act63();
        Check('all.other.delall.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act64();
        Check('all.other.trunc.none', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act64();
        Check('all.other.trunc.ind', '', 'TableData 93383 LT IX DC All Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act65();
        Check('all.other.get.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act65();
        Check('all.other.get.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act66();
        Check('all.other.findfirst.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act66();
        Check('all.other.findfirst.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act67();
        Check('all.other.findset.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act67();
        Check('all.other.findset.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act68();
        Check('all.other.findlast.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act68();
        Check('all.other.findlast.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act69();
        Check('all.other.findnone.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act69();
        Check('all.other.findnone.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act70();
        Check('all.other.count.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act70();
        Check('all.other.count.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act71();
        Check('all.other.isempty.none', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act71();
        Check('all.other.isempty.ind', '', 'TableData 93383 LT IX DC All Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act72();
        Check('all.other.calcsums.none', '', 'TableData 93383 LT IX DC All IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed4();
        Mock.Set('LT IX Ind All');
        asserterror Act72();
        Check('all.other.calcsums.ind', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells hostper.srcper.* are the ones listed per cell.
    [Test]
    procedure Cells_HostperSrcper()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act73();
        Check('hostper.srcper.same.calcfields.none', '', 'TableData 93382 LT IX DC Per IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed6();
        Mock.Set('LT IX None');
        asserterror Act74();
        Check('hostper.srcper.other.calcfields.none', OtherName, 'TableData 93382 LT IX DC Per: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells hostper.srcall.* are the ones listed per cell.
    [Test]
    procedure Cells_HostperSrcall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed7();
        Mock.Set('LT IX None');
        asserterror Act75();
        Check('hostper.srcall.same.calcfields.none', '', 'TableData 93383 LT IX DC All IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed8();
        Mock.Set('LT IX None');
        asserterror Act76();
        Check('hostper.srcall.other.calcfields.none', OtherName, 'TableData 93383 LT IX DC All: IndirectRead for company <OTHER>', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells hostall.srcper.* are the ones listed per cell.
    [Test]
    procedure Cells_HostallSrcper()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act77();
        Check('hostall.srcper.same.calcfields.none', '', 'TableData 93382 LT IX DC Per IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed6();
        Mock.Set('LT IX None');
        asserterror Act78();
        Check('hostall.srcper.other.calcfields.none', '', 'TableData 93382 LT IX DC Per IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells hostall.srcall.* are the ones listed per cell.
    [Test]
    procedure Cells_HostallSrcall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed7();
        Mock.Set('LT IX None');
        asserterror Act79();
        Check('hostall.srcall.same.calcfields.none', '', 'TableData 93383 LT IX DC All IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed8();
        Mock.Set('LT IX None');
        asserterror Act80();
        Check('hostall.srcall.other.calcfields.none', '', 'TableData 93383 LT IX DC All IndirectRead: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    local procedure Initialize() WasStarted: Boolean
    begin
        WasStarted := Helper.StartMock(Mock);
        Mock.ClearAssignments();
        Helper.ClearRecordLinks();
        OtherName := Cells.OtherCompany();
    end;

    local procedure Check(Cell: Text; Company: Text; What: Text; Code: Text)
    var
        Seen: Text;
    begin
        Seen := Cells.ErrorAccess(Company);
        Observer.Expect(Cell + '|what', What);
        Observer.Expect(Cell + '|code', Code);
        Observer.Observe(Cell + '|what', Seen);
        Observer.Observe(Cell + '|code', GetLastErrorCode());
        ClearLastError();
        Mock.ClearAssignments();
    end;

    local procedure Seed1()
    var
        Seed: Record "LT IX DC Per";
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
    end;

    local procedure Seed2()
    var
        Seed: Record "LT IX DC Per";
    begin
        Seed.ChangeCompany(OtherName);
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
    end;

    local procedure Seed3()
    var
        Seed: Record "LT IX DC All";
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
    end;

    local procedure Seed4()
    var
        Seed: Record "LT IX DC All";
    begin
        Seed.ChangeCompany(OtherName);
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
    end;

    local procedure Seed5()
    var
        Src: Record "LT IX DC Per";
    begin
        Src.DeleteAll();
        Src.Id := 1;
        Src.Value := 3;
        Src.Insert();
    end;

    local procedure Seed6()
    var
        Src: Record "LT IX DC Per";
    begin
        Src.ChangeCompany(OtherName);
        Src.DeleteAll();
        Src.Id := 1;
        Src.Value := 3;
        Src.Insert();
    end;

    local procedure Seed7()
    var
        Src: Record "LT IX DC All";
    begin
        Src.DeleteAll();
        Src.Id := 1;
        Src.Value := 3;
        Src.Insert();
    end;

    local procedure Seed8()
    var
        Src: Record "LT IX DC All";
    begin
        Src.ChangeCompany(OtherName);
        Src.DeleteAll();
        Src.Id := 1;
        Src.Value := 3;
        Src.Insert();
    end;

    local procedure Act1()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act2()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act3()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act4()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act5()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act6()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act7()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Id := 1;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act8()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ModifyAll(Value, 5);
        Error('ok:');
    end;

    local procedure Act9()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.DeleteAll();
        Error('ok:');
    end;

    local procedure Act10()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act11()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.Get(1);
        Error('ok:');
    end;

    local procedure Act12()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act13()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.FindSet();
        Error('ok:');
    end;

    local procedure Act14()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.FindLast();
        Error('ok:');
    end;

    local procedure Act15()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.SetRange(Id, 99);
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act16()
    var
        Row: Record "LT IX DC Per";
        N: Integer;
    begin
        N := Row.Count();
        Error('ok:');
    end;

    local procedure Act17()
    var
        Row: Record "LT IX DC Per";
        B: Boolean;
    begin
        B := Row.IsEmpty();
        Error('ok:');
    end;

    local procedure Act18()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.CalcSums(Value);
        Error('ok:');
    end;

    local procedure Act19()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 9;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act20()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act21()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 1;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act22()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 9;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act23()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 1;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act24()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 9;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act25()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Id := 1;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act26()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.ModifyAll(Value, 5);
        Error('ok:');
    end;

    local procedure Act27()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.DeleteAll();
        Error('ok:');
    end;

    local procedure Act28()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act29()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.Get(1);
        Error('ok:');
    end;

    local procedure Act30()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act31()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.FindSet();
        Error('ok:');
    end;

    local procedure Act32()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.FindLast();
        Error('ok:');
    end;

    local procedure Act33()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.SetRange(Id, 99);
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act34()
    var
        Row: Record "LT IX DC Per";
        N: Integer;
    begin
        Row.ChangeCompany(OtherName);
        N := Row.Count();
        Error('ok:');
    end;

    local procedure Act35()
    var
        Row: Record "LT IX DC Per";
        B: Boolean;
    begin
        Row.ChangeCompany(OtherName);
        B := Row.IsEmpty();
        Error('ok:');
    end;

    local procedure Act36()
    var
        Row: Record "LT IX DC Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.CalcSums(Value);
        Error('ok:');
    end;

    local procedure Act37()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act38()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act39()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act40()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act41()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act42()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act43()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Id := 1;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act44()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ModifyAll(Value, 5);
        Error('ok:');
    end;

    local procedure Act45()
    var
        Row: Record "LT IX DC All";
    begin
        Row.DeleteAll();
        Error('ok:');
    end;

    local procedure Act46()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act47()
    var
        Row: Record "LT IX DC All";
    begin
        Row.Get(1);
        Error('ok:');
    end;

    local procedure Act48()
    var
        Row: Record "LT IX DC All";
    begin
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act49()
    var
        Row: Record "LT IX DC All";
    begin
        Row.FindSet();
        Error('ok:');
    end;

    local procedure Act50()
    var
        Row: Record "LT IX DC All";
    begin
        Row.FindLast();
        Error('ok:');
    end;

    local procedure Act51()
    var
        Row: Record "LT IX DC All";
    begin
        Row.SetRange(Id, 99);
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act52()
    var
        Row: Record "LT IX DC All";
        N: Integer;
    begin
        N := Row.Count();
        Error('ok:');
    end;

    local procedure Act53()
    var
        Row: Record "LT IX DC All";
        B: Boolean;
    begin
        B := Row.IsEmpty();
        Error('ok:');
    end;

    local procedure Act54()
    var
        Row: Record "LT IX DC All";
    begin
        Row.CalcSums(Value);
        Error('ok:');
    end;

    local procedure Act55()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 9;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act56()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        Error('ok:');
    end;

    local procedure Act57()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 1;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act58()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 9;
        Row.Modify();
        Error('ok:');
    end;

    local procedure Act59()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 1;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act60()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Init();
        Row.Id := 9;
        Row.Delete();
        Error('ok:');
    end;

    local procedure Act61()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Id := 1;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act62()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.ModifyAll(Value, 5);
        Error('ok:');
    end;

    local procedure Act63()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.DeleteAll();
        Error('ok:');
    end;

    local procedure Act64()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act65()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.Get(1);
        Error('ok:');
    end;

    local procedure Act66()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act67()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.FindSet();
        Error('ok:');
    end;

    local procedure Act68()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.FindLast();
        Error('ok:');
    end;

    local procedure Act69()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.SetRange(Id, 99);
        Row.FindFirst();
        Error('ok:');
    end;

    local procedure Act70()
    var
        Row: Record "LT IX DC All";
        N: Integer;
    begin
        Row.ChangeCompany(OtherName);
        N := Row.Count();
        Error('ok:');
    end;

    local procedure Act71()
    var
        Row: Record "LT IX DC All";
        B: Boolean;
    begin
        Row.ChangeCompany(OtherName);
        B := Row.IsEmpty();
        Error('ok:');
    end;

    local procedure Act72()
    var
        Row: Record "LT IX DC All";
    begin
        Row.ChangeCompany(OtherName);
        Row.CalcSums(Value);
        Error('ok:');
    end;

    local procedure Act73()
    var
        Row: Record "LT IX DC Host Per";
    begin
        Row.CalcFields(SumPer);
        Error('ok:');
    end;

    local procedure Act74()
    var
        Row: Record "LT IX DC Host Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.CalcFields(SumPer);
        Error('ok:');
    end;

    local procedure Act75()
    var
        Row: Record "LT IX DC Host Per";
    begin
        Row.CalcFields(SumAll);
        Error('ok:');
    end;

    local procedure Act76()
    var
        Row: Record "LT IX DC Host Per";
    begin
        Row.ChangeCompany(OtherName);
        Row.CalcFields(SumAll);
        Error('ok:');
    end;

    local procedure Act77()
    var
        Row: Record "LT IX DC Host All";
    begin
        Row.CalcFields(SumPer);
        Error('ok:');
    end;

    local procedure Act78()
    var
        Row: Record "LT IX DC Host All";
    begin
        Row.ChangeCompany(OtherName);
        Row.CalcFields(SumPer);
        Error('ok:');
    end;

    local procedure Act79()
    var
        Row: Record "LT IX DC Host All";
    begin
        Row.CalcFields(SumAll);
        Error('ok:');
    end;

    local procedure Act80()
    var
        Row: Record "LT IX DC Host All";
    begin
        Row.ChangeCompany(OtherName);
        Row.CalcFields(SumAll);
        Error('ok:');
    end;
}
