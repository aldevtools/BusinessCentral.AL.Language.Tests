// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Database event writes over a set in filter group 1 (the global group) that is a range with one open end: >=v, <=v, >v, <v,
// v.. or ..v. The writer is a Record variable. The holder of the set is another RecordRef ("other"), an OnAfterLogin subscriber
// ("login") or a second Record variable (the O6 tests). All four global database triggers are on.
// A result is: pre = the set before the write; the event log (event letter and "No.", the RecordRef's filters per group,
// n = Count(), "post" = the same RecordRef after the subscriber changed the set); w = the writer's filters afterwards; set = the
// set afterwards; rows = No.:Qty:Note of the table without the set.
// Measured as a standalone extension on BC 28.5.
// R1 The open range is on the RecordRef of every database event. DeleteAll and ModifyAll change the rows inside it only.
//    Integer, Decimal, Date, Text, Code and a primary key field are alike.
// R2 Insert, Modify, Delete and Rename also write rows outside it.
// R3 (O1_*_login) A set made by an OnAfterLogin subscriber behaves like one made by another variable.
// R4 (O3) The first event sets the range: the first row is still written, all later rows follow the new set. "replace" takes
//    Qty 2..6 back first, "gain" keeps it, so both filters hold.
// R5 (O6) A second variable replaces >=3 by >=3, >=5 or <=4, before the write or in its first event: the last one holds.
codeunit 82404 "LT G1Q Open Range Tests"
{
    Subtype = Test;

    var
        C: Codeunit "LT G1Q Ctx";
        WR: RecordRef;
        Pre: Text;

    [Test]
    procedure O1_IntGe_DeleteAll_other()
    var
        W: Record "LT G1Q T001";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T001", 'IntGe');
        Pre := C.Arm(Database::"LT G1Q T001", 6, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] d4 1[Num: >=4] n5|d5 1[Num: >=4] n4|d6 1[Num: >=4] n3|d7 1[Num: >=4] n2|d8 1[Num: >=4] n1| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntLe_DeleteAll_other()
    var
        W: Record "LT G1Q T002";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T002", 'IntLe');
        Pre := C.Arm(Database::"LT G1Q T002", 6, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Num: <=4] d1 1[Num: <=4] n4|d2 1[Num: <=4] n3|d3 1[Num: <=4] n2|d4 1[Num: <=4] n1| w=0[]1[Num: <=4]2[] set=[Num: <=4] rows=5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGt_DeleteAll_other()
    var
        W: Record "LT G1Q T003";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T003", 'IntGt');
        Pre := C.Arm(Database::"LT G1Q T003", 6, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Num: >4] d5 1[Num: >4] n4|d6 1[Num: >4] n3|d7 1[Num: >4] n2|d8 1[Num: >4] n1| w=0[]1[Num: >4]2[] set=[Num: >4] rows=1:1:0 2:2:0 3:3:0 4:4:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntLt_DeleteAll_other()
    var
        W: Record "LT G1Q T004";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T004", 'IntLt');
        Pre := C.Arm(Database::"LT G1Q T004", 6, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Num: <4] d1 1[Num: <4] n3|d2 1[Num: <4] n2|d3 1[Num: <4] n1| w=0[]1[Num: <4]2[] set=[Num: <4] rows=4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntFrom_DeleteAll_other()
    var
        W: Record "LT G1Q T005";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T005", 'IntFrom');
        Pre := C.Arm(Database::"LT G1Q T005", 6, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Num: 4..] d4 1[Num: 4..] n5|d5 1[Num: 4..] n4|d6 1[Num: 4..] n3|d7 1[Num: 4..] n2|d8 1[Num: 4..] n1| w=0[]1[Num: 4..]2[] set=[Num: 4..] rows=1:1:0 2:2:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntTo_DeleteAll_other()
    var
        W: Record "LT G1Q T006";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T006", 'IntTo');
        Pre := C.Arm(Database::"LT G1Q T006", 6, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Num: ..4] d1 1[Num: ..4] n4|d2 1[Num: ..4] n3|d3 1[Num: ..4] n2|d4 1[Num: ..4] n1| w=0[]1[Num: ..4]2[] set=[Num: ..4] rows=5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DecGe_DeleteAll_other()
    var
        W: Record "LT G1Q T007";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T007", 'DecGe');
        Pre := C.Arm(Database::"LT G1Q T007", 16, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dec: >=4.5] d4 1[Dec: >=4.5] n5|d5 1[Dec: >=4.5] n4|d6 1[Dec: >=4.5] n3|d7 1[Dec: >=4.5] n2|d8 1[Dec: >=4.5] n1| w=0[]1[Dec: >=4.5]2[] set=[Dec: >=4.5] rows=1:1:0 2:2:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DecLe_DeleteAll_other()
    var
        W: Record "LT G1Q T008";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T008", 'DecLe');
        Pre := C.Arm(Database::"LT G1Q T008", 16, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dec: <=4.5] d1 1[Dec: <=4.5] n4|d2 1[Dec: <=4.5] n3|d3 1[Dec: <=4.5] n2|d4 1[Dec: <=4.5] n1| w=0[]1[Dec: <=4.5]2[] set=[Dec: <=4.5] rows=5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DecGt_DeleteAll_other()
    var
        W: Record "LT G1Q T009";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T009", 'DecGt');
        Pre := C.Arm(Database::"LT G1Q T009", 16, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dec: >4.5] d5 1[Dec: >4.5] n4|d6 1[Dec: >4.5] n3|d7 1[Dec: >4.5] n2|d8 1[Dec: >4.5] n1| w=0[]1[Dec: >4.5]2[] set=[Dec: >4.5] rows=1:1:0 2:2:0 3:3:0 4:4:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DecLt_DeleteAll_other()
    var
        W: Record "LT G1Q T010";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T010", 'DecLt');
        Pre := C.Arm(Database::"LT G1Q T010", 16, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dec: <4.5] d1 1[Dec: <4.5] n3|d2 1[Dec: <4.5] n2|d3 1[Dec: <4.5] n1| w=0[]1[Dec: <4.5]2[] set=[Dec: <4.5] rows=4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DecFrom_DeleteAll_other()
    var
        W: Record "LT G1Q T011";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T011", 'DecFrom');
        Pre := C.Arm(Database::"LT G1Q T011", 16, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dec: 4.5..] d4 1[Dec: 4.5..] n5|d5 1[Dec: 4.5..] n4|d6 1[Dec: 4.5..] n3|d7 1[Dec: 4.5..] n2|d8 1[Dec: 4.5..] n1| w=0[]1[Dec: 4.5..]2[] set=[Dec: 4.5..] rows=1:1:0 2:2:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DecTo_DeleteAll_other()
    var
        W: Record "LT G1Q T012";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T012", 'DecTo');
        Pre := C.Arm(Database::"LT G1Q T012", 16, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dec: ..4.5] d1 1[Dec: ..4.5] n4|d2 1[Dec: ..4.5] n3|d3 1[Dec: ..4.5] n2|d4 1[Dec: ..4.5] n1| w=0[]1[Dec: ..4.5]2[] set=[Dec: ..4.5] rows=5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DateGe_DeleteAll_other()
    var
        W: Record "LT G1Q T013";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T013", 'DateGe');
        Pre := C.Arm(Database::"LT G1Q T013", 11, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dt: >=02/05/26] d5 1[Dt: >=02/05/26] n3|d7 1[Dt: >=02/05/26] n2|d8 1[Dt: >=02/05/26] n1| w=0[]1[Dt: >=02/05/26]2[] set=[Dt: >=02/05/26] rows=1:1:0 2:2:0 3:3:0 4:4:0 6:6:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DateLe_DeleteAll_other()
    var
        W: Record "LT G1Q T014";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T014", 'DateLe');
        Pre := C.Arm(Database::"LT G1Q T014", 11, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dt: <=02/05/26] d1 1[Dt: <=02/05/26] n6|d2 1[Dt: <=02/05/26] n5|d3 1[Dt: <=02/05/26] n4|d4 1[Dt: <=02/05/26] n3|d5 1[Dt: <=02/05/26] n2|d6 1[Dt: <=02/05/26] n1| w=0[]1[Dt: <=02/05/26]2[] set=[Dt: <=02/05/26] rows=7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DateGt_DeleteAll_other()
    var
        W: Record "LT G1Q T015";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T015", 'DateGt');
        Pre := C.Arm(Database::"LT G1Q T015", 11, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dt: >02/05/26] d7 1[Dt: >02/05/26] n2|d8 1[Dt: >02/05/26] n1| w=0[]1[Dt: >02/05/26]2[] set=[Dt: >02/05/26] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DateLt_DeleteAll_other()
    var
        W: Record "LT G1Q T016";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T016", 'DateLt');
        Pre := C.Arm(Database::"LT G1Q T016", 11, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dt: <02/05/26] d1 1[Dt: <02/05/26] n5|d2 1[Dt: <02/05/26] n4|d3 1[Dt: <02/05/26] n3|d4 1[Dt: <02/05/26] n2|d6 1[Dt: <02/05/26] n1| w=0[]1[Dt: <02/05/26]2[] set=[Dt: <02/05/26] rows=5:5:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DateFrom_DeleteAll_other()
    var
        W: Record "LT G1Q T017";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T017", 'DateFrom');
        Pre := C.Arm(Database::"LT G1Q T017", 11, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dt: 02/05/26..] d5 1[Dt: 02/05/26..] n3|d7 1[Dt: 02/05/26..] n2|d8 1[Dt: 02/05/26..] n1| w=0[]1[Dt: 02/05/26..]2[] set=[Dt: 02/05/26..] rows=1:1:0 2:2:0 3:3:0 4:4:0 6:6:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_DateTo_DeleteAll_other()
    var
        W: Record "LT G1Q T018";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T018", 'DateTo');
        Pre := C.Arm(Database::"LT G1Q T018", 11, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Dt: ..02/05/26] d1 1[Dt: ..02/05/26] n6|d2 1[Dt: ..02/05/26] n5|d3 1[Dt: ..02/05/26] n4|d4 1[Dt: ..02/05/26] n3|d5 1[Dt: ..02/05/26] n2|d6 1[Dt: ..02/05/26] n1| w=0[]1[Dt: ..02/05/26]2[] set=[Dt: ..02/05/26] rows=7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_TxtGe_DeleteAll_other()
    var
        W: Record "LT G1Q T019";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T019", 'TxtGe');
        Pre := C.Arm(Database::"LT G1Q T019", 5, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Txt: >=x5] d1 1[Txt: >=x5] n7|d2 1[Txt: >=x5] n6|d4 1[Txt: >=x5] n5|d5 1[Txt: >=x5] n4|d6 1[Txt: >=x5] n3|d7 1[Txt: >=x5] n2|d8 1[Txt: >=x5] n1| w=0[]1[Txt: >=x5]2[] set=[Txt: >=x5] rows=3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_TxtLe_DeleteAll_other()
    var
        W: Record "LT G1Q T020";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T020", 'TxtLe');
        Pre := C.Arm(Database::"LT G1Q T020", 5, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Txt: <=x5] d3 1[Txt: <=x5] n2|d5 1[Txt: <=x5] n1| w=0[]1[Txt: <=x5]2[] set=[Txt: <=x5] rows=1:1:0 2:2:0 4:4:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_TxtGt_DeleteAll_other()
    var
        W: Record "LT G1Q T021";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T021", 'TxtGt');
        Pre := C.Arm(Database::"LT G1Q T021", 5, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Txt: >x5] d1 1[Txt: >x5] n6|d2 1[Txt: >x5] n5|d4 1[Txt: >x5] n4|d6 1[Txt: >x5] n3|d7 1[Txt: >x5] n2|d8 1[Txt: >x5] n1| w=0[]1[Txt: >x5]2[] set=[Txt: >x5] rows=3:3:0 5:5:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_TxtLt_DeleteAll_other()
    var
        W: Record "LT G1Q T022";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T022", 'TxtLt');
        Pre := C.Arm(Database::"LT G1Q T022", 5, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Txt: <x5] d3 1[Txt: <x5] n1| w=0[]1[Txt: <x5]2[] set=[Txt: <x5] rows=1:1:0 2:2:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_TxtFrom_DeleteAll_other()
    var
        W: Record "LT G1Q T023";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T023", 'TxtFrom');
        Pre := C.Arm(Database::"LT G1Q T023", 5, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Txt: x5..] d1 1[Txt: x5..] n7|d2 1[Txt: x5..] n6|d4 1[Txt: x5..] n5|d5 1[Txt: x5..] n4|d6 1[Txt: x5..] n3|d7 1[Txt: x5..] n2|d8 1[Txt: x5..] n1| w=0[]1[Txt: x5..]2[] set=[Txt: x5..] rows=3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_TxtTo_DeleteAll_other()
    var
        W: Record "LT G1Q T024";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T024", 'TxtTo');
        Pre := C.Arm(Database::"LT G1Q T024", 5, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Txt: ..x5] d3 1[Txt: ..x5] n2|d5 1[Txt: ..x5] n1| w=0[]1[Txt: ..x5]2[] set=[Txt: ..x5] rows=1:1:0 2:2:0 4:4:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_CodGe_DeleteAll_other()
    var
        W: Record "LT G1Q T025";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T025", 'CodGe');
        Pre := C.Arm(Database::"LT G1Q T025", 4, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Cd: >=A5] d1 1[Cd: >=A5] n7|d2 1[Cd: >=A5] n6|d4 1[Cd: >=A5] n5|d5 1[Cd: >=A5] n4|d6 1[Cd: >=A5] n3|d7 1[Cd: >=A5] n2|d8 1[Cd: >=A5] n1| w=0[]1[Cd: >=A5]2[] set=[Cd: >=A5] rows=3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_CodLe_DeleteAll_other()
    var
        W: Record "LT G1Q T026";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T026", 'CodLe');
        Pre := C.Arm(Database::"LT G1Q T026", 4, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Cd: <=A5] d3 1[Cd: <=A5] n2|d5 1[Cd: <=A5] n1| w=0[]1[Cd: <=A5]2[] set=[Cd: <=A5] rows=1:1:0 2:2:0 4:4:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_CodGt_DeleteAll_other()
    var
        W: Record "LT G1Q T027";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T027", 'CodGt');
        Pre := C.Arm(Database::"LT G1Q T027", 4, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Cd: >A5] d1 1[Cd: >A5] n6|d2 1[Cd: >A5] n5|d4 1[Cd: >A5] n4|d6 1[Cd: >A5] n3|d7 1[Cd: >A5] n2|d8 1[Cd: >A5] n1| w=0[]1[Cd: >A5]2[] set=[Cd: >A5] rows=3:3:0 5:5:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_CodLt_DeleteAll_other()
    var
        W: Record "LT G1Q T028";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T028", 'CodLt');
        Pre := C.Arm(Database::"LT G1Q T028", 4, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Cd: <A5] d3 1[Cd: <A5] n1| w=0[]1[Cd: <A5]2[] set=[Cd: <A5] rows=1:1:0 2:2:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_CodFrom_DeleteAll_other()
    var
        W: Record "LT G1Q T029";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T029", 'CodFrom');
        Pre := C.Arm(Database::"LT G1Q T029", 4, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Cd: A5..] d1 1[Cd: A5..] n7|d2 1[Cd: A5..] n6|d4 1[Cd: A5..] n5|d5 1[Cd: A5..] n4|d6 1[Cd: A5..] n3|d7 1[Cd: A5..] n2|d8 1[Cd: A5..] n1| w=0[]1[Cd: A5..]2[] set=[Cd: A5..] rows=3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_CodTo_DeleteAll_other()
    var
        W: Record "LT G1Q T030";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T030", 'CodTo');
        Pre := C.Arm(Database::"LT G1Q T030", 4, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Cd: ..A5] d3 1[Cd: ..A5] n2|d5 1[Cd: ..A5] n1| w=0[]1[Cd: ..A5]2[] set=[Cd: ..A5] rows=1:1:0 2:2:0 4:4:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_KeyGe_DeleteAll_other()
    var
        W: Record "LT G1Q T031";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T031", 'KeyGe');
        Pre := C.Arm(Database::"LT G1Q T031", 1, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[No.: >=5] d5 1[No.: >=5] n4|d6 1[No.: >=5] n3|d7 1[No.: >=5] n2|d8 1[No.: >=5] n1| w=0[]1[No.: >=5]2[] set=[No.: >=5] rows=1:1:0 2:2:0 3:3:0 4:4:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_KeyLe_DeleteAll_other()
    var
        W: Record "LT G1Q T032";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T032", 'KeyLe');
        Pre := C.Arm(Database::"LT G1Q T032", 1, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[No.: <=5] d1 1[No.: <=5] n5|d2 1[No.: <=5] n4|d3 1[No.: <=5] n3|d4 1[No.: <=5] n2|d5 1[No.: <=5] n1| w=0[]1[No.: <=5]2[] set=[No.: <=5] rows=6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_KeyGt_DeleteAll_other()
    var
        W: Record "LT G1Q T033";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T033", 'KeyGt');
        Pre := C.Arm(Database::"LT G1Q T033", 1, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[No.: >5] d6 1[No.: >5] n3|d7 1[No.: >5] n2|d8 1[No.: >5] n1| w=0[]1[No.: >5]2[] set=[No.: >5] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_KeyLt_DeleteAll_other()
    var
        W: Record "LT G1Q T034";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T034", 'KeyLt');
        Pre := C.Arm(Database::"LT G1Q T034", 1, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[No.: <5] d1 1[No.: <5] n4|d2 1[No.: <5] n3|d3 1[No.: <5] n2|d4 1[No.: <5] n1| w=0[]1[No.: <5]2[] set=[No.: <5] rows=5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_KeyFrom_DeleteAll_other()
    var
        W: Record "LT G1Q T035";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T035", 'KeyFrom');
        Pre := C.Arm(Database::"LT G1Q T035", 1, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[No.: 5..] d5 1[No.: 5..] n4|d6 1[No.: 5..] n3|d7 1[No.: 5..] n2|d8 1[No.: 5..] n1| w=0[]1[No.: 5..]2[] set=[No.: 5..] rows=1:1:0 2:2:0 3:3:0 4:4:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_KeyTo_DeleteAll_other()
    var
        W: Record "LT G1Q T036";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T036", 'KeyTo');
        Pre := C.Arm(Database::"LT G1Q T036", 1, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[No.: ..5] d1 1[No.: ..5] n5|d2 1[No.: ..5] n4|d3 1[No.: ..5] n3|d4 1[No.: ..5] n2|d5 1[No.: ..5] n1| w=0[]1[No.: ..5]2[] set=[No.: ..5] rows=6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_Insert_other()
    var
        W: Record "LT G1Q T037";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T037", 'IntGe');
        Pre := C.Arm(Database::"LT G1Q T037", 6, '', '');
        W.Init(); W."No." := '9a'; W.Qty := 3; W.Num := 3; W.Insert(true);
        W.Init(); W."No." := '9b'; W.Qty := 9; W.Num := 9; W.Insert(true);
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] i9A 1[Num: >=4] n5|i9B 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 9A:3:0 9B:9:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_Modify_other()
    var
        W: Record "LT G1Q T038";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T038", 'IntGe');
        Pre := C.Arm(Database::"LT G1Q T038", 6, '', '');
        if W.Get('2') then begin W.Note := 7; W.Modify(true); end;
        if W.Get('3') then begin W.Note := 7; W.Modify(true); end;
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] m2 1[Num: >=4] n5|m3 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:7 3:3:7 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_Delete_other()
    var
        W: Record "LT G1Q T039";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T039", 'IntGe');
        Pre := C.Arm(Database::"LT G1Q T039", 6, '', '');
        if W.Get('2') then W.Delete(true);
        if W.Get('3') then W.Delete(true);
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] d2 1[Num: >=4] n5|d3 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_Rename_other()
    var
        W: Record "LT G1Q T040";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T040", 'IntGe');
        Pre := C.Arm(Database::"LT G1Q T040", 6, '', '');
        if W.Get('2') then W.Rename('12');
        if W.Get('3') then W.Rename('13');
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] r12 1[Num: >=4] n5|x2 1[Num: >=4] n5|r13 1[Num: >=4] n5|x3 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 12:2:0 13:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_ModifyAll_other()
    var
        W: Record "LT G1Q T041";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T041", 'IntGe');
        Pre := C.Arm(Database::"LT G1Q T041", 6, '', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] m4 1[Num: >=4] n5|m5 1[Num: >=4] n5|m6 1[Num: >=4] n5|m7 1[Num: >=4] n5|m8 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:0 3:3:0 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_Insert_login()
    var
        W: Record "LT G1Q T042";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        Pre := C.Arm(Database::"LT G1Q T042", 6, '', '');
        W.Init(); W."No." := '9a'; W.Qty := 3; W.Num := 3; W.Insert(true);
        W.Init(); W."No." := '9b'; W.Qty := 9; W.Num := 9; W.Insert(true);
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] i9A 1[Num: >=4] n5|i9B 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 9A:3:0 9B:9:0 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_ModifyAll_login()
    var
        W: Record "LT G1Q T043";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        Pre := C.Arm(Database::"LT G1Q T043", 6, '', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] m4 1[Num: >=4] n5|m5 1[Num: >=4] n5|m6 1[Num: >=4] n5|m7 1[Num: >=4] n5|m8 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:0 3:3:0 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O1_IntGe_DeleteAll_login()
    var
        W: Record "LT G1Q T044";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        Pre := C.Arm(Database::"LT G1Q T044", 6, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Num: >=4] d4 1[Num: >=4] n5|d5 1[Num: >=4] n4|d6 1[Num: >=4] n3|d7 1[Num: >=4] n2|d8 1[Num: >=4] n1| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_IntGe_ModifyAll_replace()
    var
        W: Record "LT G1Q T045";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T045", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T045", 6, 'IntGe', 'replace');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Num: >=4] n5|m4 1[Num: >=4] n5|m5 1[Num: >=4] n5|m6 1[Num: >=4] n5|m7 1[Num: >=4] n5|m8 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O3_IntGe_ModifyAll_gain()
    var
        W: Record "LT G1Q T046";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T046", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T046", 6, 'IntGe', 'gain');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Qty: 2..6, Num: >=4] n3|m4 1[Qty: 2..6, Num: >=4] n3|m5 1[Qty: 2..6, Num: >=4] n3|m6 1[Qty: 2..6, Num: >=4] n3| w=0[]1[Qty: 2..6, Num: >=4]2[] set=[Qty: 2..6, Num: >=4] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_IntGe_DeleteAll_replace()
    var
        W: Record "LT G1Q T047";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T047", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T047", 6, 'IntGe', 'replace');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Num: >=4] n5|d4 1[Num: >=4] n5|d5 1[Num: >=4] n4|d6 1[Num: >=4] n3|d7 1[Num: >=4] n2|d8 1[Num: >=4] n1| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_IntGe_DeleteAll_gain()
    var
        W: Record "LT G1Q T048";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T048", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T048", 6, 'IntGe', 'gain');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Qty: 2..6, Num: >=4] n3|d4 1[Qty: 2..6, Num: >=4] n3|d5 1[Qty: 2..6, Num: >=4] n2|d6 1[Qty: 2..6, Num: >=4] n1| w=0[]1[Qty: 2..6, Num: >=4]2[] set=[Qty: 2..6, Num: >=4] rows=1:1:0 3:3:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_DecGe_ModifyAll_replace()
    var
        W: Record "LT G1Q T049";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T049", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T049", 16, 'DecGe', 'replace');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Dec: >=4.5] n5|m4 1[Dec: >=4.5] n5|m5 1[Dec: >=4.5] n5|m6 1[Dec: >=4.5] n5|m7 1[Dec: >=4.5] n5|m8 1[Dec: >=4.5] n5| w=0[]1[Dec: >=4.5]2[] set=[Dec: >=4.5] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O3_DecGe_ModifyAll_gain()
    var
        W: Record "LT G1Q T050";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T050", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T050", 16, 'DecGe', 'gain');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Qty: 2..6, Dec: >=4.5] n3|m4 1[Qty: 2..6, Dec: >=4.5] n3|m5 1[Qty: 2..6, Dec: >=4.5] n3|m6 1[Qty: 2..6, Dec: >=4.5] n3| w=0[]1[Qty: 2..6, Dec: >=4.5]2[] set=[Qty: 2..6, Dec: >=4.5] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_DecGe_DeleteAll_replace()
    var
        W: Record "LT G1Q T051";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T051", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T051", 16, 'DecGe', 'replace');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Dec: >=4.5] n5|d4 1[Dec: >=4.5] n5|d5 1[Dec: >=4.5] n4|d6 1[Dec: >=4.5] n3|d7 1[Dec: >=4.5] n2|d8 1[Dec: >=4.5] n1| w=0[]1[Dec: >=4.5]2[] set=[Dec: >=4.5] rows=1:1:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_DecGe_DeleteAll_gain()
    var
        W: Record "LT G1Q T052";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T052", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T052", 16, 'DecGe', 'gain');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Qty: 2..6, Dec: >=4.5] n3|d4 1[Qty: 2..6, Dec: >=4.5] n3|d5 1[Qty: 2..6, Dec: >=4.5] n2|d6 1[Qty: 2..6, Dec: >=4.5] n1| w=0[]1[Qty: 2..6, Dec: >=4.5]2[] set=[Qty: 2..6, Dec: >=4.5] rows=1:1:0 3:3:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_DateGe_ModifyAll_replace()
    var
        W: Record "LT G1Q T053";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T053", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T053", 11, 'DateGe', 'replace');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Dt: >=02/05/26] n3|m5 1[Dt: >=02/05/26] n3|m7 1[Dt: >=02/05/26] n3|m8 1[Dt: >=02/05/26] n3| w=0[]1[Dt: >=02/05/26]2[] set=[Dt: >=02/05/26] rows=1:1:0 2:2:30 3:3:0 4:4:0 5:5:30 6:6:0 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O3_DateGe_ModifyAll_gain()
    var
        W: Record "LT G1Q T054";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T054", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T054", 11, 'DateGe', 'gain');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Qty: 2..6, Dt: >=02/05/26] n1|m5 1[Qty: 2..6, Dt: >=02/05/26] n1| w=0[]1[Qty: 2..6, Dt: >=02/05/26]2[] set=[Qty: 2..6, Dt: >=02/05/26] rows=1:1:0 2:2:30 3:3:0 4:4:0 5:5:30 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_DateGe_DeleteAll_replace()
    var
        W: Record "LT G1Q T055";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T055", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T055", 11, 'DateGe', 'replace');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Dt: >=02/05/26] n3|d5 1[Dt: >=02/05/26] n3|d7 1[Dt: >=02/05/26] n2|d8 1[Dt: >=02/05/26] n1| w=0[]1[Dt: >=02/05/26]2[] set=[Dt: >=02/05/26] rows=1:1:0 3:3:0 4:4:0 6:6:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_DateGe_DeleteAll_gain()
    var
        W: Record "LT G1Q T056";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T056", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T056", 11, 'DateGe', 'gain');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Qty: 2..6, Dt: >=02/05/26] n1|d5 1[Qty: 2..6, Dt: >=02/05/26] n1| w=0[]1[Qty: 2..6, Dt: >=02/05/26]2[] set=[Qty: 2..6, Dt: >=02/05/26] rows=1:1:0 3:3:0 4:4:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_TxtGe_ModifyAll_replace()
    var
        W: Record "LT G1Q T057";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T057", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T057", 5, 'TxtGe', 'replace');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Txt: >=x5] n7|m4 1[Txt: >=x5] n7|m5 1[Txt: >=x5] n7|m6 1[Txt: >=x5] n7|m7 1[Txt: >=x5] n7|m8 1[Txt: >=x5] n7| w=0[]1[Txt: >=x5]2[] set=[Txt: >=x5] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O3_TxtGe_ModifyAll_gain()
    var
        W: Record "LT G1Q T058";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T058", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T058", 5, 'TxtGe', 'gain');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Qty: 2..6, Txt: >=x5] n4|m4 1[Qty: 2..6, Txt: >=x5] n4|m5 1[Qty: 2..6, Txt: >=x5] n4|m6 1[Qty: 2..6, Txt: >=x5] n4| w=0[]1[Qty: 2..6, Txt: >=x5]2[] set=[Qty: 2..6, Txt: >=x5] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_TxtGe_DeleteAll_replace()
    var
        W: Record "LT G1Q T059";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T059", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T059", 5, 'TxtGe', 'replace');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Txt: >=x5] n7|d4 1[Txt: >=x5] n6|d5 1[Txt: >=x5] n5|d6 1[Txt: >=x5] n4|d7 1[Txt: >=x5] n3|d8 1[Txt: >=x5] n2| w=0[]1[Txt: >=x5]2[] set=[Txt: >=x5] rows=1:1:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_TxtGe_DeleteAll_gain()
    var
        W: Record "LT G1Q T060";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T060", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T060", 5, 'TxtGe', 'gain');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Qty: 2..6, Txt: >=x5] n4|d4 1[Qty: 2..6, Txt: >=x5] n3|d5 1[Qty: 2..6, Txt: >=x5] n2|d6 1[Qty: 2..6, Txt: >=x5] n1| w=0[]1[Qty: 2..6, Txt: >=x5]2[] set=[Qty: 2..6, Txt: >=x5] rows=1:1:0 3:3:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_CodGe_ModifyAll_replace()
    var
        W: Record "LT G1Q T061";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T061", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T061", 4, 'CodGe', 'replace');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Cd: >=A5] n7|m4 1[Cd: >=A5] n7|m5 1[Cd: >=A5] n7|m6 1[Cd: >=A5] n7|m7 1[Cd: >=A5] n7|m8 1[Cd: >=A5] n7| w=0[]1[Cd: >=A5]2[] set=[Cd: >=A5] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O3_CodGe_ModifyAll_gain()
    var
        W: Record "LT G1Q T062";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T062", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T062", 4, 'CodGe', 'gain');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Qty: 2..6, Cd: >=A5] n4|m4 1[Qty: 2..6, Cd: >=A5] n4|m5 1[Qty: 2..6, Cd: >=A5] n4|m6 1[Qty: 2..6, Cd: >=A5] n4| w=0[]1[Qty: 2..6, Cd: >=A5]2[] set=[Qty: 2..6, Cd: >=A5] rows=1:1:0 2:2:30 3:3:0 4:4:30 5:5:30 6:6:30 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_CodGe_DeleteAll_replace()
    var
        W: Record "LT G1Q T063";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T063", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T063", 4, 'CodGe', 'replace');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Cd: >=A5] n7|d4 1[Cd: >=A5] n6|d5 1[Cd: >=A5] n5|d6 1[Cd: >=A5] n4|d7 1[Cd: >=A5] n3|d8 1[Cd: >=A5] n2| w=0[]1[Cd: >=A5]2[] set=[Cd: >=A5] rows=1:1:0 3:3:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_CodGe_DeleteAll_gain()
    var
        W: Record "LT G1Q T064";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T064", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T064", 4, 'CodGe', 'gain');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Qty: 2..6, Cd: >=A5] n4|d4 1[Qty: 2..6, Cd: >=A5] n3|d5 1[Qty: 2..6, Cd: >=A5] n2|d6 1[Qty: 2..6, Cd: >=A5] n1| w=0[]1[Qty: 2..6, Cd: >=A5]2[] set=[Qty: 2..6, Cd: >=A5] rows=1:1:0 3:3:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_KeyGe_ModifyAll_replace()
    var
        W: Record "LT G1Q T065";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T065", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T065", 1, 'KeyGe', 'replace');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[No.: >=5] n4|m5 1[No.: >=5] n4|m6 1[No.: >=5] n4|m7 1[No.: >=5] n4|m8 1[No.: >=5] n4| w=0[]1[No.: >=5]2[] set=[No.: >=5] rows=1:1:0 2:2:30 3:3:0 4:4:0 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O3_KeyGe_ModifyAll_gain()
    var
        W: Record "LT G1Q T066";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T066", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T066", 1, 'KeyGe', 'gain');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[No.: >=5, Qty: 2..6] n2|m5 1[No.: >=5, Qty: 2..6] n2|m6 1[No.: >=5, Qty: 2..6] n2| w=0[]1[No.: >=5, Qty: 2..6]2[] set=[No.: >=5, Qty: 2..6] rows=1:1:0 2:2:30 3:3:0 4:4:0 5:5:30 6:6:30 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_KeyGe_DeleteAll_replace()
    var
        W: Record "LT G1Q T067";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T067", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T067", 1, 'KeyGe', 'replace');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[No.: >=5] n4|d5 1[No.: >=5] n4|d6 1[No.: >=5] n3|d7 1[No.: >=5] n2|d8 1[No.: >=5] n1| w=0[]1[No.: >=5]2[] set=[No.: >=5] rows=1:1:0 3:3:0 4:4:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_KeyGe_DeleteAll_gain()
    var
        W: Record "LT G1Q T068";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T068", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T068", 1, 'KeyGe', 'gain');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[No.: >=5, Qty: 2..6] n2|d5 1[No.: >=5, Qty: 2..6] n2|d6 1[No.: >=5, Qty: 2..6] n1| w=0[]1[No.: >=5, Qty: 2..6]2[] set=[No.: >=5, Qty: 2..6] rows=1:1:0 3:3:0 4:4:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_IntGe_Insert_replace()
    var
        W: Record "LT G1Q T069";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T069", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T069", 6, 'IntGe', 'replace');
        W.Init(); W."No." := '9a'; W.Qty := 3; W.Num := 3; W.Insert(true);
        W.Init(); W."No." := '9b'; W.Qty := 9; W.Num := 9; W.Insert(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] i9A 1[Qty: 2..6] n5|post i9A 1[Num: >=4] n5|i9B 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 9A:3:0 9B:9:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_IntGe_Modify_replace()
    var
        W: Record "LT G1Q T070";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T070", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T070", 6, 'IntGe', 'replace');
        if W.Get('2') then begin W.Note := 7; W.Modify(true); end;
        if W.Get('3') then begin W.Note := 7; W.Modify(true); end;
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] m2 1[Qty: 2..6] n5|post m2 1[Num: >=4] n5|m3 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 2:2:7 3:3:7 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O3_IntGe_Delete_replace()
    var
        W: Record "LT G1Q T071";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        C.Hold(Database::"LT G1Q T071", 'Range26');
        Pre := C.Arm(Database::"LT G1Q T071", 6, 'IntGe', 'replace');
        if W.Get('2') then W.Delete(true);
        if W.Get('3') then W.Delete(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: 2..6] d2 1[Qty: 2..6] n5|post d2 1[Num: >=4] n5|d3 1[Num: >=4] n5| w=0[]1[Num: >=4]2[] set=[Num: >=4] rows=1:1:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q3_ModifyAll_before()
    var
        W: Record "LT G1Q T072";
        R1: Record "LT G1Q T072";
        R2: Record "LT G1Q T072";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '>=3'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T072", 2, '', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] m3 1[Qty: >=3] n6|m4 1[Qty: >=3] n6|m5 1[Qty: >=3] n6|m6 1[Qty: >=3] n6|m7 1[Qty: >=3] n6|m8 1[Qty: >=3] n6| w=0[]1[Qty: >=3]2[] set=[Qty: >=3] rows=1:1:0 2:2:0 3:3:30 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q3_ModifyAll_event()
    var
        W: Record "LT G1Q T073";
        R1: Record "LT G1Q T073";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T073", 2, 'Q3', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] m3 1[Qty: >=3] n6|post m3 1[Qty: >=3] n6|m4 1[Qty: >=3] n6|m5 1[Qty: >=3] n6|m6 1[Qty: >=3] n6|m7 1[Qty: >=3] n6|m8 1[Qty: >=3] n6| w=0[]1[Qty: >=3]2[] set=[Qty: >=3] rows=1:1:0 2:2:0 3:3:30 4:4:30 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q3_DeleteAll_before()
    var
        W: Record "LT G1Q T074";
        R1: Record "LT G1Q T074";
        R2: Record "LT G1Q T074";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '>=3'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T074", 2, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] d3 1[Qty: >=3] n6|d4 1[Qty: >=3] n5|d5 1[Qty: >=3] n4|d6 1[Qty: >=3] n3|d7 1[Qty: >=3] n2|d8 1[Qty: >=3] n1| w=0[]1[Qty: >=3]2[] set=[Qty: >=3] rows=1:1:0 2:2:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q3_DeleteAll_event()
    var
        W: Record "LT G1Q T075";
        R1: Record "LT G1Q T075";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T075", 2, 'Q3', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] d3 1[Qty: >=3] n6|post d3 1[Qty: >=3] n6|d4 1[Qty: >=3] n5|d5 1[Qty: >=3] n4|d6 1[Qty: >=3] n3|d7 1[Qty: >=3] n2|d8 1[Qty: >=3] n1| w=0[]1[Qty: >=3]2[] set=[Qty: >=3] rows=1:1:0 2:2:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q5_ModifyAll_before()
    var
        W: Record "LT G1Q T076";
        R1: Record "LT G1Q T076";
        R2: Record "LT G1Q T076";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '>=5'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T076", 2, '', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=5] m5 1[Qty: >=5] n4|m6 1[Qty: >=5] n4|m7 1[Qty: >=5] n4|m8 1[Qty: >=5] n4| w=0[]1[Qty: >=5]2[] set=[Qty: >=5] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q5_ModifyAll_event()
    var
        W: Record "LT G1Q T077";
        R1: Record "LT G1Q T077";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T077", 2, 'Q5', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] m3 1[Qty: >=3] n6|post m3 1[Qty: >=5] n4|m5 1[Qty: >=5] n4|m6 1[Qty: >=5] n4|m7 1[Qty: >=5] n4|m8 1[Qty: >=5] n4| w=0[]1[Qty: >=5]2[] set=[Qty: >=5] rows=1:1:0 2:2:0 3:3:30 4:4:0 5:5:30 6:6:30 7:7:30 8:8:30 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q5_DeleteAll_before()
    var
        W: Record "LT G1Q T078";
        R1: Record "LT G1Q T078";
        R2: Record "LT G1Q T078";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '>=5'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T078", 2, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=5] d5 1[Qty: >=5] n4|d6 1[Qty: >=5] n3|d7 1[Qty: >=5] n2|d8 1[Qty: >=5] n1| w=0[]1[Qty: >=5]2[] set=[Qty: >=5] rows=1:1:0 2:2:0 3:3:0 4:4:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q5_DeleteAll_event()
    var
        W: Record "LT G1Q T079";
        R1: Record "LT G1Q T079";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T079", 2, 'Q5', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] d3 1[Qty: >=3] n6|post d3 1[Qty: >=5] n4|d5 1[Qty: >=5] n4|d6 1[Qty: >=5] n3|d7 1[Qty: >=5] n2|d8 1[Qty: >=5] n1| w=0[]1[Qty: >=5]2[] set=[Qty: >=5] rows=1:1:0 2:2:0 4:4:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_ModifyAll_before()
    var
        W: Record "LT G1Q T080";
        R1: Record "LT G1Q T080";
        R2: Record "LT G1Q T080";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '<=4'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T080", 2, '', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: <=4] m1 1[Qty: <=4] n4|m2 1[Qty: <=4] n4|m3 1[Qty: <=4] n4|m4 1[Qty: <=4] n4| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=1:1:30 2:2:30 3:3:30 4:4:30 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_ModifyAll_event()
    var
        W: Record "LT G1Q T081";
        R1: Record "LT G1Q T081";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T081", 2, 'Q4', '');
        W.ModifyAll(Note, 30, true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] m3 1[Qty: >=3] n6|post m3 1[Qty: <=4] n4|m4 1[Qty: <=4] n4| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=1:1:0 2:2:0 3:3:30 4:4:30 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_DeleteAll_before()
    var
        W: Record "LT G1Q T082";
        R1: Record "LT G1Q T082";
        R2: Record "LT G1Q T082";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '<=4'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T082", 2, '', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: <=4] d1 1[Qty: <=4] n4|d2 1[Qty: <=4] n3|d3 1[Qty: <=4] n2|d4 1[Qty: <=4] n1| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_DeleteAll_event()
    var
        W: Record "LT G1Q T083";
        R1: Record "LT G1Q T083";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T083", 2, 'Q4', '');
        W.DeleteAll(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: >=3] d3 1[Qty: >=3] n6|post d3 1[Qty: <=4] n4|d4 1[Qty: <=4] n3| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=1:1:0 2:2:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_Insert_before()
    var
        W: Record "LT G1Q T084";
        R1: Record "LT G1Q T084";
        R2: Record "LT G1Q T084";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '<=4'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T084", 2, '', '');
        W.Init(); W."No." := '9a'; W.Qty := 3; W.Insert(true);
        W.Init(); W."No." := '9b'; W.Qty := 9; W.Insert(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: <=4] i9A 1[Qty: <=4] n4|i9B 1[Qty: <=4] n5| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=1:1:0 2:2:0 3:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 9A:3:0 9B:9:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_Modify_before()
    var
        W: Record "LT G1Q T085";
        R1: Record "LT G1Q T085";
        R2: Record "LT G1Q T085";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '<=4'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T085", 2, '', '');
        if W.Get('2') then begin W.Note := 7; W.Modify(true); end;
        if W.Get('3') then begin W.Note := 7; W.Modify(true); end;
        WR.GetTable(W);
        C.Check('pre=[Qty: <=4] m2 1[Qty: <=4] n4|m3 1[Qty: <=4] n4| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=1:1:0 2:2:7 3:3:7 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_Delete_before()
    var
        W: Record "LT G1Q T086";
        R1: Record "LT G1Q T086";
        R2: Record "LT G1Q T086";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '<=4'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T086", 2, '', '');
        if W.Get('2') then W.Delete(true);
        if W.Get('3') then W.Delete(true);
        WR.GetTable(W);
        C.Check('pre=[Qty: <=4] d2 1[Qty: <=4] n4|d3 1[Qty: <=4] n3| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=1:1:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;

    [Test]
    procedure O6_Q4_Rename_before()
    var
        W: Record "LT G1Q T087";
        R1: Record "LT G1Q T087";
        R2: Record "LT G1Q T087";
    begin
        W."No." := '0'; W.Insert(); W.Delete(); Clear(W);
        R1.FilterGroup(1); R1.SetFilter(Qty, '>=3'); R1.FilterGroup(0);
        R2.FilterGroup(1); R2.SetFilter(Qty, '<=4'); R2.FilterGroup(0);
        Pre := C.Arm(Database::"LT G1Q T087", 2, '', '');
        if W.Get('2') then W.Rename('12');
        if W.Get('3') then W.Rename('13');
        WR.GetTable(W);
        C.Check('pre=[Qty: <=4] r12 1[Qty: <=4] n4|x2 1[Qty: <=4] n4|r13 1[Qty: <=4] n4|x3 1[Qty: <=4] n4| w=0[]1[Qty: <=4]2[] set=[Qty: <=4] rows=1:1:0 12:2:0 13:3:0 4:4:0 5:5:0 6:6:0 7:7:0 8:8:0 ', Pre, WR);
    end;
}
