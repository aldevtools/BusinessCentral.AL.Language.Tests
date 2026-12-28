// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935), record/Y19PermObjects.al; "LT IM Cell Helper"
//   (InherentLowerCaseMatrix*.al); Permissions Mock (131006) from the dependency; own objects in InherentLowerCaseEventsObjects.al.
// Probe (al-runner issue 8066, pull request 11117): ModifyAll and DeleteAll over matching rows, no matching row and an empty table under
//   six grants, on a table with nothing attached, with database triggers, with a table event subscriber and with a table trigger.
// Cell id: off, on, sub or trg.operation.RunTrigger.grant.
// Expected values: observed on BC 28.5 (standalone app); the corpus CI is the first run on 27.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 93382 "LT IX Row By Row"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Cells: Codeunit "LT IM Cell Helper";
        Mock: Codeunit "Permissions Mock";

    // Claim: the outcomes of the cells off.modall.* are the ones listed per cell.
    [Test]
    procedure Cells_OffModall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act1();
        Check('off.modall.false.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act1();
        Check('off.modall.false.R', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act1();
        Check('off.modall.false.r', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act1();
        Check('off.modall.false.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act1();
        Check('off.modall.false.md', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act1();
        Check('off.modall.false.RMD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act2();
        Check('off.modall.true.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act2();
        Check('off.modall.true.R', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act2();
        Check('off.modall.true.r', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act2();
        Check('off.modall.true.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act2();
        Check('off.modall.true.md', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act2();
        Check('off.modall.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act3();
        Check('off.modallnomatch.false.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act3();
        Check('off.modallnomatch.false.R', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act3();
        Check('off.modallnomatch.false.r', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act3();
        Check('off.modallnomatch.false.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act3();
        Check('off.modallnomatch.false.md', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act3();
        Check('off.modallnomatch.false.RMD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act4();
        Check('off.modallnomatch.true.none', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act4();
        Check('off.modallnomatch.true.R', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act4();
        Check('off.modallnomatch.true.r', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act4();
        Check('off.modallnomatch.true.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act4();
        Check('off.modallnomatch.true.md', '', 'TableData 93378 LT IX G Off Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act4();
        Check('off.modallnomatch.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act1();
        Check('off.modallempty.false.none', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir R');
        asserterror Act1();
        Check('off.modallempty.false.R', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind R');
        asserterror Act1();
        Check('off.modallempty.false.r', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir MD');
        asserterror Act1();
        Check('off.modallempty.false.MD', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind MD');
        asserterror Act1();
        Check('off.modallempty.false.md', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX RMD');
        asserterror Act1();
        Check('off.modallempty.false.RMD', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act2();
        Check('off.modallempty.true.none', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir R');
        asserterror Act2();
        Check('off.modallempty.true.R', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind R');
        asserterror Act2();
        Check('off.modallempty.true.r', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir MD');
        asserterror Act2();
        Check('off.modallempty.true.MD', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind MD');
        asserterror Act2();
        Check('off.modallempty.true.md', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX RMD');
        asserterror Act2();
        Check('off.modallempty.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act5();
        Check('off.delall.false.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act5();
        Check('off.delall.false.R', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act5();
        Check('off.delall.false.r', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act5();
        Check('off.delall.false.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act5();
        Check('off.delall.false.md', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act5();
        Check('off.delall.false.RMD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act6();
        Check('off.delall.true.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act6();
        Check('off.delall.true.R', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act6();
        Check('off.delall.true.r', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act6();
        Check('off.delall.true.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act6();
        Check('off.delall.true.md', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act6();
        Check('off.delall.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act7();
        Check('off.delallnomatch.false.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act7();
        Check('off.delallnomatch.false.R', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act7();
        Check('off.delallnomatch.false.r', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act7();
        Check('off.delallnomatch.false.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act7();
        Check('off.delallnomatch.false.md', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act7();
        Check('off.delallnomatch.false.RMD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX None');
        asserterror Act8();
        Check('off.delallnomatch.true.none', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir R');
        asserterror Act8();
        Check('off.delallnomatch.true.R', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Ind R');
        asserterror Act8();
        Check('off.delallnomatch.true.r', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX Dir MD');
        asserterror Act8();
        Check('off.delallnomatch.true.MD', '', 'ok:', 'Dialog');
        Seed1();
        Mock.Set('LT IX Ind MD');
        asserterror Act8();
        Check('off.delallnomatch.true.md', '', 'TableData 93378 LT IX G Off Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed1();
        Mock.Set('LT IX RMD');
        asserterror Act8();
        Check('off.delallnomatch.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act5();
        Check('off.delallempty.false.none', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir R');
        asserterror Act5();
        Check('off.delallempty.false.R', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind R');
        asserterror Act5();
        Check('off.delallempty.false.r', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir MD');
        asserterror Act5();
        Check('off.delallempty.false.MD', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind MD');
        asserterror Act5();
        Check('off.delallempty.false.md', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX RMD');
        asserterror Act5();
        Check('off.delallempty.false.RMD', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX None');
        asserterror Act6();
        Check('off.delallempty.true.none', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir R');
        asserterror Act6();
        Check('off.delallempty.true.R', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind R');
        asserterror Act6();
        Check('off.delallempty.true.r', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Dir MD');
        asserterror Act6();
        Check('off.delallempty.true.MD', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX Ind MD');
        asserterror Act6();
        Check('off.delallempty.true.md', '', 'ok:', 'Dialog');
        Seed2();
        Mock.Set('LT IX RMD');
        asserterror Act6();
        Check('off.delallempty.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act9();
        Check('on.modall.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act9();
        Check('on.modall.false.R', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act9();
        Check('on.modall.false.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act9();
        Check('on.modall.false.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act9();
        Check('on.modall.false.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act9();
        Check('on.modall.false.RMD', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act10();
        Check('on.modall.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act10();
        Check('on.modall.true.R', '', 'TableData 93379 LT IX G On Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act10();
        Check('on.modall.true.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act10();
        Check('on.modall.true.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act10();
        Check('on.modall.true.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act10();
        Check('on.modall.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act11();
        Check('on.modallnomatch.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act11();
        Check('on.modallnomatch.false.R', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act11();
        Check('on.modallnomatch.false.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act11();
        Check('on.modallnomatch.false.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act11();
        Check('on.modallnomatch.false.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act11();
        Check('on.modallnomatch.false.RMD', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act12();
        Check('on.modallnomatch.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act12();
        Check('on.modallnomatch.true.R', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act12();
        Check('on.modallnomatch.true.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act12();
        Check('on.modallnomatch.true.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act12();
        Check('on.modallnomatch.true.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act12();
        Check('on.modallnomatch.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act9();
        Check('on.modallempty.false.none', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir R');
        asserterror Act9();
        Check('on.modallempty.false.R', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind R');
        asserterror Act9();
        Check('on.modallempty.false.r', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir MD');
        asserterror Act9();
        Check('on.modallempty.false.MD', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind MD');
        asserterror Act9();
        Check('on.modallempty.false.md', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX RMD');
        asserterror Act9();
        Check('on.modallempty.false.RMD', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act10();
        Check('on.modallempty.true.none', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir R');
        asserterror Act10();
        Check('on.modallempty.true.R', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind R');
        asserterror Act10();
        Check('on.modallempty.true.r', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir MD');
        asserterror Act10();
        Check('on.modallempty.true.MD', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind MD');
        asserterror Act10();
        Check('on.modallempty.true.md', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX RMD');
        asserterror Act10();
        Check('on.modallempty.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act13();
        Check('on.delall.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act13();
        Check('on.delall.false.R', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act13();
        Check('on.delall.false.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act13();
        Check('on.delall.false.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act13();
        Check('on.delall.false.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act13();
        Check('on.delall.false.RMD', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act14();
        Check('on.delall.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act14();
        Check('on.delall.true.R', '', 'TableData 93379 LT IX G On Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act14();
        Check('on.delall.true.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act14();
        Check('on.delall.true.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act14();
        Check('on.delall.true.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act14();
        Check('on.delall.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act15();
        Check('on.delallnomatch.false.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act15();
        Check('on.delallnomatch.false.R', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act15();
        Check('on.delallnomatch.false.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act15();
        Check('on.delallnomatch.false.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act15();
        Check('on.delallnomatch.false.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act15();
        Check('on.delallnomatch.false.RMD', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX None');
        asserterror Act16();
        Check('on.delallnomatch.true.none', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir R');
        asserterror Act16();
        Check('on.delallnomatch.true.R', '', 'ok:', 'Dialog');
        Seed3();
        Mock.Set('LT IX Ind R');
        asserterror Act16();
        Check('on.delallnomatch.true.r', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Dir MD');
        asserterror Act16();
        Check('on.delallnomatch.true.MD', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX Ind MD');
        asserterror Act16();
        Check('on.delallnomatch.true.md', '', 'TableData 93379 LT IX G On Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed3();
        Mock.Set('LT IX RMD');
        asserterror Act16();
        Check('on.delallnomatch.true.RMD', '', 'ok:', 'Dialog');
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
        asserterror Act13();
        Check('on.delallempty.false.none', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir R');
        asserterror Act13();
        Check('on.delallempty.false.R', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind R');
        asserterror Act13();
        Check('on.delallempty.false.r', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir MD');
        asserterror Act13();
        Check('on.delallempty.false.MD', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind MD');
        asserterror Act13();
        Check('on.delallempty.false.md', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX RMD');
        asserterror Act13();
        Check('on.delallempty.false.RMD', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX None');
        asserterror Act14();
        Check('on.delallempty.true.none', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir R');
        asserterror Act14();
        Check('on.delallempty.true.R', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind R');
        asserterror Act14();
        Check('on.delallempty.true.r', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Dir MD');
        asserterror Act14();
        Check('on.delallempty.true.MD', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX Ind MD');
        asserterror Act14();
        Check('on.delallempty.true.md', '', 'ok:', 'Dialog');
        Seed4();
        Mock.Set('LT IX RMD');
        asserterror Act14();
        Check('on.delallempty.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells sub.modall.* are the ones listed per cell.
    [Test]
    procedure Cells_SubModall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act17();
        Check('sub.modall.false.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act17();
        Check('sub.modall.false.R', '', 'TableData 93380 LT IX G Sub Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act17();
        Check('sub.modall.false.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act17();
        Check('sub.modall.false.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act17();
        Check('sub.modall.false.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act17();
        Check('sub.modall.false.RMD', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act18();
        Check('sub.modall.true.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act18();
        Check('sub.modall.true.R', '', 'TableData 93380 LT IX G Sub Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act18();
        Check('sub.modall.true.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act18();
        Check('sub.modall.true.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act18();
        Check('sub.modall.true.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act18();
        Check('sub.modall.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells sub.modallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_SubModallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act19();
        Check('sub.modallnomatch.false.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act19();
        Check('sub.modallnomatch.false.R', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act19();
        Check('sub.modallnomatch.false.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act19();
        Check('sub.modallnomatch.false.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act19();
        Check('sub.modallnomatch.false.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act19();
        Check('sub.modallnomatch.false.RMD', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act20();
        Check('sub.modallnomatch.true.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act20();
        Check('sub.modallnomatch.true.R', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act20();
        Check('sub.modallnomatch.true.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act20();
        Check('sub.modallnomatch.true.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act20();
        Check('sub.modallnomatch.true.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act20();
        Check('sub.modallnomatch.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells sub.modallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_SubModallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed6();
        Mock.Set('LT IX None');
        asserterror Act17();
        Check('sub.modallempty.false.none', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir R');
        asserterror Act17();
        Check('sub.modallempty.false.R', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind R');
        asserterror Act17();
        Check('sub.modallempty.false.r', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir MD');
        asserterror Act17();
        Check('sub.modallempty.false.MD', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind MD');
        asserterror Act17();
        Check('sub.modallempty.false.md', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX RMD');
        asserterror Act17();
        Check('sub.modallempty.false.RMD', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX None');
        asserterror Act18();
        Check('sub.modallempty.true.none', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir R');
        asserterror Act18();
        Check('sub.modallempty.true.R', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind R');
        asserterror Act18();
        Check('sub.modallempty.true.r', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir MD');
        asserterror Act18();
        Check('sub.modallempty.true.MD', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind MD');
        asserterror Act18();
        Check('sub.modallempty.true.md', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX RMD');
        asserterror Act18();
        Check('sub.modallempty.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells sub.delall.* are the ones listed per cell.
    [Test]
    procedure Cells_SubDelall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act21();
        Check('sub.delall.false.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act21();
        Check('sub.delall.false.R', '', 'TableData 93380 LT IX G Sub Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act21();
        Check('sub.delall.false.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act21();
        Check('sub.delall.false.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act21();
        Check('sub.delall.false.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act21();
        Check('sub.delall.false.RMD', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act22();
        Check('sub.delall.true.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act22();
        Check('sub.delall.true.R', '', 'TableData 93380 LT IX G Sub Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act22();
        Check('sub.delall.true.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act22();
        Check('sub.delall.true.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act22();
        Check('sub.delall.true.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act22();
        Check('sub.delall.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells sub.delallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_SubDelallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act23();
        Check('sub.delallnomatch.false.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act23();
        Check('sub.delallnomatch.false.R', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act23();
        Check('sub.delallnomatch.false.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act23();
        Check('sub.delallnomatch.false.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act23();
        Check('sub.delallnomatch.false.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act23();
        Check('sub.delallnomatch.false.RMD', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX None');
        asserterror Act24();
        Check('sub.delallnomatch.true.none', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir R');
        asserterror Act24();
        Check('sub.delallnomatch.true.R', '', 'ok:', 'Dialog');
        Seed5();
        Mock.Set('LT IX Ind R');
        asserterror Act24();
        Check('sub.delallnomatch.true.r', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Dir MD');
        asserterror Act24();
        Check('sub.delallnomatch.true.MD', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX Ind MD');
        asserterror Act24();
        Check('sub.delallnomatch.true.md', '', 'TableData 93380 LT IX G Sub Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed5();
        Mock.Set('LT IX RMD');
        asserterror Act24();
        Check('sub.delallnomatch.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells sub.delallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_SubDelallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed6();
        Mock.Set('LT IX None');
        asserterror Act21();
        Check('sub.delallempty.false.none', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir R');
        asserterror Act21();
        Check('sub.delallempty.false.R', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind R');
        asserterror Act21();
        Check('sub.delallempty.false.r', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir MD');
        asserterror Act21();
        Check('sub.delallempty.false.MD', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind MD');
        asserterror Act21();
        Check('sub.delallempty.false.md', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX RMD');
        asserterror Act21();
        Check('sub.delallempty.false.RMD', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX None');
        asserterror Act22();
        Check('sub.delallempty.true.none', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir R');
        asserterror Act22();
        Check('sub.delallempty.true.R', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind R');
        asserterror Act22();
        Check('sub.delallempty.true.r', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Dir MD');
        asserterror Act22();
        Check('sub.delallempty.true.MD', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX Ind MD');
        asserterror Act22();
        Check('sub.delallempty.true.md', '', 'ok:', 'Dialog');
        Seed6();
        Mock.Set('LT IX RMD');
        asserterror Act22();
        Check('sub.delallempty.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells trg.modall.* are the ones listed per cell.
    [Test]
    procedure Cells_TrgModall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed7();
        Mock.Set('LT IX None');
        asserterror Act25();
        Check('trg.modall.true.none', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir R');
        asserterror Act25();
        Check('trg.modall.true.R', '', 'TableData 93381 LT IX G Trg Modify: AL Language Coverage Tests', 'DB:ClientModifyDenied');
        Seed7();
        Mock.Set('LT IX Ind R');
        asserterror Act25();
        Check('trg.modall.true.r', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir MD');
        asserterror Act25();
        Check('trg.modall.true.MD', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Ind MD');
        asserterror Act25();
        Check('trg.modall.true.md', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX RMD');
        asserterror Act25();
        Check('trg.modall.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells trg.modallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_TrgModallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed7();
        Mock.Set('LT IX None');
        asserterror Act26();
        Check('trg.modallnomatch.true.none', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir R');
        asserterror Act26();
        Check('trg.modallnomatch.true.R', '', 'ok:', 'Dialog');
        Seed7();
        Mock.Set('LT IX Ind R');
        asserterror Act26();
        Check('trg.modallnomatch.true.r', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir MD');
        asserterror Act26();
        Check('trg.modallnomatch.true.MD', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Ind MD');
        asserterror Act26();
        Check('trg.modallnomatch.true.md', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX RMD');
        asserterror Act26();
        Check('trg.modallnomatch.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells trg.modallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_TrgModallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed8();
        Mock.Set('LT IX None');
        asserterror Act25();
        Check('trg.modallempty.true.none', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Dir R');
        asserterror Act25();
        Check('trg.modallempty.true.R', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Ind R');
        asserterror Act25();
        Check('trg.modallempty.true.r', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Dir MD');
        asserterror Act25();
        Check('trg.modallempty.true.MD', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Ind MD');
        asserterror Act25();
        Check('trg.modallempty.true.md', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX RMD');
        asserterror Act25();
        Check('trg.modallempty.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells trg.delall.* are the ones listed per cell.
    [Test]
    procedure Cells_TrgDelall()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed7();
        Mock.Set('LT IX None');
        asserterror Act27();
        Check('trg.delall.true.none', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir R');
        asserterror Act27();
        Check('trg.delall.true.R', '', 'TableData 93381 LT IX G Trg Delete: AL Language Coverage Tests', 'DB:ClientDeleteDenied');
        Seed7();
        Mock.Set('LT IX Ind R');
        asserterror Act27();
        Check('trg.delall.true.r', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir MD');
        asserterror Act27();
        Check('trg.delall.true.MD', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Ind MD');
        asserterror Act27();
        Check('trg.delall.true.md', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX RMD');
        asserterror Act27();
        Check('trg.delall.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells trg.delallnomatch.* are the ones listed per cell.
    [Test]
    procedure Cells_TrgDelallnomatch()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed7();
        Mock.Set('LT IX None');
        asserterror Act28();
        Check('trg.delallnomatch.true.none', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir R');
        asserterror Act28();
        Check('trg.delallnomatch.true.R', '', 'ok:', 'Dialog');
        Seed7();
        Mock.Set('LT IX Ind R');
        asserterror Act28();
        Check('trg.delallnomatch.true.r', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Dir MD');
        asserterror Act28();
        Check('trg.delallnomatch.true.MD', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX Ind MD');
        asserterror Act28();
        Check('trg.delallnomatch.true.md', '', 'TableData 93381 LT IX G Trg Read: AL Language Coverage Tests', 'DB:ClientReadDenied');
        Seed7();
        Mock.Set('LT IX RMD');
        asserterror Act28();
        Check('trg.delallnomatch.true.RMD', '', 'ok:', 'Dialog');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Verify();
    end;

    // Claim: the outcomes of the cells trg.delallempty.* are the ones listed per cell.
    [Test]
    procedure Cells_TrgDelallempty()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Initialize();
        Seed8();
        Mock.Set('LT IX None');
        asserterror Act27();
        Check('trg.delallempty.true.none', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Dir R');
        asserterror Act27();
        Check('trg.delallempty.true.R', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Ind R');
        asserterror Act27();
        Check('trg.delallempty.true.r', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Dir MD');
        asserterror Act27();
        Check('trg.delallempty.true.MD', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX Ind MD');
        asserterror Act27();
        Check('trg.delallempty.true.md', '', 'ok:', 'Dialog');
        Seed8();
        Mock.Set('LT IX RMD');
        asserterror Act27();
        Check('trg.delallempty.true.RMD', '', 'ok:', 'Dialog');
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
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
        Seed.Id := 3;
        Seed.Insert();
    end;

    local procedure Seed2()
    var
        Seed: Record "LT IX G Off";
    begin
        Seed.DeleteAll();
    end;

    local procedure Seed3()
    var
        Seed: Record "LT IX G On";
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
        Seed.Id := 3;
        Seed.Insert();
    end;

    local procedure Seed4()
    var
        Seed: Record "LT IX G On";
    begin
        Seed.DeleteAll();
    end;

    local procedure Seed5()
    var
        Seed: Record "LT IX G Sub";
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
        Seed.Id := 3;
        Seed.Insert();
    end;

    local procedure Seed6()
    var
        Seed: Record "LT IX G Sub";
    begin
        Seed.DeleteAll();
    end;

    local procedure Seed7()
    var
        Seed: Record "LT IX G Trg";
    begin
        Seed.DeleteAll();
        Seed.Id := 1;
        Seed.Insert();
        Seed.Id := 2;
        Seed.Insert();
        Seed.Id := 3;
        Seed.Insert();
    end;

    local procedure Seed8()
    var
        Seed: Record "LT IX G Trg";
    begin
        Seed.DeleteAll();
    end;

    local procedure Act1()
    var
        Row: Record "LT IX G Off";
    begin
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act2()
    var
        Row: Record "LT IX G Off";
    begin
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act3()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act4()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act5()
    var
        Row: Record "LT IX G Off";
    begin
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act6()
    var
        Row: Record "LT IX G Off";
    begin
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act7()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act8()
    var
        Row: Record "LT IX G Off";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act9()
    var
        Row: Record "LT IX G On";
    begin
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act10()
    var
        Row: Record "LT IX G On";
    begin
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act11()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act12()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act13()
    var
        Row: Record "LT IX G On";
    begin
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act14()
    var
        Row: Record "LT IX G On";
    begin
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act15()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act16()
    var
        Row: Record "LT IX G On";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act17()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act18()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act19()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, false);
        Error('ok:');
    end;

    local procedure Act20()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act21()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act22()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act23()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(false);
        Error('ok:');
    end;

    local procedure Act24()
    var
        Row: Record "LT IX G Sub";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act25()
    var
        Row: Record "LT IX G Trg";
    begin
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act26()
    var
        Row: Record "LT IX G Trg";
    begin
        Row.SetRange(Id, 99);
        Row.ModifyAll(Value, 5, true);
        Error('ok:');
    end;

    local procedure Act27()
    var
        Row: Record "LT IX G Trg";
    begin
        Row.DeleteAll(true);
        Error('ok:');
    end;

    local procedure Act28()
    var
        Row: Record "LT IX G Trg";
    begin
        Row.SetRange(Id, 99);
        Row.DeleteAll(true);
        Error('ok:');
    end;
}
