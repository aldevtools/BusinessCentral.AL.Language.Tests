// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935), record/Y19PermObjects.al; "LT IM Cell Helper"
//   (InherentLowerCaseMatrix*.al); Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseEventsObjects.al.
// Probe (al-runner issue 8066, pull request 11117): every write, bulk write and Truncate under a lowered set, on a table without and with
//   database triggers switched on through "Global Triggers", with and without RunTrigger. Observes the access the error names, its code
//   and the database events raised before it.
// Cell id: triggers off or on.operation.RunTrigger or -.set.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93380 "LT IX Database Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";
        Log: Codeunit "LT IX G Log";

    // Claim: the outcomes of the cells off.insnew.* are the ones listed per cell.
    [Test]
    procedure Cells_OffInsnew()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act1();
        Observer.Expect('off.insnew.false.none|events', '');
        Observer.Observe('off.insnew.false.none|events', Log.Get_());
        Check('off.insnew.false.none', '', 'TableData 93378 LT IX G Off Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act2();
        Observer.Expect('off.insnew.true.none|events', '');
        Observer.Observe('off.insnew.true.none|events', Log.Get_());
        Check('off.insnew.true.none', '', 'TableData 93378 LT IX G Off Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.insdup.* are the ones listed per cell.
    [Test]
    procedure Cells_OffInsdup()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act3();
        Observer.Expect('off.insdup.false.none|events', '');
        Observer.Observe('off.insdup.false.none|events', Log.Get_());
        Check('off.insdup.false.none', '', 'TableData 93378 LT IX G Off Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act3();
        Observer.Expect('off.insdup.false.ind|events', '');
        Observer.Observe('off.insdup.false.ind|events', Log.Get_());
        Check('off.insdup.false.ind', '', 'TableData 93378 LT IX G Off Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act4();
        Observer.Expect('off.insdup.true.none|events', '');
        Observer.Observe('off.insdup.true.none|events', Log.Get_());
        Check('off.insdup.true.none', '', 'TableData 93378 LT IX G Off Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act4();
        Observer.Expect('off.insdup.true.ind|events', '');
        Observer.Observe('off.insdup.true.ind|events', Log.Get_());
        Check('off.insdup.true.ind', '', 'TableData 93378 LT IX G Off Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.modhit.* are the ones listed per cell.
    [Test]
    procedure Cells_OffModhit()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act5();
        Observer.Expect('off.modhit.false.none|events', '');
        Observer.Observe('off.modhit.false.none|events', Log.Get_());
        Check('off.modhit.false.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act5();
        Observer.Expect('off.modhit.false.ind|events', '');
        Observer.Observe('off.modhit.false.ind|events', Log.Get_());
        Check('off.modhit.false.ind', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act6();
        Observer.Expect('off.modhit.true.none|events', '');
        Observer.Observe('off.modhit.true.none|events', Log.Get_());
        Check('off.modhit.true.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act6();
        Observer.Expect('off.modhit.true.ind|events', '');
        Observer.Observe('off.modhit.true.ind|events', Log.Get_());
        Check('off.modhit.true.ind', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.modmiss.* are the ones listed per cell.
    [Test]
    procedure Cells_OffModmiss()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act7();
        Observer.Expect('off.modmiss.false.none|events', '');
        Observer.Observe('off.modmiss.false.none|events', Log.Get_());
        Check('off.modmiss.false.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act7();
        Observer.Expect('off.modmiss.false.ind|events', '');
        Observer.Observe('off.modmiss.false.ind|events', Log.Get_());
        Check('off.modmiss.false.ind', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act8();
        Observer.Expect('off.modmiss.true.none|events', '');
        Observer.Observe('off.modmiss.true.none|events', Log.Get_());
        Check('off.modmiss.true.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act8();
        Observer.Expect('off.modmiss.true.ind|events', '');
        Observer.Observe('off.modmiss.true.ind|events', Log.Get_());
        Check('off.modmiss.true.ind', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.delhit.* are the ones listed per cell.
    [Test]
    procedure Cells_OffDelhit()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act9();
        Observer.Expect('off.delhit.false.none|events', '');
        Observer.Observe('off.delhit.false.none|events', Log.Get_());
        Check('off.delhit.false.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act10();
        Observer.Expect('off.delhit.true.none|events', '');
        Observer.Observe('off.delhit.true.none|events', Log.Get_());
        Check('off.delhit.true.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.delmiss.* are the ones listed per cell.
    [Test]
    procedure Cells_OffDelmiss()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act11();
        Observer.Expect('off.delmiss.false.none|events', '');
        Observer.Observe('off.delmiss.false.none|events', Log.Get_());
        Check('off.delmiss.false.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act12();
        Observer.Expect('off.delmiss.true.none|events', '');
        Observer.Observe('off.delmiss.true.none|events', Log.Get_());
        Check('off.delmiss.true.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.renhit.* are the ones listed per cell.
    [Test]
    procedure Cells_OffRenhit()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act13();
        Observer.Expect('off.renhit.-.none|events', '');
        Observer.Observe('off.renhit.-.none|events', Log.Get_());
        Check('off.renhit.-.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.renmiss.* are the ones listed per cell.
    [Test]
    procedure Cells_OffRenmiss()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act14();
        Observer.Expect('off.renmiss.-.none|events', '');
        Observer.Observe('off.renmiss.-.none|events', Log.Get_());
        Check('off.renmiss.-.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.modall.* are the ones listed per cell.
    [Test]
    procedure Cells_OffModall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act15();
        Observer.Expect('off.modall.false.none|events', '');
        Observer.Observe('off.modall.false.none|events', Log.Get_());
        Check('off.modall.false.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act16();
        Observer.Expect('off.modall.true.none|events', '');
        Observer.Observe('off.modall.true.none|events', Log.Get_());
        Check('off.modall.true.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.modallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OffModallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act17();
        Observer.Expect('off.modallnomatch.false.none|events', '');
        Observer.Observe('off.modallnomatch.false.none|events', Log.Get_());
        Check('off.modallnomatch.false.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act17();
        Observer.Expect('off.modallnomatch.false.ind|events', '');
        Observer.Observe('off.modallnomatch.false.ind|events', Log.Get_());
        Check('off.modallnomatch.false.ind', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act18();
        Observer.Expect('off.modallnomatch.true.none|events', '');
        Observer.Observe('off.modallnomatch.true.none|events', Log.Get_());
        Check('off.modallnomatch.true.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act18();
        Observer.Expect('off.modallnomatch.true.ind|events', '');
        Observer.Observe('off.modallnomatch.true.ind|events', Log.Get_());
        Check('off.modallnomatch.true.ind', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.modallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OffModallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act15();
        Observer.Expect('off.modallempty.false.none|events', '');
        Observer.Observe('off.modallempty.false.none|events', Log.Get_());
        Check('off.modallempty.false.none', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act16();
        Observer.Expect('off.modallempty.true.none|events', '');
        Observer.Observe('off.modallempty.true.none|events', Log.Get_());
        Check('off.modallempty.true.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.delall.* are the ones listed per cell.
    [Test]
    procedure Cells_OffDelall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act19();
        Observer.Expect('off.delall.false.none|events', '');
        Observer.Observe('off.delall.false.none|events', Log.Get_());
        Check('off.delall.false.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act20();
        Observer.Expect('off.delall.true.none|events', '');
        Observer.Observe('off.delall.true.none|events', Log.Get_());
        Check('off.delall.true.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.delallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OffDelallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act21();
        Observer.Expect('off.delallnomatch.false.none|events', '');
        Observer.Observe('off.delallnomatch.false.none|events', Log.Get_());
        Check('off.delallnomatch.false.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act21();
        Observer.Expect('off.delallnomatch.false.ind|events', '');
        Observer.Observe('off.delallnomatch.false.ind|events', Log.Get_());
        Check('off.delallnomatch.false.ind', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act22();
        Observer.Expect('off.delallnomatch.true.none|events', '');
        Observer.Observe('off.delallnomatch.true.none|events', Log.Get_());
        Check('off.delallnomatch.true.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act22();
        Observer.Expect('off.delallnomatch.true.ind|events', '');
        Observer.Observe('off.delallnomatch.true.ind|events', Log.Get_());
        Check('off.delallnomatch.true.ind', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.delallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OffDelallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act19();
        Observer.Expect('off.delallempty.false.none|events', '');
        Observer.Observe('off.delallempty.false.none|events', Log.Get_());
        Check('off.delallempty.false.none', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act20();
        Observer.Expect('off.delallempty.true.none|events', '');
        Observer.Observe('off.delallempty.true.none|events', Log.Get_());
        Check('off.delallempty.true.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.trunc.* are the ones listed per cell.
    [Test]
    procedure Cells_OffTrunc()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act23();
        Observer.Expect('off.trunc.-.none|events', '');
        Observer.Observe('off.trunc.-.none|events', Log.Get_());
        Check('off.trunc.-.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.truncnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OffTruncnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act24();
        Observer.Expect('off.truncnomatch.-.none|events', '');
        Observer.Observe('off.truncnomatch.-.none|events', Log.Get_());
        Check('off.truncnomatch.-.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind All');
        asserterror Act24();
        Observer.Expect('off.truncnomatch.-.ind|events', '');
        Observer.Observe('off.truncnomatch.-.ind|events', Log.Get_());
        Check('off.truncnomatch.-.ind', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.truncempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OffTruncempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act23();
        Observer.Expect('off.truncempty.-.none|events', '');
        Observer.Observe('off.truncempty.-.none|events', Log.Get_());
        Check('off.truncempty.-.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.reftrunc.* are the ones listed per cell.
    [Test]
    procedure Cells_OffReftrunc()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act25();
        Observer.Expect('off.reftrunc.-.none|events', '');
        Observer.Observe('off.reftrunc.-.none|events', Log.Get_());
        Check('off.reftrunc.-.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.reftruncnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OffReftruncnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act26();
        Observer.Expect('off.reftruncnomatch.-.none|events', '');
        Observer.Observe('off.reftruncnomatch.-.none|events', Log.Get_());
        Check('off.reftruncnomatch.-.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells off.reftruncempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OffReftruncempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act25();
        Observer.Expect('off.reftruncempty.-.none|events', '');
        Observer.Observe('off.reftruncempty.-.none|events', Log.Get_());
        Check('off.reftruncempty.-.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.insnew.* are the ones listed per cell.
    [Test]
    procedure Cells_OnInsnew()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act27();
        Observer.Expect('on.insnew.false.none|events', 'dI;');
        Observer.Observe('on.insnew.false.none|events', Log.Get_());
        Check('on.insnew.false.none', '', 'TableData 93379 LT IX G On Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act28();
        Observer.Expect('on.insnew.true.none|events', 'dI;');
        Observer.Observe('on.insnew.true.none|events', Log.Get_());
        Check('on.insnew.true.none', '', 'TableData 93379 LT IX G On Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.insdup.* are the ones listed per cell.
    [Test]
    procedure Cells_OnInsdup()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act29();
        Observer.Expect('on.insdup.false.none|events', 'dI;');
        Observer.Observe('on.insdup.false.none|events', Log.Get_());
        Check('on.insdup.false.none', '', 'TableData 93379 LT IX G On Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act29();
        Observer.Expect('on.insdup.false.ind|events', 'dI;');
        Observer.Observe('on.insdup.false.ind|events', Log.Get_());
        Check('on.insdup.false.ind', '', 'TableData 93379 LT IX G On Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act30();
        Observer.Expect('on.insdup.true.none|events', 'dI;');
        Observer.Observe('on.insdup.true.none|events', Log.Get_());
        Check('on.insdup.true.none', '', 'TableData 93379 LT IX G On Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act30();
        Observer.Expect('on.insdup.true.ind|events', 'dI;');
        Observer.Observe('on.insdup.true.ind|events', Log.Get_());
        Check('on.insdup.true.ind', '', 'TableData 93379 LT IX G On Insert: AL Language Coverage Tests', 'DB:ClientInsertDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.modhit.* are the ones listed per cell.
    [Test]
    procedure Cells_OnModhit()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act31();
        Observer.Expect('on.modhit.false.none|events', 'dM;');
        Observer.Observe('on.modhit.false.none|events', Log.Get_());
        Check('on.modhit.false.none', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act31();
        Observer.Expect('on.modhit.false.ind|events', 'dM;');
        Observer.Observe('on.modhit.false.ind|events', Log.Get_());
        Check('on.modhit.false.ind', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act32();
        Observer.Expect('on.modhit.true.none|events', 'dM;');
        Observer.Observe('on.modhit.true.none|events', Log.Get_());
        Check('on.modhit.true.none', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act32();
        Observer.Expect('on.modhit.true.ind|events', 'dM;');
        Observer.Observe('on.modhit.true.ind|events', Log.Get_());
        Check('on.modhit.true.ind', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.modmiss.* are the ones listed per cell.
    [Test]
    procedure Cells_OnModmiss()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act33();
        Observer.Expect('on.modmiss.false.none|events', 'dM;');
        Observer.Observe('on.modmiss.false.none|events', Log.Get_());
        Check('on.modmiss.false.none', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act33();
        Observer.Expect('on.modmiss.false.ind|events', 'dM;');
        Observer.Observe('on.modmiss.false.ind|events', Log.Get_());
        Check('on.modmiss.false.ind', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act34();
        Observer.Expect('on.modmiss.true.none|events', 'dM;');
        Observer.Observe('on.modmiss.true.none|events', Log.Get_());
        Check('on.modmiss.true.none', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act34();
        Observer.Expect('on.modmiss.true.ind|events', 'dM;');
        Observer.Observe('on.modmiss.true.ind|events', Log.Get_());
        Check('on.modmiss.true.ind', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.delhit.* are the ones listed per cell.
    [Test]
    procedure Cells_OnDelhit()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act35();
        Observer.Expect('on.delhit.false.none|events', 'dD;');
        Observer.Observe('on.delhit.false.none|events', Log.Get_());
        Check('on.delhit.false.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act36();
        Observer.Expect('on.delhit.true.none|events', 'dD;');
        Observer.Observe('on.delhit.true.none|events', Log.Get_());
        Check('on.delhit.true.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.delmiss.* are the ones listed per cell.
    [Test]
    procedure Cells_OnDelmiss()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act37();
        Observer.Expect('on.delmiss.false.none|events', 'dD;');
        Observer.Observe('on.delmiss.false.none|events', Log.Get_());
        Check('on.delmiss.false.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act38();
        Observer.Expect('on.delmiss.true.none|events', 'dD;');
        Observer.Observe('on.delmiss.true.none|events', Log.Get_());
        Check('on.delmiss.true.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.renhit.* are the ones listed per cell.
    [Test]
    procedure Cells_OnRenhit()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act39();
        Observer.Expect('on.renhit.-.none|events', 'dR;');
        Observer.Observe('on.renhit.-.none|events', Log.Get_());
        Check('on.renhit.-.none', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.renmiss.* are the ones listed per cell.
    [Test]
    procedure Cells_OnRenmiss()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act40();
        Observer.Expect('on.renmiss.-.none|events', 'dR;');
        Observer.Observe('on.renmiss.-.none|events', Log.Get_());
        Check('on.renmiss.-.none', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.modall.* are the ones listed per cell.
    [Test]
    procedure Cells_OnModall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act41();
        Observer.Expect('on.modall.false.none|events', '');
        Observer.Observe('on.modall.false.none|events', Log.Get_());
        Check('on.modall.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act42();
        Observer.Expect('on.modall.true.none|events', '');
        Observer.Observe('on.modall.true.none|events', Log.Get_());
        Check('on.modall.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.modallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OnModallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act43();
        Observer.Expect('on.modallnomatch.false.none|events', '');
        Observer.Observe('on.modallnomatch.false.none|events', Log.Get_());
        Check('on.modallnomatch.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act43();
        Observer.Expect('on.modallnomatch.false.ind|events', '');
        Observer.Observe('on.modallnomatch.false.ind|events', Log.Get_());
        Check('on.modallnomatch.false.ind', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act44();
        Observer.Expect('on.modallnomatch.true.none|events', '');
        Observer.Observe('on.modallnomatch.true.none|events', Log.Get_());
        Check('on.modallnomatch.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act44();
        Observer.Expect('on.modallnomatch.true.ind|events', '');
        Observer.Observe('on.modallnomatch.true.ind|events', Log.Get_());
        Check('on.modallnomatch.true.ind', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.modallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OnModallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act41();
        Observer.Expect('on.modallempty.false.none|events', '');
        Observer.Observe('on.modallempty.false.none|events', Log.Get_());
        Check('on.modallempty.false.none', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act42();
        Observer.Expect('on.modallempty.true.none|events', '');
        Observer.Observe('on.modallempty.true.none|events', Log.Get_());
        Check('on.modallempty.true.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.delall.* are the ones listed per cell.
    [Test]
    procedure Cells_OnDelall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act45();
        Observer.Expect('on.delall.false.none|events', '');
        Observer.Observe('on.delall.false.none|events', Log.Get_());
        Check('on.delall.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act46();
        Observer.Expect('on.delall.true.none|events', '');
        Observer.Observe('on.delall.true.none|events', Log.Get_());
        Check('on.delall.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.delallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OnDelallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act47();
        Observer.Expect('on.delallnomatch.false.none|events', '');
        Observer.Observe('on.delallnomatch.false.none|events', Log.Get_());
        Check('on.delallnomatch.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act47();
        Observer.Expect('on.delallnomatch.false.ind|events', '');
        Observer.Observe('on.delallnomatch.false.ind|events', Log.Get_());
        Check('on.delallnomatch.false.ind', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act48();
        Observer.Expect('on.delallnomatch.true.none|events', '');
        Observer.Observe('on.delallnomatch.true.none|events', Log.Get_());
        Check('on.delallnomatch.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act48();
        Observer.Expect('on.delallnomatch.true.ind|events', '');
        Observer.Observe('on.delallnomatch.true.ind|events', Log.Get_());
        Check('on.delallnomatch.true.ind', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.delallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OnDelallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act45();
        Observer.Expect('on.delallempty.false.none|events', '');
        Observer.Observe('on.delallempty.false.none|events', Log.Get_());
        Check('on.delallempty.false.none', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act46();
        Observer.Expect('on.delallempty.true.none|events', '');
        Observer.Observe('on.delallempty.true.none|events', Log.Get_());
        Check('on.delallempty.true.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.trunc.* are the ones listed per cell.
    [Test]
    procedure Cells_OnTrunc()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act49();
        Observer.Expect('on.trunc.-.none|events', '');
        Observer.Observe('on.trunc.-.none|events', Log.Get_());
        Check('on.trunc.-.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.truncnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OnTruncnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act50();
        Observer.Expect('on.truncnomatch.-.none|events', '');
        Observer.Observe('on.truncnomatch.-.none|events', Log.Get_());
        Check('on.truncnomatch.-.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX Ind All');
        asserterror Act50();
        Observer.Expect('on.truncnomatch.-.ind|events', '');
        Observer.Observe('on.truncnomatch.-.ind|events', Log.Get_());
        Check('on.truncnomatch.-.ind', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.truncempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OnTruncempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act49();
        Observer.Expect('on.truncempty.-.none|events', '');
        Observer.Observe('on.truncempty.-.none|events', Log.Get_());
        Check('on.truncempty.-.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.reftrunc.* are the ones listed per cell.
    [Test]
    procedure Cells_OnReftrunc()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act51();
        Observer.Expect('on.reftrunc.-.none|events', '');
        Observer.Observe('on.reftrunc.-.none|events', Log.Get_());
        Check('on.reftrunc.-.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.reftruncnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_OnReftruncnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act52();
        Observer.Expect('on.reftruncnomatch.-.none|events', '');
        Observer.Observe('on.reftruncnomatch.-.none|events', Log.Get_());
        Check('on.reftruncnomatch.-.none', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells on.reftruncempty.* are the ones listed per cell.
    [Test]
    procedure Cells_OnReftruncempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act51();
        Observer.Expect('on.reftruncempty.-.none|events', '');
        Observer.Observe('on.reftruncempty.-.none|events', Log.Get_());
        Check('on.reftruncempty.-.none', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    local procedure Initialize() WasStarted: Boolean
    begin
        WasStarted := Helper.StartMock(Mock);
        Mock.ClearAssignments();
        Helper.ClearRecordLinks();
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
        Seed: Record "LT IX G Off";
        Log: Codeunit "LT IX G Log";
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
        Seed.Id := 3;
        Seed.Insert();
        Log.Clear_();
    end;

    local procedure Seed2()
    var
        Seed: Record "LT IX G Off";
        Log: Codeunit "LT IX G Log";
    begin
        Seed.DeleteAll();
        Log.Clear_();
    end;

    local procedure Seed3()
    var
        Seed: Record "LT IX G On";
        Log: Codeunit "LT IX G Log";
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
        Seed.Id := 3;
        Seed.Insert();
        Log.Clear_();
    end;

    local procedure Seed4()
    var
        Seed: Record "LT IX G On";
        Log: Codeunit "LT IX G Log";
    begin
        Seed.DeleteAll();
        Log.Clear_();
    end;

    local procedure Act1()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Insert(false);
        Error('ok:');
    end;

    local procedure Act2()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Insert(true);
        Error('ok:');
    end;

    local procedure Act3()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert(false);
        Error('ok:');
    end;

    local procedure Act4()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert(true);
        Error('ok:');
    end;

    local procedure Act5()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Value := 5;
        Row.Modify(false);
        Error('ok:');
    end;

    local procedure Act6()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Value := 5;
        Row.Modify(true);
        Error('ok:');
    end;

    local procedure Act7()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Modify(false);
        Error('ok:');
    end;

    local procedure Act8()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Modify(true);
        Error('ok:');
    end;

    local procedure Act9()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Delete(false);
        Error('ok:');
    end;

    local procedure Act10()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Delete(true);
        Error('ok:');
    end;

    local procedure Act11()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Delete(false);
        Error('ok:');
    end;

    local procedure Act12()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Delete(true);
        Error('ok:');
    end;

    local procedure Act13()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Id := 1;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act14()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act15()
    var
        Row: Record "LT IX G Off";
    begin
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act16()
    var
        Row: Record "LT IX G Off";
    begin
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act17()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act18()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act19()
    var
        Row: Record "LT IX G Off";
    begin
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act20()
    var
        Row: Record "LT IX G Off";
    begin
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act21()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act22()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act23()
    var
        Row: Record "LT IX G Off";
    begin
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act24()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act25()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT IX G Off");
        Ref.Truncate();
        Error('ok:');
    end;

    local procedure Act26()
    var
        Ref: RecordRef;
        F: FieldRef;
    begin
        Ref.Open(Database::"LT IX G Off");
        F := Ref.Field(1);
        F.SetRange(99);
        Ref.Truncate();
        Error('ok:');
    end;

    local procedure Act27()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Insert(false);
        Error('ok:');
    end;

    local procedure Act28()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Insert(true);
        Error('ok:');
    end;

    local procedure Act29()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert(false);
        Error('ok:');
    end;

    local procedure Act30()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert(true);
        Error('ok:');
    end;

    local procedure Act31()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Value := 5;
        Row.Modify(false);
        Error('ok:');
    end;

    local procedure Act32()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Value := 5;
        Row.Modify(true);
        Error('ok:');
    end;

    local procedure Act33()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Modify(false);
        Error('ok:');
    end;

    local procedure Act34()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Modify(true);
        Error('ok:');
    end;

    local procedure Act35()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Delete(false);
        Error('ok:');
    end;

    local procedure Act36()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Delete(true);
        Error('ok:');
    end;

    local procedure Act37()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Delete(false);
        Error('ok:');
    end;

    local procedure Act38()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Delete(true);
        Error('ok:');
    end;

    local procedure Act39()
    var
        Row: Record "LT IX G On";
    begin
        Row.Id := 1;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act40()
    var
        Row: Record "LT IX G On";
    begin
        Row.Init();
        Row.Id := 9;
        Row.Rename(8);
        Error('ok:');
    end;

    local procedure Act41()
    var
        Row: Record "LT IX G On";
    begin
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act42()
    var
        Row: Record "LT IX G On";
    begin
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act43()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act44()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act45()
    var
        Row: Record "LT IX G On";
    begin
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act46()
    var
        Row: Record "LT IX G On";
    begin
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act47()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act48()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act49()
    var
        Row: Record "LT IX G On";
    begin
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act50()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.Truncate();
        Error('ok:');
    end;

    local procedure Act51()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT IX G On");
        Ref.Truncate();
        Error('ok:');
    end;

    local procedure Act52()
    var
        Ref: RecordRef;
        F: FieldRef;
    begin
        Ref.Open(Database::"LT IX G On");
        F := Ref.Field(1);
        F.SetRange(99);
        Ref.Truncate();
        Error('ok:');
    end;
}
