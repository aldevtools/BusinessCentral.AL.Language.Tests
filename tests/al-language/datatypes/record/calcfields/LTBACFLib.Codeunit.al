// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 97730, helper codeunit 97731; test codeunits 97732, 97733;
//   for the CalcFields_* tests: table 97794 with extension 97795, table 97796, codeunit 97797
// Probe: written against real BC (al-runner issue 7961).
// Facts: whether a Blob field filled by `Row.Content := Source.Content` counts as an unsaved write, so that a later
//   Row.CalcFields(Content) with no Modify in between keeps the assigned value, or loads the stored one.
//   Measured: `Row.Content := Source.Content` marks the target Blob as an unsaved in-memory write, but a later CalcFields
//   keeps it only while the stored Blob of the target row is empty (inserted empty, or stored empty and read with Get). When
//   the stored Blob has content, CalcFields loads the stored value over the assigned one; the same holds for an OutStream
//   write. An assigned empty source (HasValue false) leaves HasValue false. A target that was never inserted loses the
//   assigned value at CalcFields. A temporary target keeps the assigned value when it was empty and loads its own
//   content otherwise. Source state (inserted, not inserted, stored with or without CalcFields, Variant, FieldRef.Value)
//   does not change the result, except that a source read with Get only has no loaded Blob and assigns an empty one.
//   Another variable between assignment and CalcFields that writes the Blob and modifies the row makes CalcFields load its value; one that only changes Info does not.
// Facts of the CalcFields_* tests (al-runner issue 11730): what CalcFields leaves in a Blob field whose value is not saved. The stored
//   row alone decides: its Blob is empty, the value in hand stays; it has content, that content is read; there is no row under the
//   key, the Blob becomes empty. The rule is the same for an assigned and a stream-written value, for any number of writes and Blob
//   fields, for every way the target was read, with a filter the row does not match, after a Commit, after a caught TryFunction error,
//   and for the Rec of a table procedure or a codeunit. The row counts as it is at CalcFields, also after another variable changed
//   it or the record's key was changed. A saved or loaded value stays as well when another variable empties the row.
//   A temporary row reads its own Blob. The value stays only when Blob and row still belong together: the record itself inserted the
//   row with an empty Blob and nothing read the row or its Blob into the record, or changed the Blob of the row, since.
// BC versions: 27.5+

table 97730 "LT BACF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { DataClassification = SystemMetadata; }
        field(2; Content; Blob) { DataClassification = SystemMetadata; }
        field(3; Info; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

codeunit 97731 "LT BACF Lib"
{
    procedure HasValueText(HV: Boolean): Text
    begin
        if HV then
            exit('hv:');
        exit('nohv:');
    end;

    procedure W(var R: Record "LT BACF Row"; T: Text)
    var
        OS: OutStream;
    begin
        R.Content.CreateOutStream(OS);
        OS.WriteText(T);
    end;

    // HasValue of the Blob in hand, then the text read from it.
    procedure Rd(var R: Record "LT BACF Row"): Text
    var
        IS: InStream;
        T: Text;
        HV: Boolean;
    begin
        HV := R.Content.HasValue();
        R.Content.CreateInStream(IS);
        IS.ReadText(T);
        exit(HasValueText(HV) + T);
    end;

    // The stored row read through a fresh record: HasValue before CalcFields, a space, then the Blob after CalcFields.
    procedure Stored(K: Integer): Text
    var
        R: Record "LT BACF Row";
        HV: Boolean;
    begin
        if not R.Get(K) then
            exit('<no row>');
        HV := R.Content.HasValue();
        R.CalcFields(Content);
        exit(HasValueText(HV) + ' ' + Rd(R) + ' info=' + R.Info);
    end;

    // Re-Get on the same variable (also works for a temporary record): HasValue before CalcFields, then after.
    procedure ReGet(var R: Record "LT BACF Row"; K: Integer): Text
    var
        HV: Boolean;
    begin
        if not R.Get(K) then
            exit('<no row>');
        HV := R.Content.HasValue();
        R.CalcFields(Content);
        exit(HasValueText(HV) + ' ' + Rd(R));
    end;

    procedure Reset()
    var
        R: Record "LT BACF Row";
    begin
        R.DeleteAll();
    end;

    // Puts the target Row (key 1) into state S:
    // 1 ins     inserted with an empty Blob
    // 2 old     stored with 'old', read again with Get only
    // 3 oldcalc stored with 'old', read again with Get and CalcFields
    // 4 dirty   inserted with an empty Blob, then 'dirty' written through an OutStream, not saved
    // 5 noins   Init only, not inserted
    // 6 temp    temporary record, inserted with an empty Blob (the caller passes a temporary record)
    // 7 getempty stored with an empty Blob by another variable, read again with Get only
    // 8 tempold temporary record, 'old' written, then Insert (the caller passes a temporary record)
    procedure PrepareTarget(var Row: Record "LT BACF Row"; S: Integer)
    var
        Other: Record "LT BACF Row";
    begin
        case S of
            1, 6:
                begin
                    Row.Init();
                    Row.Key1 := 1;
                    Row.Insert();
                end;
            2, 3:
                begin
                    Other.Init();
                    Other.Key1 := 1;
                    W(Other, 'old');
                    Other.Insert();
                    Row.Get(1);
                    if S = 3 then
                        Row.CalcFields(Content);
                end;
            4:
                begin
                    Row.Init();
                    Row.Key1 := 1;
                    Row.Insert();
                    W(Row, 'dirty');
                end;
            5:
                begin
                    Row.Init();
                    Row.Key1 := 1;
                end;
            7:
                begin
                    Other.Init();
                    Other.Key1 := 1;
                    Other.Insert();
                    Row.Get(1);
                end;
            8:
                begin
                    Row.Init();
                    Row.Key1 := 1;
                    W(Row, 'old');
                    Row.Insert();
                end;
        end;
    end;

    // Assigns Row.Content := Source.Content, with the source (key 2) in state S:
    // 1 tins  temporary record, 'hello' written, then Insert
    // 2 tmem  temporary record, 'hello' written, not inserted
    // 3 calc  stored with 'hello', read again with Get and CalcFields
    // 4 get   stored with 'hello', read again with Get only (Blob not loaded)
    // 5 mem   record of the stored table, 'hello' written, not inserted
    // 6 empty record of the stored table, Init only
    procedure AssignFrom(var Row: Record "LT BACF Row"; S: Integer)
    var
        TmpSrc: Record "LT BACF Row" temporary;
        Src: Record "LT BACF Row";
        Src2: Record "LT BACF Row";
    begin
        case S of
            1, 2:
                begin
                    TmpSrc.Init();
                    TmpSrc.Key1 := 2;
                    W(TmpSrc, 'hello');
                    if S = 1 then
                        TmpSrc.Insert();
                    Row.Content := TmpSrc.Content;
                end;
            3, 4:
                begin
                    Src.Init();
                    Src.Key1 := 2;
                    W(Src, 'hello');
                    Src.Insert();
                    Src2.Get(2);
                    if S = 3 then
                        Src2.CalcFields(Content);
                    Row.Content := Src2.Content;
                end;
            5:
                begin
                    Src.Init();
                    Src.Key1 := 2;
                    W(Src, 'hello');
                    Row.Content := Src.Content;
                end;
            6:
                begin
                    Src.Init();
                    Src.Key1 := 2;
                    Row.Content := Src.Content;
                end;
        end;
    end;

    procedure TempSource(var TmpSrc: Record "LT BACF Row" temporary)
    begin
        TmpSrc.Init();
        TmpSrc.Key1 := 2;
        W(TmpSrc, 'hello');
        TmpSrc.Insert();
    end;
}

codeunit 97732 "LT BACF Matrix"
{
    // Target state x source state. Per cell: 'before' = HasValue right after the assignment (no CalcFields),
    // 'after' = HasValue and text after Row.CalcFields(Content), then Modify (Insert for noins) and
    // 'reget' (same variable Get again: HasValue, then text after CalcFields) and 'row' (fresh record).
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT BACF Lib";

    local procedure Cell(var Observer: Codeunit "Probe Observer"; var Row: Record "LT BACF Row"; TS: Integer; SS: Integer)
    begin
        L.Reset();
        L.PrepareTarget(Row, TS);
        L.AssignFrom(Row, SS);
        Observer.Observe('before', L.HasValueText(Row.Content.HasValue()));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        if TS = 5 then
            Row.Insert()
        else
            Row.Modify();
        Observer.Observe('after save', L.Rd(Row));
        Observer.Observe('reget', L.ReGet(Row, 1));
        if not (TS in [6, 8]) then
            Observer.Observe('row', L.Stored(1));
    end;

    [Test]
    procedure Assign_Ins_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 1, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Ins_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 1, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Ins_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 1, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Ins_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 1, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Ins_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 1, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Ins_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 1, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 2, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 2, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 2, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 2, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 2, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 2, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OldCalc_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 3, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OldCalc_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 3, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OldCalc_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 3, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OldCalc_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 3, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OldCalc_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 3, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OldCalc_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 3, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Dirty_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 4, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Dirty_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 4, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Dirty_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 4, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Dirty_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 4, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Dirty_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 4, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Dirty_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 4, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_NotIns_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 5, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_NotIns_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 5, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_NotIns_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 5, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_NotIns_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 5, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_NotIns_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 5, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_NotIns_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 5, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Temp_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 6, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Temp_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 6, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Temp_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 6, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Temp_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 6, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Temp_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 6, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Temp_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 6, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_GetEmpty_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 7, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_GetEmpty_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 7, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_GetEmpty_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 7, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_GetEmpty_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 7, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_GetEmpty_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 7, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('after save', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_GetEmpty_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        Cell(Observer, Row, 7, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'nohv:');
        Observer.Expect('after save', 'nohv:');
        Observer.Expect('reget', 'nohv: nohv:');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempOld_FromTmpIns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 8, 1);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempOld_FromTmpMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 8, 2);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempOld_FromCalc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 8, 3);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempOld_FromGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 8, 4);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempOld_FromMem()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 8, 5);
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempOld_FromEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        Cell(Observer, Row, 8, 6);
        Observer.Expect('before', 'nohv:');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('after save', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Verify();
    end;
}

