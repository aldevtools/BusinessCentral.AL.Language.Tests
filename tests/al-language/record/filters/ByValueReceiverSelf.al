// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 97230..97234 (REC BVX Row, REC BVX Line, REC BVX Callee,
//   REC BVX Plain Caller, REC BVX Tests)
// local object: table 97230 holds the table procedures under test (a global procedure with a by-value parameter of its own table,
//   and two procedures that hand their own Rec to it) and a FlowFilter with a FlowField over table 97231; table 97231 is the
//   FlowField's source.
// Probe (follow-up of corpus pull requests 1578, 1638 and 1691; AL Runner issue 8596): the view a by-value record parameter of a
//   table procedure holds in two call shapes no cell measures:
//   - shape A: Other.SeesCopy(Row): a second record variable of the same table is the receiver and the filtered record is the
//     argument, called from the test codeunit and from a plain codeunit, and once with a receiver that holds a filter of its own;
//     ByValueRecordView.al measures only Row.Proc(Row) (receiver = argument), and ByValueTableProcedureView.al a procedure of
//     another table;
//   - shape B: a non-trigger procedure of the table, called on the filtered record, hands its own Rec by value to a global procedure
//     of the same table, as SeesCopy(Rec) (by name, no receiver) and as Rec.SeesCopy(Rec).
//   Caller views, each after Get(1): a filter in group 0 on a Normal field (SetRange(Grp, 'A')); the same filter in group 2, then
//   FilterGroup(0); a FlowFilter in group 0 (SetRange("Grp Filter", 'A')); the caller standing in group 2 with its filter there.
//   Readings: in the callee, the copy's filter group, key, order, the filters of groups -1 to 6, the FlowFilter's GetFilter, the
//   FlowField Total after CalcFields and Count; the callee's own Rec the same way (shape A: the receiver; shape B: the record the
//   procedure runs on); back in the caller, the caller's view.
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). CI on 27.5 gave the same readings, both 27.5 legs alike, so
//   they hold on every version with no version guard.
// BC versions: 27, 28, 29 by CI

table 97230 "REC BVX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Code[10]) { }
        field(3; Amount; Decimal) { }
        field(4; "Grp Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("REC BVX Line".Amt where(RowId = field(Id), Grp = field("Grp Filter")));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    // The callee of both shapes: a global procedure of the table with a by-value parameter.
    procedure SeesCopy(Copy: Record "REC BVX Row"): Text
    var
        Callee: Codeunit "REC BVX Callee";
    begin
        exit('copy ' + Callee.Describe(Copy) + ';self ' + Callee.Describe(Rec));
    end;

    // Shape B, SeesCopy(Rec): called by name, no receiver.
    procedure HandSelfByName(): Text
    begin
        exit(SeesCopy(Rec));
    end;

    // Shape B, Rec.SeesCopy(Rec).
    procedure HandSelfRecDot(): Text
    begin
        exit(Rec.SeesCopy(Rec));
    end;
}

table 97231 "REC BVX Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Grp; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 97232 "REC BVX Callee"
{
    // The record is passed on as var so it is not copied again.
    procedure Describe(var R: Record "REC BVX Row"): Text
    var
        Saved: Integer;
        Group: Integer;
        Result: Text;
    begin
        Saved := R.FilterGroup();
        Result := 'grp=' + Format(Saved) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending());
        for Group := -1 to 6 do begin
            R.FilterGroup(Group);
            Result += ' ' + Format(Group) + '={' + R.GetFilters() + '}';
        end;
        R.FilterGroup(Saved);
        R.CalcFields(Total);
        exit(Result + ' ff={' + R.GetFilter("Grp Filter") + '} total=' + Format(R.Total, 0, 9) + ' n=' + Format(R.Count()));
    end;
}

// Shape A from a codeunit that is not a test codeunit.
codeunit 97233 "REC BVX Plain Caller"
{
    procedure OtherProcRow(var Row: Record "REC BVX Row"): Text
    var
        Other: Record "REC BVX Row";
    begin
        exit(Other.SeesCopy(Row));
    end;
}

