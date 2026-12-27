// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 63980..63983 (PNL XRW Row, PNL XRW Log, PNL XRW Subscribers, PNL XRW Tests)
// local object: the view of the record (filters, current key, order, marks) at the Validate is under test
// Probe (al-runner issue 6924, runner PR 10433): the xRec an OnAfterValidateEvent subscriber and the table procedure it calls read, when the
//   record variable has a view. Rows A, B, C stored (Val a, b, a). Per cell: Get('A'), a view line, Validate(Name, 'n'). Each reader ('A' the
//   subscriber, 'X' the table procedure it calls) logs the view of xRec and of Rec: GetFilters, CurrentKey, Ascending, MarkedOnly, Mark, Count,
//   then Code/Val/Name. View lines: SetRange(Val,'a'), SetFilter(Code,'A|C'), SetCurrentKey(Val) with Ascending(false), Mark(true) with
//   MarkedOnly(true), a filter in FilterGroup(2); each on a stored record and on a temporary record. Key cells: Validate of the key field
//   Code to a stored key, to a key not stored, and on a temporary record that holds row A.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines. X equals A in every cell. On a stored record xRec carries the
//   view of the variable (filters, key, order, marked only, count), the same as Rec. On a temporary record xRec has the default view
//   (no filter, primary key, ascending, no marks, all rows) while Rec keeps its view. Validate of the key field: xRec keeps the old key,
//   Rec the new one, whether or not the new key is stored.
// Not measured: Validate through a table extension field, Validate with an extension OnBeforeValidate or OnAfterValidate, other fields, other callers.
// BC versions: 27, 28, 29

table 63980 "PNL XRW Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Val; Code[20]) { DataClassification = SystemMetadata; }
        field(3; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    procedure ReadX()
    var
        Log: Codeunit "PNL XRW Log";
    begin
        Log.Put('X ' + Log.View(xRec) + ' | ' + Log.View(Rec));
    end;
}

codeunit 63981 "PNL XRW Log"
{
    SingleInstance = true;
    var
        Lines: Text;

    procedure Put(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ## ';
        Lines += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;

    procedure View(var R: Record "PNL XRW Row"): Text
    begin
        exit('[' + R.GetFilters() + '] k=' + R.CurrentKey() + ' asc=' + Format(R.Ascending()) + ' mo=' + Format(R.MarkedOnly()) +
            ' mk=' + Format(R.Mark()) + ' n=' + Format(R.Count()) + ' ' + R."Code" + '/' + R.Val + '/' + R.Name);
    end;
}

codeunit 63982 "PNL XRW Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"PNL XRW Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AfterName(var Rec: Record "PNL XRW Row"; var xRec: Record "PNL XRW Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "PNL XRW Log";
    begin
        Log.Put('A ' + Log.View(xRec) + ' | ' + Log.View(Rec));
        Rec.ReadX();
    end;

    [EventSubscriber(ObjectType::Table, Database::"PNL XRW Row", 'OnAfterValidateEvent', 'Code', false, false)]
    local procedure AfterCode(var Rec: Record "PNL XRW Row"; var xRec: Record "PNL XRW Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "PNL XRW Log";
    begin
        Log.Put('A ' + Log.View(xRec) + ' | ' + Log.View(Rec));
        Rec.ReadX();
    end;
}

codeunit 63983 "PNL XRW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PNL XRW Log";

    local procedure Seed(var R: Record "PNL XRW Row")
    var
        Row: Record "PNL XRW Row";
    begin
        Row.DeleteAll();
        Log.Take();
        R.Reset();
        R.DeleteAll();
        Add(R, 'A', 'a');
        Add(R, 'B', 'b');
        Add(R, 'C', 'a');
    end;

    local procedure Add(var R: Record "PNL XRW Row"; Code: Code[20]; Val: Code[20])
    begin
        R.Init();
        R."Code" := Code;
        R.Val := Val;
        R.Name := 'x';
        R.Insert();
    end;

    [Test]
    procedure Validate_Name_Stored_RangeVal()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Stored_RangeVal: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n ## X [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Stored_FilterCodes()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Stored_FilterCodes: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.SetFilter("Code", '%1|%2', 'A', 'C');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/x | [Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/n ## X [Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/x | [Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Expect('after', '[Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Stored_KeyDesc()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Stored_KeyDesc: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.SetCurrentKey(Val); R.Ascending(false);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [] k=Val asc=No mo=No mk=No n=3 A/A/x | [] k=Val asc=No mo=No mk=No n=3 A/A/n ## X [] k=Val asc=No mo=No mk=No n=3 A/A/x | [] k=Val asc=No mo=No mk=No n=3 A/A/n');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Stored_MarkedOnly()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Stored_MarkedOnly: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.Mark(true); R.MarkedOnly(true);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/n ## X [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/n');
        Observer.Expect('after', '[Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Stored_FilterGroup()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Stored_FilterGroup: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.FilterGroup(2); R.SetRange(Val, 'a'); R.FilterGroup(0);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=2 A/A/x | [] k=Code asc=Yes mo=No mk=No n=2 A/A/n ## X [] k=Code asc=Yes mo=No mk=No n=2 A/A/x | [] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Temp_RangeVal()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Temp_RangeVal: the file header describes the cells.
    var
        R: Record "PNL XRW Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Temp_FilterCodes()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Temp_FilterCodes: the file header describes the cells.
    var
        R: Record "PNL XRW Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        R.SetFilter("Code", '%1|%2', 'A', 'C');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/n ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Expect('after', '[Code: A|C] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Temp_KeyDesc()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Temp_KeyDesc: the file header describes the cells.
    var
        R: Record "PNL XRW Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        R.SetCurrentKey(Val); R.Ascending(false);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Val asc=No mo=No mk=No n=3 A/A/n ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Val asc=No mo=No mk=No n=3 A/A/n');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Temp_MarkedOnly()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Temp_MarkedOnly: the file header describes the cells.
    var
        R: Record "PNL XRW Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        R.Mark(true); R.MarkedOnly(true);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/n ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/n');
        Observer.Expect('after', '[Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_Temp_FilterGroup()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_Temp_FilterGroup: the file header describes the cells.
    var
        R: Record "PNL XRW Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        R.FilterGroup(2); R.SetRange(Val, 'a'); R.FilterGroup(0);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Log.View(R));
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=2 A/A/n ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=2 A/A/n');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Key_StoredNewKey()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Key_StoredNewKey: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.Validate("Code", 'B');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=3 B/A/x ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=3 B/A/x');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Key_NotStored()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Key_NotStored: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.Validate("Code", 'Z');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=3 Z/A/x ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=3 Z/A/x');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Key_TempHoldsRowA()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Key_TempHoldsRowA: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
        T: Record "PNL XRW Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        T := R;
        T.Insert();
        T.Validate("Code", 'Z');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=1 A/A/x | [] k=Code asc=Yes mo=No mk=No n=1 Z/A/x ## X [] k=Code asc=Yes mo=No mk=No n=1 A/A/x | [] k=Code asc=Yes mo=No mk=No n=1 Z/A/x');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Name_NoView_Control()
    // CLAIM: xRec read by the subscriber and by the table procedure in cell Validate_Name_NoView_Control: the file header describes the cells.
    var
        R: Record "PNL XRW Row";
    begin
        Seed(R);
        R.Get('A');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n ## X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n');
        Observer.Verify();
    end;
}