codeunit 97733 "LT BACF Neighbors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT BACF Lib";

    [Test]
    procedure Control_OutStreamWrite_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.W(Row, 'hello');
        Observer.Observe('before', L.HasValueText(Row.Content.HasValue()));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_CalcFieldsTwice()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        Row.CalcFields(Content);
        Observer.Observe('after 1', L.Rd(Row));
        Row.CalcFields(Content);
        Observer.Observe('after 2', L.Rd(Row));
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('after 1', 'hv:hello');
        Observer.Expect('after 2', 'hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_CalcFieldsTwice_NoReadBetween()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        Row.CalcFields(Content);
        Row.CalcFields(Content);
        Observer.Observe('after 2', L.Rd(Row));
        Observer.Expect('after 2', 'hv:hello');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_NoCalcFields_Modify()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        Observer.Observe('in hand', L.Rd(Row));
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('in hand', 'hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_ReadInStream_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        Observer.Observe('read before', L.Rd(Row));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Observer.Expect('read before', 'hv:hello');
        Observer.Expect('after', 'hv:hello');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OtherVarModifiesField_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
        Row2: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        Row2.Get(1);
        Row2.Info := 'other';
        Row2.Modify();
        Observer.Observe('before', L.HasValueText(Row.Content.HasValue()));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Observer.Observe('info in hand', Row.Info);
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('info in hand', '');
        Observer.Expect('row', 'nohv: nohv: info=other');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OtherVarWritesBlob_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
        Row2: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        Row2.Get(1);
        L.W(Row2, 'other');
        Row2.Modify();
        Observer.Observe('before', L.HasValueText(Row.Content.HasValue()));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:other');
        Observer.Expect('row', 'hv: hv:other info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_OtherVarModifies_ThenModify()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
        Row2: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        Row2.Get(1);
        Row2.Info := 'other';
        Row2.Modify();
        Row.CalcFields(Content);
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_FromVariant_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
        TmpSrc: Record "LT BACF Row" temporary;
        V: Variant;
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.TempSource(TmpSrc);
        V := TmpSrc.Content;
        Row.Content := V;
        Observer.Observe('before', L.HasValueText(Row.Content.HasValue()));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_FromFieldRefValue_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
        TmpSrc: Record "LT BACF Row" temporary;
        RR: RecordRef;
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.TempSource(TmpSrc);
        RR.GetTable(TmpSrc);
        Row.Content := RR.Field(2).Value;
        Observer.Observe('before', L.HasValueText(Row.Content.HasValue()));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefValueSet_ThenCalcField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
        Row3: Record "LT BACF Row" temporary;
        TmpSrc: Record "LT BACF Row" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.TempSource(TmpSrc);
        RR.Open(Database::"LT BACF Row");
        RR.Get(Row.RecordId);
        FR := RR.Field(2);
        FR.Value := TmpSrc.Content;
        FR.CalcField();
        RR.SetTable(Row3);
        Observer.Observe('after', L.Rd(Row3));
        RR.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_ThenOutStreamWrite_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 1);
        L.AssignFrom(Row, 1);
        L.W(Row, 'zz');
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('after', 'hv:zzllo');
        Observer.Expect('row', 'hv: hv:zzllo info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_StoredOld_FromEmpty_ThenCalcFieldsTwice()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 3);
        L.AssignFrom(Row, 6);
        Row.CalcFields(Content);
        Observer.Observe('after 1', L.Rd(Row));
        Row.CalcFields(Content);
        Observer.Observe('after 2', L.Rd(Row));
        Observer.Expect('after 1', 'hv:old');
        Observer.Expect('after 2', 'hv:old');
        Observer.Verify();
    end;

    [Test]
    procedure Control_OutStreamWrite_Old_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 2);
        L.W(Row, 'hello');
        Observer.Observe('before', L.Rd(Row));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('reget', L.ReGet(Row, 1));
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:hello');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Control_OutStreamWrite_OldCalc_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 3);
        L.W(Row, 'hello');
        Observer.Observe('before', L.Rd(Row));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('reget', L.ReGet(Row, 1));
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:hello');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Expect('row', 'hv: hv:old info=');
        Observer.Verify();
    end;

    [Test]
    procedure Control_OutStreamWrite_GetEmpty_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 7);
        L.W(Row, 'hello');
        Observer.Observe('before', L.Rd(Row));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('reget', L.ReGet(Row, 1));
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('before', 'hv:hello');
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('reget', 'hv: hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Control_OutStreamWrite_TempOld_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row" temporary;
    begin
        L.Reset();
        L.PrepareTarget(Row, 8);
        L.W(Row, 'hello');
        Observer.Observe('before', L.Rd(Row));
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Row.Modify();
        Observer.Observe('reget', L.ReGet(Row, 1));
        Observer.Expect('before', 'hv:hello');
        Observer.Expect('after', 'hv:old');
        Observer.Expect('reget', 'hv: hv:old');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_NoCalcFields_Modify()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 2);
        L.AssignFrom(Row, 1);
        Observer.Observe('in hand', L.Rd(Row));
        Row.Modify();
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('in hand', 'hv:hello');
        Observer.Expect('row', 'hv: hv:hello info=');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_Old_OtherVarClearsBlob_ThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT BACF Row";
        Row2: Record "LT BACF Row";
    begin
        L.Reset();
        L.PrepareTarget(Row, 2);
        L.AssignFrom(Row, 1);
        Row2.Get(1);
        Clear(Row2.Content);
        Row2.Modify();
        Row.CalcFields(Content);
        Observer.Observe('after', L.Rd(Row));
        Observer.Observe('row', L.Stored(1));
        Observer.Expect('after', 'hv:hello');
        Observer.Expect('row', 'nohv: nohv: info=');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Plain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Plain_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TwoWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'two writes', '', '');
        Observer.Expect('inserted', 'hv:new2');
        Observer.Expect('get', 'hv:new2');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TwoWrites_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'two writes', '', '');
        Observer.Expect('inserted', 'hv:new2');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ManyWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'many writes', '', '');
        Observer.Expect('inserted', 'hv:1234567890123456789012345');
        Observer.Expect('get', 'hv:1234567890123456789012345');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ManyWrites_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'many writes', '', '');
        Observer.Expect('inserted', 'hv:1234567890123456789012345');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_WriteAfterAssignment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign, write', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_WriteAfterAssignment_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign, write', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TwoWritesAfterAssignment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign, two writes', '', '');
        Observer.Expect('inserted', 'hv:new2');
        Observer.Expect('get', 'hv:new2');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TwoWritesAfterAssignment_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign, two writes', '', '');
        Observer.Expect('inserted', 'hv:new2');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ManyWritesAfterAssignment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign, many writes', '', '');
        Observer.Expect('inserted', 'hv:1234567890123456789012345');
        Observer.Expect('get', 'hv:1234567890123456789012345');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ManyWritesAfterAssignment_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign, many writes', '', '');
        Observer.Expect('inserted', 'hv:1234567890123456789012345');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_AssignmentAfterWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'write, assign', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_AssignmentAfterWrite_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'write, assign', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_AssignedTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign, assign stored', '', '');
        Observer.Expect('inserted', 'hv:stored');
        Observer.Expect('get', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_AssignedTwice_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign, assign stored', '', '');
        Observer.Expect('inserted', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_AssignedThenEmptySource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign, assign empty', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('get', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_AssignedThenEmptySource_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign, assign empty', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ChainedAssignment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign chained', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ChainedAssignment_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign chained', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SourceWrittenAfterCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign calc written', '', '');
        Observer.Expect('inserted', 'hv:written');
        Observer.Expect('get', 'hv:written');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SourceWrittenAfterCalcFields_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign calc written', '', '');
        Observer.Expect('inserted', 'hv:written');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SourceInserted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign inserted', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SourceInserted_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign inserted', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherFieldOfSameRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign own field', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherFieldOfSameRecord_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign own field', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Validate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'validate', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Validate_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'validate', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CopyStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'copystream', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CopyStream_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'copystream', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SourceFilledByCopyStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign copystream', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SourceFilledByCopyStream_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign copystream', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_EmptyWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'empty write', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('get', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_EmptyWrite_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'empty write', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Cleared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'clear', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('get', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Cleared_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'clear', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Variant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'variant', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_Variant_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'variant', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FieldRefValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'fieldref', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FieldRefValue_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'fieldref', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'transferfields', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TransferFields_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'transferfields', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordRefWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'recordref', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordRefWrite_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'recordref', '', '');
        Observer.Expect('inserted', 'nohv:');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FilledInTableProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'table procedure', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FilledInTableProcedure_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'table procedure', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FilledInCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'codeunit run', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FilledInCodeunitRun_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'codeunit run', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ErrorAfterFillInTryFunction()
    // The TryFunction fills the Blob, then raises an error; the caller catches it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'try error', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ErrorAfterFillInTryFunction_Temporary()
    // The TryFunction fills the Blob, then raises an error; the caller catches it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'try error', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_LoadedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'calc', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_LoadedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'calc', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ModifiedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'modify', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ModifiedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'modify', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CommittedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'commit', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CommittedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'commit', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RowInsideFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'filter inside', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RowInsideFilter_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'filter inside', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RowOutsideFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'filter outside', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RowOutsideFilter_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'filter outside', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithFindFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'findfirst', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithFindFirst_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'findfirst', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithFindSetNext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'findset', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithFindSetNext_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'findset', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithGetBySystemId()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'getbysystemid', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithGetBySystemId_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'getbysystemid', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithSetLoadFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'loadfields', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ReadWithSetLoadFields_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'loadfields', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyChangedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'key changed', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyChangedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'key changed', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyAssignedAgainBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'key same', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyAssignedAgainBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'key same', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyValidatedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'key validated', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyValidatedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'key validated', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyEvaluatedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'key evaluated', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyEvaluatedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'key evaluated', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_PositionSetBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'position', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_PositionSetBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'position', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedAgainBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'insert again', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'hv:new');
        Observer.Expect('none write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedAgainBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'insert again', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'hv:new');
        Observer.Expect('none write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FailedRunBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'failed run', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FailedRunBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'failed run', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SuccessfulRunBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'successful run', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SuccessfulRunBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'successful run', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordAssignedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'record copy', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordAssignedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'record copy', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordInRecordRefBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'recordref', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordInRecordRefBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'recordref', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InitBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'init', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InitBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'init', '', '', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SecondRowBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'second row', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'hv:new');
        Observer.Expect('none write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SecondRowBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'second row', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'hv:new');
        Observer.Expect('none write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RenamedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'rename', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RenamedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'rename', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_DeletedAndInsertedBefore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'delete and insert', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_DeletedAndInsertedBefore_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'delete and insert', '', '', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SecondRowThenFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, 'second row', '', 'first row', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SecondRowThenFirst_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, 'second row', '', 'first row', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SavedBetweenAssignments()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign, save, assign stored', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:new');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SavedBetweenAssignments_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign, save, assign stored', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:new');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SavedBetweenAssignmentAndWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'assign, save, write', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:new');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SavedBetweenAssignmentAndWrite_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'assign, save, write', '', '');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:new');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherFieldWritten()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'other field', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherFieldWritten_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'other field', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SetRangeBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'filter outside', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SetRangeBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'filter outside', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherBlobCalculated()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'calc second', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherBlobCalculated_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'calc second', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ModifyBetween()
    // The Modify saves the value; without a row it fails and is caught.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'modify', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ModifyBetween_Temporary()
    // The Modify saves the value; without a row it fails and is caught.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'modify', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CommitBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'commit', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CommitBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'commit', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TryFunctionFailedBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'try error', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TryFunctionFailedBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'try error', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyChangedBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'key changed', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyChangedBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'key changed', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedAgainBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'insert again', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'hv:new');
        Observer.Expect('none write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedAgainBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'insert again', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'hv:new');
        Observer.Expect('none write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FailedRunBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'failed run', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FailedRunBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'failed run', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InitBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'init', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('get assign', 'nohv:');
        Observer.Expect('get write', 'nohv:');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InitBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'init', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_DeletedAndInsertedBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'delete and insert', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_DeletedAndInsertedBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'delete and insert', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FailedGetBetween()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'failed get', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_FailedGetBetween_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'failed get', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordAssigned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'record copy', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordAssigned_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'record copy', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordInVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'variant', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordInVariant_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'variant', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordInRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'recordref', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RecordInRecordRef_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'recordref', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableEmptiesRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'other clears', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableEmptiesRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'other clears', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableFillsRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'other fills', '');
        Observer.Expect('inserted assign', 'hv:other');
        Observer.Expect('inserted write', 'hv:other');
        Observer.Expect('get assign', 'hv:other');
        Observer.Expect('get write', 'hv:other');
        Observer.Expect('filled assign', 'hv:other');
        Observer.Expect('filled write', 'hv:other');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableFillsRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'other fills', '');
        Observer.Expect('inserted assign', 'hv:other');
        Observer.Expect('inserted write', 'hv:other');
        Observer.Expect('filled assign', 'hv:other');
        Observer.Expect('filled write', 'hv:other');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableModifiesInfo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'other info', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableModifiesInfo_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'other info', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableDeletesRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'other deletes', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('get assign', 'nohv:');
        Observer.Expect('get write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableDeletesRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'other deletes', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableReplacesRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'other replaces', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableReplacesRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'other replaces', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableRenamesRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'other renames', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('get assign', 'nohv:');
        Observer.Expect('get write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OtherVariableRenamesRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'other renames', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyOfNoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'key none', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('get assign', 'nohv:');
        Observer.Expect('get write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyOfNoRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'key none', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyOfEmptyRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'key empty', '');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:new');
        Observer.Expect('filled write', 'hv:new');
        Observer.Expect('none assign', 'hv:new');
        Observer.Expect('none write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyOfEmptyRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'key empty', '');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyOfFilledRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', 'key filled', '');
        Observer.Expect('inserted assign', 'hv:other');
        Observer.Expect('inserted write', 'hv:other');
        Observer.Expect('get assign', 'hv:other');
        Observer.Expect('get write', 'hv:other');
        Observer.Expect('filled assign', 'hv:other');
        Observer.Expect('filled write', 'hv:other');
        Observer.Expect('none assign', 'hv:other');
        Observer.Expect('none write', 'hv:other');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_KeyOfFilledRow_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', 'key filled', '');
        Observer.Expect('inserted assign', 'hv:other');
        Observer.Expect('inserted write', 'hv:other');
        Observer.Expect('filled assign', 'hv:other');
        Observer.Expect('filled write', 'hv:other');
        Observer.Expect('none assign', 'hv:other');
        Observer.Expect('none write', 'hv:other');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcInTableProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'table procedure');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcInTableProcedure_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'table procedure');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcInCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'codeunit run');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcInCodeunitRun_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'codeunit run');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcOnValueParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'value parameter');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcOnValueParameter_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'value parameter');
        Observer.Expect('inserted assign', 'nohv:');
        Observer.Expect('inserted write', 'nohv:');
        Observer.Expect('filled assign', 'nohv:');
        Observer.Expect('filled write', 'nohv:');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcOnRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'recordref');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcOnRecordRef_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'recordref');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'twice');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcTwice_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'twice');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcWithOtherBlob()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'both');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('get assign', 'hv:new');
        Observer.Expect('get write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalcWithOtherBlob_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'both');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InStreamOpenedBefore()
    // The text read from an InStream that was opened on the value before CalcFields, then the Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'instream');
        Observer.Expect('inserted assign', 'new/hv:new');
        Observer.Expect('inserted write', 'new/hv:new');
        Observer.Expect('get assign', 'new/hv:new');
        Observer.Expect('get write', 'new/hv:new');
        Observer.Expect('filled assign', 'old/hv:old');
        Observer.Expect('filled write', 'old/hv:old');
        Observer.Expect('none assign', 'new/nohv:');
        Observer.Expect('none write', 'new/nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InStreamOpenedBefore_Temporary()
    // The text read from an InStream that was opened on the value before CalcFields, then the Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'instream');
        Observer.Expect('inserted assign', 'new/hv:new');
        Observer.Expect('inserted write', 'new/hv:new');
        Observer.Expect('filled assign', 'old/hv:old');
        Observer.Expect('filled write', 'old/hv:old');
        Observer.Expect('none assign', '/nohv:');
        Observer.Expect('none write', '/nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OutStreamOpenedBefore()
    // An OutStream opened on the value before CalcFields writes after it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', '', '', 'outstream');
        Observer.Expect('inserted assign', 'hv:ZZw');
        Observer.Expect('inserted write', 'hv:ZZw');
        Observer.Expect('get assign', 'hv:ZZw');
        Observer.Expect('get write', 'hv:ZZw');
        Observer.Expect('filled assign', 'hv:ZZd');
        Observer.Expect('filled write', 'hv:ZZd');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_OutStreamOpenedBefore_Temporary()
    // An OutStream opened on the value before CalcFields writes after it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', '', '', 'outstream');
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:ZZd');
        Observer.Expect('filled write', 'hv:ZZd');
        Observer.Expect('none assign', 'hv:ZZ');
        Observer.Expect('none write', 'hv:ZZ');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TwoFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'two fields', '', 'two fields');
        Observer.Expect('inserted', 'hv:new second=new third=');
        Observer.Expect('get', 'hv:new second=new third=');
        Observer.Expect('filled', 'hv:old second=old third=');
        Observer.Expect('none', 'nohv: second= third=');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TwoFields_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'two fields', '', 'two fields');
        Observer.Expect('inserted', 'hv:new second=new third=');
        Observer.Expect('filled', 'hv:old second=old third=old');
        Observer.Expect('none', 'nohv: second= third=');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ThreeFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'three fields', '', 'three fields');
        Observer.Expect('inserted', 'hv:new second=new third=new');
        Observer.Expect('get', 'hv:new second=new third=new');
        Observer.Expect('filled', 'hv:old second=old third=old');
        Observer.Expect('none', 'nohv: second= third=');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ThreeFields_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'three fields', '', 'three fields');
        Observer.Expect('inserted', 'hv:new second=new third=new');
        Observer.Expect('filled', 'hv:old second=old third=old');
        Observer.Expect('none', 'nohv: second= third=');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_UncompressedField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'uncompressed', '', 'uncompressed');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_UncompressedField_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'uncompressed', '', 'uncompressed');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ExtensionField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredCells(Observer, '', 'extension', '', 'extension');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('get', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_ExtensionField_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryCells(Observer, '', 'extension', '', 'extension');
        Observer.Expect('inserted', 'hv:new');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_TemporaryTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryTableCells(Observer);
        Observer.Expect('inserted assign', 'hv:new');
        Observer.Expect('inserted write', 'hv:new');
        Observer.Expect('filled assign', 'hv:old');
        Observer.Expect('filled write', 'hv:old');
        Observer.Expect('none assign', 'nohv:');
        Observer.Expect('none write', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedTemporaryRecord_Assigned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary inserted', 'assign');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'nohv:');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedTemporaryRecord_SetTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary inserted', 'settable');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'nohv:');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedTemporaryRecord_Copied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary inserted', 'copy');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'nohv:');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_InsertedTemporaryRecord_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary inserted', 'transferfields');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedTemporaryRecord_Assigned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary calculated', 'assign');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedTemporaryRecord_SetTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary calculated', 'settable');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedTemporaryRecord_Copied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary calculated', 'copy');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedTemporaryRecord_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary calculated', 'transferfields');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_UnsavedTemporaryRecord_Assigned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary unsaved', 'assign');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_UnsavedTemporaryRecord_SetTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary unsaved', 'settable');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_UnsavedTemporaryRecord_Copied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary unsaved', 'copy');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_UnsavedTemporaryRecord_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'temporary unsaved', 'transferfields');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedStoredRecord_Assigned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'stored calculated', 'assign');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedStoredRecord_SetTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'stored calculated', 'settable');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedStoredRecord_Copied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'stored calculated', 'copy');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_CalculatedStoredRecord_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordMoveCells(Observer, 'stored calculated', 'transferfields');
        Observer.Expect('empty', 'hv:new');
        Observer.Expect('empty saved', 'hv:new');
        Observer.Expect('empty then assigned', 'hv:stored');
        Observer.Expect('empty then assigned saved', 'hv:stored');
        Observer.Expect('filled', 'hv:old');
        Observer.Expect('filled saved', 'hv:old');
        Observer.Expect('filled then assigned', 'hv:old');
        Observer.Expect('filled then assigned saved', 'hv:old');
        Observer.Expect('none', 'nohv:');
        Observer.Expect('none then assigned', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_InsertedThenOtherEmpties()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'inserted', 'other clears');
        Observer.Expect('after', 'hv:mine');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_InsertedThenOtherFills()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'inserted', 'other fills');
        Observer.Expect('after', 'hv:other');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_InsertedThenOtherDeletes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'inserted', 'other deletes');
        Observer.Expect('after', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_InsertedThenKeyOfNoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'inserted', 'key none');
        Observer.Expect('after', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_ModifiedThenOtherEmpties()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'modified', 'other clears');
        Observer.Expect('after', 'hv:mine');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_ModifiedThenOtherFills()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'modified', 'other fills');
        Observer.Expect('after', 'hv:other');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_ModifiedThenOtherDeletes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'modified', 'other deletes');
        Observer.Expect('after', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_ModifiedThenKeyOfNoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'modified', 'key none');
        Observer.Expect('after', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_LoadedThenOtherEmpties()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'loaded', 'other clears');
        Observer.Expect('after', 'hv:mine');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_LoadedThenOtherFills()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'loaded', 'other fills');
        Observer.Expect('after', 'hv:other');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_LoadedThenOtherDeletes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'loaded', 'other deletes');
        Observer.Expect('after', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_SavedBlob_LoadedThenKeyOfNoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SavedCells(Observer, 'loaded', 'key none');
        Observer.Expect('after', 'nohv:');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_SecondRowBefore_Temporary_BlobOfTheRow()
    // CLAIM: a temporary row was inserted with a Blob and then another row was inserted: the row under the record's key still holds the old value, a new value in the
    //   record shows in the row at once, and CalcFields leaves it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryRowCells(Observer, 'second row');
        Observer.Expect('row before assign', 'hv:old');
        Observer.Expect('row after assign', 'hv:new');
        Observer.Expect('record after assign', 'hv:new');
        Observer.Expect('row before write', 'hv:old');
        Observer.Expect('row after write', 'hv:new');
        Observer.Expect('record after write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_RenamedBefore_Temporary_BlobOfTheRow()
    // CLAIM: a temporary row was inserted with a Blob and then the record was renamed: the row under the record's key has an empty Blob, a new value in the record shows in
    //   the row at once, and CalcFields leaves it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryRowCells(Observer, 'rename');
        Observer.Expect('row before assign', 'nohv:');
        Observer.Expect('row after assign', 'hv:new');
        Observer.Expect('record after assign', 'hv:new');
        Observer.Expect('row before write', 'nohv:');
        Observer.Expect('row after write', 'hv:new');
        Observer.Expect('record after write', 'hv:new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_UnsavedBlob_DeletedAndInsertedBefore_Temporary_BlobOfTheRow()
    // CLAIM: a temporary row was inserted with a Blob and then the record was deleted and inserted again: the row still holds the old value, a new value in the record shows
    //   in the row at once, and CalcFields leaves it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryRowCells(Observer, 'delete and insert');
        Observer.Expect('row before assign', 'hv:old');
        Observer.Expect('row after assign', 'hv:new');
        Observer.Expect('record after assign', 'hv:new');
        Observer.Expect('row before write', 'hv:old');
        Observer.Expect('row after write', 'hv:new');
        Observer.Expect('record after write', 'hv:new');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "REC CalcFields Blob Row";
    begin
        L.Reset();
        Row.DeleteAll();
    end;

    // Target states of a stored record, each with an assigned ('new') and a stream-written ('new') value unless Fill names another way:
    // inserted: inserted by the record itself with an empty Blob; get: stored with an empty Blob, read with Get; filled: stored with
    // 'old', read with Get; none: never inserted.
    local procedure StoredCells(var Observer: Codeunit "Probe Observer"; BeforeStep: Text; Fill: Text; AfterStep: Text; ReadStep: Text)
    var
        Row: Record "REC CalcFields Blob Row";
        Target: Text;
    begin
        foreach Target in 'inserted,get,filled,none'.Split(',') do
            CellsOf(Observer, Row, Target, BeforeStep, Fill, AfterStep, ReadStep);
    end;

    // Target states of a temporary record: inserted with an empty Blob; inserted with 'old' (filled); never inserted (none).
    local procedure TemporaryCells(var Observer: Codeunit "Probe Observer"; BeforeStep: Text; Fill: Text; AfterStep: Text; ReadStep: Text)
    var
        Row: Record "REC CalcFields Blob Row" temporary;
        Target: Text;
    begin
        foreach Target in 'inserted,filled,none'.Split(',') do
            CellsOf(Observer, Row, Target, BeforeStep, Fill, AfterStep, ReadStep);
    end;

    // The Blob of the temporary row, read through a second variable that shares the table: after the step, after the new value is in the
    // record, and then the record's own value after CalcFields.
    local procedure TemporaryRowCells(var Observer: Codeunit "Probe Observer"; BeforeStep: Text)
    var
        Row: Record "REC CalcFields Blob Row" temporary;
        Fill: Text;
    begin
        foreach Fill in 'assign,write'.Split(',') do begin
            Prepare(Row, 'filled');
            Between(Row, BeforeStep);
            Observer.Observe('row before ' + Fill, BlobOfTheRow(Row));
            FillContent(Row, Fill);
            Observer.Observe('row after ' + Fill, BlobOfTheRow(Row));
            Observer.Observe('record after ' + Fill, CalcAndRead(Row, ''));
        end;
    end;

    local procedure BlobOfTheRow(var Row: Record "REC CalcFields Blob Row"): Text
    var
        TempOther: Record "REC CalcFields Blob Row" temporary;
    begin
        TempOther.Copy(Row, true);
        if not TempOther.Get(Row.Key1) then
            exit('no row');
        TempOther.CalcFields(Content);
        exit(ReadContent(TempOther));
    end;

    local procedure CellsOf(var Observer: Codeunit "Probe Observer"; var Row: Record "REC CalcFields Blob Row"; Target: Text; BeforeStep: Text; Fill: Text; AfterStep: Text; ReadStep: Text)
    begin
        if Fill <> '' then begin
            Cell(Observer, Row, Target, Target, BeforeStep, Fill, AfterStep, ReadStep);
            exit;
        end;
        Cell(Observer, Row, Target + ' assign', Target, BeforeStep, 'assign', AfterStep, ReadStep);
        Cell(Observer, Row, Target + ' write', Target, BeforeStep, 'write', AfterStep, ReadStep);
    end;

    // The value after CalcFields, without a Modify in between.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; var Row: Record "REC CalcFields Blob Row"; Name: Text; Target: Text; BeforeStep: Text; Fill: Text; AfterStep: Text; ReadStep: Text)
    var
        Step: Text;
    begin
        Prepare(Row, Target);
        Between(Row, BeforeStep);
        foreach Step in Fill.Split(', ') do
            FillContent(Row, Step);
        Between(Row, AfterStep);
        Observer.Observe(Name, CalcAndRead(Row, ReadStep));
    end;

    local procedure Prepare(var Row: Record "REC CalcFields Blob Row"; Target: Text)
    var
        Stored: Record "REC CalcFields Blob Row";
    begin
        Stored.DeleteAll();
        Row.Reset();
        Row.DeleteAll();
        Clear(Row);
        Row.Key1 := 1;
        case Target of
            'inserted':
                Row.Insert();
            'filled':
                if Row.IsTemporary() then begin
                    WriteAll(Row, 'old');
                    Row.Insert();
                end else begin
                    StoreRow(1, 'old');
                    Row.Get(1);
                end;
            'get':
                begin
                    StoreRow(1, '');
                    Row.Get(1);
                end;
        end;
    end;

    local procedure StoreRow(Key1: Integer; Value: Text)
    var
        Stored: Record "REC CalcFields Blob Row";
    begin
        Stored.Key1 := Key1;
        if Value <> '' then
            WriteAll(Stored, Value);
        Stored.Insert();
    end;

    local procedure WriteAll(var Row: Record "REC CalcFields Blob Row"; Value: Text)
    var
        OS: OutStream;
    begin
        WriteContent(Row, Value);
        Row.Second.CreateOutStream(OS);
        OS.WriteText(Value);
        Row.Third.CreateOutStream(OS);
        OS.WriteText(Value);
        Row.Uncompressed.CreateOutStream(OS);
        OS.WriteText(Value);
        Row.Added.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure WriteContent(var Row: Record "REC CalcFields Blob Row"; Value: Text)
    var
        OS: OutStream;
    begin
        Row.Content.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure FillContent(var Row: Record "REC CalcFields Blob Row"; Fill: Text)
    var
        Source: Record "REC CalcFields Blob Row" temporary;
        Chained: Record "REC CalcFields Blob Row" temporary;
        StoredSource: Record "REC CalcFields Blob Row";
        SourceRef: RecordRef;
        TargetRef: RecordRef;
        TargetField: FieldRef;
        Holder: Variant;
        IS: InStream;
        OS: OutStream;
        i: Integer;
    begin
        Source.Key1 := 2;
        WriteAll(Source, 'new');
        case Fill of
            'assign':
                Row.Content := Source.Content;
            'write':
                WriteContent(Row, 'new');
            'two writes':
                begin
                    Row.Content.CreateOutStream(OS);
                    OS.WriteText('ne');
                    OS.WriteText('w2');
                end;
            'many writes':
                begin
                    Row.Content.CreateOutStream(OS);
                    for i := 1 to 25 do
                        OS.WriteText(Format(i mod 10));
                end;
            'empty write':
                WriteContent(Row, '');
            'clear':
                Clear(Row.Content);
            'assign stored', 'assign calc written':
                begin
                    if StoredSource.Get(2) then
                        StoredSource.Delete();
                    StoreRow(2, 'stored');
                    StoredSource.Get(2);
                    StoredSource.CalcFields(Content);
                    if Fill = 'assign calc written' then
                        WriteContent(StoredSource, 'written');
                    Row.Content := StoredSource.Content;
                end;
            'assign inserted':
                begin
                    StoredSource.Key1 := 2;
                    WriteContent(StoredSource, 'new');
                    StoredSource.Insert();
                    Row.Content := StoredSource.Content;
                end;
            'assign empty':
                begin
                    Clear(Source.Content);
                    Row.Content := Source.Content;
                end;
            'assign own field':
                begin
                    Row.Second.CreateOutStream(OS);
                    OS.WriteText('new');
                    Row.Content := Row.Second;
                end;
            'validate':
                Row.Validate(Content, Source.Content);
            'assign chained':
                begin
                    Chained.Content := Source.Content;
                    Row.Content := Chained.Content;
                end;
            'copystream', 'assign copystream':
                begin
                    Source.Content.CreateInStream(IS);
                    if Fill = 'copystream' then
                        Row.Content.CreateOutStream(OS)
                    else
                        Chained.Content.CreateOutStream(OS);
                    CopyStream(OS, IS);
                    if Fill <> 'copystream' then
                        Row.Content := Chained.Content;
                end;
            'variant':
                begin
                    Holder := Source.Content;
                    Row.Content := Holder;
                end;
            'fieldref':
                begin
                    SourceRef.GetTable(Source);
                    Row.Content := SourceRef.Field(Row.FieldNo(Content)).Value();
                end;
            'transferfields':
                begin
                    Source.Key1 := Row.Key1;
                    Row.TransferFields(Source);
                end;
            'recordref':
                begin
                    TargetRef.GetTable(Row);
                    SourceRef.GetTable(Source);
                    TargetField := TargetRef.Field(Row.FieldNo(Content));
                    TargetField.Value := SourceRef.Field(Row.FieldNo(Content)).Value();
                    TargetRef.SetTable(Row);
                end;
            'table procedure':
                Row.AssignContent(Source);
            'codeunit run':
                begin
                    Row.Info := 'fill';
                    Codeunit.Run(Codeunit::"REC CalcFields Blob Run", Row);
                end;
            'try error':
                if not TryAssignAndFail(Row, Source) then
                    ClearLastError();
            'save':
                if Row.Modify() then;
            'two fields', 'three fields':
                begin
                    Row.Content := Source.Content;
                    Row.Second := Source.Second;
                    if Fill = 'three fields' then
                        Row.Third := Source.Third;
                end;
            'uncompressed':
                Row.Uncompressed := Source.Uncompressed;
            'extension':
                Row.Added := Source.Added;
            else
                Error('Unknown fill %1', Fill);
        end;
    end;

    [TryFunction]
    local procedure TryAssignAndFail(var Row: Record "REC CalcFields Blob Row"; var Source: Record "REC CalcFields Blob Row")
    begin
        Row.Content := Source.Content;
        Error('after the assignment');
    end;

    [TryFunction]
    local procedure TryFail()
    begin
        Error('after the value');
    end;

    local procedure Between(var Row: Record "REC CalcFields Blob Row"; Step: Text)
    var
        CopyOfRow: Record "REC CalcFields Blob Row";
        RowRef: RecordRef;
        Holder: Variant;
        SystemIdOfRow: Guid;
        KeyOfRow: Integer;
        KeyPosition: Text;
    begin
        case Step of
            '':
                ;
            'calc':
                Row.CalcFields(Content);
            'calc second':
                Row.CalcFields(Second);
            'modify':
                begin
                    Row.Info := 'm';
                    if Row.Modify() then;
                end;
            'commit':
                Commit();
            'filter inside':
                Row.SetRange(Key1, 1);
            'filter outside':
                Row.SetRange(Info, 'x');
            'findfirst':
                if Row.FindFirst() then;
            'findset':
                if Row.FindSet() then
                    repeat
                    until Row.Next() = 0;
            'getbysystemid':
                begin
                    SystemIdOfRow := Row.SystemId;
                    if Row.GetBySystemId(SystemIdOfRow) then;
                end;
            'loadfields':
                begin
                    Row.SetLoadFields(Info);
                    if Row.Find() then;
                end;
            'other field':
                Row.Info := 'i';
            'try error':
                if not TryFail() then
                    ClearLastError();
            'failed get':
                begin
                    KeyOfRow := Row.Key1;
                    if not Row.Get(99) then
                        Row.Key1 := KeyOfRow;
                end;
            'record copy':
                begin
                    CopyOfRow := Row;
                    Row := CopyOfRow;
                end;
            'variant':
                begin
                    Holder := Row;
                    Row := Holder;
                end;
            'recordref':
                begin
                    RowRef.GetTable(Row);
                    RowRef.SetTable(Row);
                end;
            'key changed':
                begin
                    KeyOfRow := Row.Key1;
                    Row.Key1 := 5;
                    Row.Key1 := KeyOfRow;
                end;
            'key same':
                Row.Key1 := Row.Key1;
            'key validated':
                begin
                    KeyOfRow := Row.Key1;
                    Row.Validate(Key1, 5);
                    Row.Validate(Key1, KeyOfRow);
                end;
            'key evaluated':
                begin
                    KeyOfRow := Row.Key1;
                    Evaluate(Row.Key1, '5');
                    Evaluate(Row.Key1, Format(KeyOfRow));
                end;
            'position':
                begin
                    KeyPosition := Row.GetPosition(false);
                    CopyOfRow.Key1 := 5;
                    Row.SetPosition(CopyOfRow.GetPosition(false));
                    Row.SetPosition(KeyPosition);
                end;
            'insert again':
                if Row.Insert() then;
            'failed run', 'successful run':
                begin
                    Commit();
                    Row.Info := CopyStr(Step, 1, MaxStrLen(Row.Info));
                    if not Codeunit.Run(Codeunit::"REC CalcFields Blob Run", Row) then
                        ClearLastError();
                    Row.Info := '';
                end;
            'init':
                Row.Init();
            'second row':
                begin
                    Row.Key1 := 2;
                    Row.Insert();
                end;
            'first row':
                Row.Key1 := 1;
            'rename':
                if not Row.IsEmpty() then
                    Row.Rename(8);
            'delete and insert':
                if not Row.IsEmpty() then begin
                    Row.Delete();
                    Row.Insert();
                end;
            'key none', 'key empty', 'key filled':
                begin
                    if Step <> 'key none' then
                        StoreOther(Row, 9, Step = 'key filled');
                    Row.Key1 := 9;
                end;
            else
                ChangeRow(Row, Step);
        end;
    end;

    local procedure StoreOther(var Row: Record "REC CalcFields Blob Row"; Key1: Integer; Filled: Boolean)
    var
        TempOther: Record "REC CalcFields Blob Row" temporary;
    begin
        if not Row.IsTemporary() then begin
            if Filled then
                StoreRow(Key1, 'other')
            else
                StoreRow(Key1, '');
            exit;
        end;
        TempOther.Copy(Row, true);
        TempOther.Init();
        Clear(TempOther.Content);
        TempOther.Key1 := Key1;
        if Filled then
            WriteContent(TempOther, 'other');
        TempOther.Insert();
    end;

    // Another record variable changes the row of Row. For a temporary record that variable shares its table.
    local procedure ChangeRow(var Row: Record "REC CalcFields Blob Row"; Step: Text)
    var
        TempOther: Record "REC CalcFields Blob Row" temporary;
        Other: Record "REC CalcFields Blob Row";
    begin
        if Row.IsTemporary() then begin
            TempOther.Copy(Row, true);
            ChangeRowWith(TempOther, Step);
        end else
            ChangeRowWith(Other, Step);
    end;

    local procedure ChangeRowWith(var Other: Record "REC CalcFields Blob Row"; Step: Text)
    begin
        if not Other.Get(1) then
            exit;
        case Step of
            'other clears':
                begin
                    Clear(Other.Content);
                    Other.Modify();
                end;
            'other fills':
                begin
                    WriteContent(Other, 'other');
                    Other.Modify();
                end;
            'other info':
                begin
                    Other.Info := 'o';
                    Other.Modify();
                end;
            'other deletes':
                Other.Delete();
            'other replaces':
                begin
                    Other.Delete();
                    Clear(Other);
                    Other.Key1 := 1;
                    Other.Insert();
                end;
            'other renames':
                Other.Rename(6);
            else
                Error('Unknown step %1', Step);
        end;
    end;

    local procedure CalcAndRead(var Row: Record "REC CalcFields Blob Row"; ReadStep: Text): Text
    var
        RowRef: RecordRef;
        IS: InStream;
        OS: OutStream;
        T: Text;
        Result: Text;
    begin
        case ReadStep of
            '':
                Row.CalcFields(Content);
            'twice':
                begin
                    Row.CalcFields(Content);
                    Row.CalcFields(Content);
                end;
            'both':
                Row.CalcFields(Second, Content);
            'table procedure':
                Row.CalcContent();
            'codeunit run':
                Codeunit.Run(Codeunit::"REC CalcFields Blob Run", Row);
            'value parameter':
                exit(CalcByValue(Row));
            'recordref':
                begin
                    RowRef.GetTable(Row);
                    RowRef.Field(Row.FieldNo(Content)).CalcField();
                    RowRef.SetTable(Row);
                end;
            'instream':
                begin
                    Row.Content.CreateInStream(IS);
                    Row.CalcFields(Content);
                    IS.ReadText(T);
                    exit(T + '/' + ReadContent(Row));
                end;
            'outstream':
                begin
                    Row.Content.CreateOutStream(OS);
                    Row.CalcFields(Content);
                    OS.WriteText('ZZ');
                end;
            'two fields', 'three fields':
                begin
                    if ReadStep = 'two fields' then
                        Row.CalcFields(Content, Second)
                    else
                        Row.CalcFields(Content, Second, Third);
                    Row.Second.CreateInStream(IS);
                    IS.ReadText(T);
                    Result := ReadContent(Row) + ' second=' + T;
                    Clear(IS);
                    Row.Third.CreateInStream(IS);
                    IS.ReadText(T);
                    exit(Result + ' third=' + T);
                end;
            'uncompressed':
                begin
                    Row.CalcFields(Uncompressed);
                    Row.Uncompressed.CreateInStream(IS);
                    IS.ReadText(T);
                    exit(L.HasValueText(Row.Uncompressed.HasValue()) + T);
                end;
            'extension':
                begin
                    Row.CalcFields(Added);
                    Row.Added.CreateInStream(IS);
                    IS.ReadText(T);
                    exit(L.HasValueText(Row.Added.HasValue()) + T);
                end;
            else
                Error('Unknown read %1', ReadStep);
        end;
        exit(ReadContent(Row));
    end;

    local procedure CalcByValue(Row: Record "REC CalcFields Blob Row"): Text
    begin
        Row.CalcFields(Content);
        exit(ReadContent(Row));
    end;

    local procedure ReadContent(var Row: Record "REC CalcFields Blob Row"): Text
    var
        IS: InStream;
        T: Text;
        HV: Boolean;
    begin
        HV := Row.Content.HasValue();
        Row.Content.CreateInStream(IS);
        IS.ReadText(T);
        exit(L.HasValueText(HV) + T);
    end;

    // A record that holds 'new' is moved into a stored record: its row is empty, holds 'old' or does not exist. 'then assigned': the
    // Blob gets 'stored' after the move.
    local procedure RecordMoveCells(var Observer: Codeunit "Probe Observer"; SourceState: Text; Way: Text)
    var
        RowState: Text;
    begin
        foreach RowState in 'empty,filled,none'.Split(',') do begin
            RecordMoveCell(Observer, SourceState, Way, RowState, false);
            RecordMoveCell(Observer, SourceState, Way, RowState, true);
        end;
    end;

    local procedure RecordMoveCell(var Observer: Codeunit "Probe Observer"; SourceState: Text; Way: Text; RowState: Text; ThenAssign: Boolean)
    var
        Row: Record "REC CalcFields Blob Row";
        StoredSource: Record "REC CalcFields Blob Row";
        TemporarySource: Record "REC CalcFields Blob Row" temporary;
        Name: Text;
    begin
        Row.DeleteAll();
        Name := RowState;
        if ThenAssign then
            Name += ' then assigned';
        case RowState of
            'empty':
                StoreRow(1, '');
            'filled':
                StoreRow(1, 'old');
        end;
        if SourceState = 'stored calculated' then begin
            StoreRow(3, 'new');
            StoredSource.Get(3);
            StoredSource.CalcFields(Content);
            StoredSource.Key1 := 1;
            MoveRecord(Row, StoredSource, Way);
        end else begin
            TemporarySource.Key1 := 1;
            if SourceState <> 'temporary unsaved' then
                WriteContent(TemporarySource, 'new');
            TemporarySource.Insert();
            case SourceState of
                'temporary calculated':
                    begin
                        TemporarySource.Get(1);
                        TemporarySource.CalcFields(Content);
                    end;
                'temporary unsaved':
                    FillContent(TemporarySource, 'assign');
            end;
            MoveRecord(Row, TemporarySource, Way);
        end;
        if ThenAssign then
            FillContent(Row, 'assign stored');
        Row.CalcFields(Content);
        Observer.Observe(Name, ReadContent(Row));
        if not Row.Modify() then
            exit;
        Clear(StoredSource);
        StoredSource.Get(1);
        StoredSource.CalcFields(Content);
        Observer.Observe(Name + ' saved', ReadContent(StoredSource));
    end;

    local procedure MoveRecord(var Row: Record "REC CalcFields Blob Row"; var Source: Record "REC CalcFields Blob Row"; Way: Text)
    var
        SourceRef: RecordRef;
    begin
        case Way of
            'assign':
                Row := Source;
            'settable':
                begin
                    SourceRef.GetTable(Source);
                    SourceRef.SetTable(Row);
                end;
            'copy':
                Row.Copy(Source);
            'transferfields':
                Row.TransferFields(Source);
        end;
    end;

    local procedure TemporaryTableCells(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "REC CalcFields Blob Temp Table";
        Source: Record "REC CalcFields Blob Row" temporary;
        Target: Text;
        Fill: Text;
        IS: InStream;
        OS: OutStream;
        T: Text;
    begin
        WriteContent(Source, 'new');
        foreach Target in 'inserted,filled,none'.Split(',') do
            foreach Fill in 'assign,write'.Split(',') do begin
                Row.DeleteAll();
                Clear(Row);
                Row.Key1 := 1;
                if Target = 'filled' then begin
                    Row.Content.CreateOutStream(OS);
                    OS.WriteText('old');
                end;
                if Target <> 'none' then
                    Row.Insert();
                if Fill = 'assign' then
                    Row.Content := Source.Content
                else begin
                    Row.Content.CreateOutStream(OS);
                    OS.WriteText('new');
                end;
                Row.CalcFields(Content);
                Clear(IS);
                Row.Content.CreateInStream(IS);
                IS.ReadText(T);
                Observer.Observe(Target + ' ' + Fill, L.HasValueText(Row.Content.HasValue()) + T);
            end;
    end;

    // The value in hand is saved: written by the record's own Insert or Modify, or loaded with CalcFields.
    local procedure SavedCells(var Observer: Codeunit "Probe Observer"; HowSaved: Text; AfterStep: Text)
    var
        Row: Record "REC CalcFields Blob Row";
    begin
        Row.Key1 := 1;
        case HowSaved of
            'inserted':
                begin
                    WriteContent(Row, 'mine');
                    Row.Insert();
                end;
            'modified':
                begin
                    Row.Insert();
                    WriteContent(Row, 'mine');
                    Row.Modify();
                end;
            'loaded':
                begin
                    StoreRow(1, 'mine');
                    Row.Get(1);
                    Row.CalcFields(Content);
                end;
        end;
        Between(Row, AfterStep);
        Observer.Observe('after', CalcAndRead(Row, ''));
    end;
}

// local object: the probe needs a table with several Blob fields of different kinds and a table procedure that works on its own Rec.
table 97794 "REC CalcFields Blob Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { DataClassification = SystemMetadata; }
        field(2; Content; Blob) { DataClassification = SystemMetadata; }
        field(3; Info; Text[30]) { DataClassification = SystemMetadata; }
        field(4; Second; Blob) { DataClassification = SystemMetadata; }
        field(5; Third; Blob) { DataClassification = SystemMetadata; }
        field(6; Uncompressed; Blob) { DataClassification = SystemMetadata; Compressed = false; }
    }

    keys
    {
        key(PK; Key1) { Clustered = true; }
    }

    procedure AssignContent(var Source: Record "REC CalcFields Blob Row")
    begin
        Content := Source.Content;
    end;

    procedure CalcContent()
    begin
        CalcFields(Content);
    end;
}

// local object: a Blob field that a table extension adds is one of the kinds under test.
tableextension 97795 "REC CalcFields Blob Ext" extends "REC CalcFields Blob Row"
{
    fields
    {
        field(97795; Added; Blob) { DataClassification = SystemMetadata; }
    }
}

// local object: a table whose own definition makes every record temporary.
table 97796 "REC CalcFields Blob Temp Table"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { DataClassification = SystemMetadata; }
        field(2; Content; Blob) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

// local object: Codeunit.Run needs a codeunit with TableNo. Info says what it does: 'fill' assigns the source, 'failed run' fails, 'successful run' does nothing, else CalcFields.
codeunit 97797 "REC CalcFields Blob Run"
{
    TableNo = "REC CalcFields Blob Row";

    trigger OnRun()
    var
        Source: Record "REC CalcFields Blob Row" temporary;
        OS: OutStream;
    begin
        case Rec.Info of
            'failed run':
                Error('fails');
            'successful run':
                exit;
        end;
        if Rec.Info <> 'fill' then begin
            Rec.CalcFields(Content);
            exit;
        end;
        Rec.Info := '';
        Source.Content.CreateOutStream(OS);
        OS.WriteText('new');
        Rec.Content := Source.Content;
    end;
}