codeunit 97234 "REC BVX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Callee: Codeunit "REC BVX Callee";

    local procedure Seed()
    var
        Row: Record "REC BVX Row";
        Line: Record "REC BVX Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        AddRow(1, 'A', 5);
        AddRow(2, 'A', 0);
        AddRow(3, 'B', 7);
        AddLine(1, 1, 'A', 10);
        AddLine(2, 1, 'B', 20);
    end;

    local procedure AddRow(NewId: Integer; NewGrp: Code[10]; NewAmount: Decimal)
    var
        Row: Record "REC BVX Row";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Grp := NewGrp;
        Row.Amount := NewAmount;
        Row.Insert();
    end;

    local procedure AddLine(NewId: Integer; NewRowId: Integer; NewGrp: Code[10]; NewAmt: Decimal)
    var
        Line: Record "REC BVX Line";
    begin
        Line.Init();
        Line.Id := NewId;
        Line.RowId := NewRowId;
        Line.Grp := NewGrp;
        Line.Amt := NewAmt;
        Line.Insert();
    end;

    // View 0: SetRange(Grp, 'A') in group 0; 1: the same in group 2, then FilterGroup(0); 2: SetRange("Grp Filter", 'A') in
    // group 0; 3: FilterGroup(2) and SetRange(Grp, 'A'), handed off while the caller stands in group 2. Every view after Get(1).
    local procedure SetView(var Row: Record "REC BVX Row"; View: Integer)
    begin
        Row.Get(1);
        case View of
            0:
                Row.SetRange(Grp, 'A');
            1:
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Grp, 'A');
                    Row.FilterGroup(0);
                end;
            2:
                Row.SetRange("Grp Filter", 'A');
            3:
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Grp, 'A');
                end;
        end;
    end;

    // Shape A from the test codeunit.
    local procedure OtherProcRowCell(var Observer: Codeunit "Probe Observer"; View: Integer)
    var
        Row: Record "REC BVX Row";
        Other: Record "REC BVX Row";
    begin
        Seed();
        SetView(Row, View);
        Observer.Observe('callee', Other.SeesCopy(Row));
        Observer.Observe('caller after', Callee.Describe(Row));
    end;

    // Shape A from a plain codeunit.
    local procedure PlainCodeunitCell(var Observer: Codeunit "Probe Observer"; View: Integer)
    var
        Row: Record "REC BVX Row";
        Caller: Codeunit "REC BVX Plain Caller";
    begin
        Seed();
        SetView(Row, View);
        Observer.Observe('callee', Caller.OtherProcRow(Row));
        Observer.Observe('caller after', Callee.Describe(Row));
    end;

    // Shape B: by name (Dot = false) or Rec.SeesCopy(Rec) (Dot = true).
    local procedure HandSelfCell(var Observer: Codeunit "Probe Observer"; View: Integer; Dot: Boolean)
    var
        Row: Record "REC BVX Row";
    begin
        Seed();
        SetView(Row, View);
        if Dot then
            Observer.Observe('callee', Row.HandSelfRecDot())
        else
            Observer.Observe('callee', Row.HandSelfByName());
        Observer.Observe('caller after', Callee.Describe(Row));
    end;

    [Test]
    procedure ByValue_OtherProcRow_Group0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherProcRowCell(Observer, 0);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OtherProcRow_Group2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherProcRowCell(Observer, 1);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OtherProcRow_FlowFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherProcRowCell(Observer, 2);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp Filter: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={A} total=10 n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OtherProcRow_CallerInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherProcRowCell(Observer, 3);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=2 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    // Shape A with a receiver that holds a filter of its own.
    [Test]
    procedure ByValue_OtherProcRow_ReceiverFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC BVX Row";
        Other: Record "REC BVX Row";
    begin
        Seed();
        SetView(Row, 0);
        Other.SetRange(Grp, 'B');
        Observer.Observe('callee', Other.SeesCopy(Row));
        Observer.Observe('caller after', Callee.Describe(Row));
        Observer.Observe('receiver after', Callee.Describe(Other));
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={Grp: B} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=1');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('receiver after', 'grp=0 key=Id asc=Yes -1={} 0={Grp: B} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OtherProcRow_FromPlainCodeunit_Group0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PlainCodeunitCell(Observer, 0);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OtherProcRow_FromPlainCodeunit_Group2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PlainCodeunitCell(Observer, 1);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OtherProcRow_FromPlainCodeunit_FlowFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PlainCodeunitCell(Observer, 2);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp Filter: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={A} total=10 n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OtherProcRow_FromPlainCodeunit_CallerInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PlainCodeunitCell(Observer, 3);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=2 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecByName_Group0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 0, false);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecByName_Group2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 1, false);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecByName_FlowFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 2, false);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={Grp Filter: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={A} total=10 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp Filter: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={A} total=10 n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecByName_CallerInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 3, false);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=2 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=2 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecDot_Group0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 0, true);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecDot_Group2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 1, true);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecDot_FlowFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 2, true);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={Grp Filter: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={A} total=10 n=3');
        Observer.Expect('caller after', 'grp=0 key=Id asc=Yes -1={} 0={Grp Filter: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={A} total=10 n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcHandsRecDot_CallerInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HandSelfCell(Observer, 3, true);
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=2 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=2 key=Id asc=Yes -1={} 0={} 1={} 2={Grp: A} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
    end;

    // Review cell of corpus pull request 1707: the caller view with the ad hoc key SetCurrentKey(Grp), Ascending(false) and
    // SetRange(Grp, 'A'), after Get(1), so the readings tell a key and an order that are reset from ones that are carried over.
    // Shape 0: shape A from the test codeunit; 1: shape A from the plain codeunit; 2: shape B by name; 3: shape B as Rec.SeesCopy(Rec).
    // Asserted from the local BC 29.0.54011.57673 readings for BC 28 and later; BC 27.5 observes them until CI has measured it.
    local procedure KeyViewCell(var Observer: Codeunit "Probe Observer"; Shape: Integer)
    var
        Row: Record "REC BVX Row";
        Other: Record "REC BVX Row";
        Caller: Codeunit "REC BVX Plain Caller";
    begin
        Seed();
        Row.Get(1);
        Row.SetCurrentKey(Grp);
        Row.Ascending(false);
        Row.SetRange(Grp, 'A');
        case Shape of
            0:
                Observer.Observe('callee', Other.SeesCopy(Row));
            1:
                Observer.Observe('callee', Caller.OtherProcRow(Row));
            2:
                Observer.Observe('callee', Row.HandSelfByName());
            3:
                Observer.Observe('callee', Row.HandSelfRecDot());
        end;
        Observer.Observe('caller after', Callee.Describe(Row));
    end;

    [Test]
    procedure ByValue_OtherProcRow_KeyDescending()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyViewCell(Observer, 0);
#if BC28PLUS
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Grp asc=No -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure ByValue_OtherProcRow_FromPlainCodeunit_KeyDescending()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyViewCell(Observer, 1);
#if BC28PLUS
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=0 n=3');
        Observer.Expect('caller after', 'grp=0 key=Grp asc=No -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure ByValue_TableProcHandsRecByName_KeyDescending()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyViewCell(Observer, 2);
#if BC28PLUS
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Grp asc=No -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=0 key=Grp asc=No -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure ByValue_TableProcHandsRecDot_KeyDescending()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyViewCell(Observer, 3);
#if BC28PLUS
        Observer.Expect('callee', 'copy grp=0 key=Id asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=3;self grp=0 key=Grp asc=No -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Expect('caller after', 'grp=0 key=Grp asc=No -1={} 0={Grp: A} 1={} 2={} 3={} 4={} 5={} 6={} ff={} total=30 n=2');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
