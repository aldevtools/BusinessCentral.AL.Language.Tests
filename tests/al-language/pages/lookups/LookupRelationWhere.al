// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160); own tables 91570 and 91573, log codeunit 91572, pages 91571 and 91574 to 91577,
//   test codeunit 91578; appended cells: tables 51457 and 51458, pages 51457 to 51461
// local object: the TableRelation with a where() clause, on a table field and on a page control, and the pages are what is under test
// Area: the lookup list a TableRelation "LKW Child".Code where(...) opens: the rows it shows, the filters OnOpenPage reads on Rec in
//   filter groups 0 to 9, what TestPage.Filter.GetFilter of the filtered field answers, and the value the control shows after OK or Cancel.
//   The relation is on the table field or on the page control; the where() is field() (with a value and with the host field blank),
//   const() or filter(); the host is a StandardDialog over a temporary record, a StandardDialog over a stored table, a Card over a stored
//   table and a StandardDialog over page variables.
// Rows of the related table (Parent Code/Code): /N1, P1/A1, P1/A2, P2/B1, P2/B2. A reading is
//   rows=<codes walked with First/Next> value=<control after Lookup> tpfilter=<TestPage.Filter.GetFilter("Parent Code")>
//   groups=<g<n>=Rec.GetFilters() of every filter group of the lookup page that has one>.
// Derived, from pinned tests:
//   - rows of a field() relation and of a const() and a filter() relation on a table field: LTP133RelationLookups.Codeunit.al
//     (P133_Lookup_WhereFieldOfTheSameRecord, P133_Lookup_ConstFilterWithTwoValues);
//   - a const() relation on a page control filters the list in filter group 0: PxControls.al (PX_Lookup_LkWhere, "g0=Descr: Open");
//   - TestPage.Filter.GetFilter of the filtered field answers the value of a field() relation: LTCFPageLeads.Codeunit.al
//     (FlowFieldRelation_LookupFilter, "filter=V1");
//   - OK writes the row the handler stands on, Cancel leaves the value: TRLTests.Codeunit.al.
// Not derived, measured by corpus CI on the cells as of commit f256540a43, all as first guessed: filter group 0 for a table-field relation
//   and for field() and filter() on a control; the blank host field filters for the blank value (only /N1 shows); a filter() relation reads as
//   written (P2|''); a control of a page without a source table behaves the same; New() on a StandardDialog after OpenNew works.
// The cells appended at the end ("More shapes") are measured up to commit 38c8c89737; their Editable()/Enabled() readings are guesses. There:
//   a 12 character field() value raises and no list opens; a control or page that is not editable or enabled still writes the pick; a list with no
//   row has no OK action; filter() of a value with a blank reads P 2|''; a DrillDownPageId without a LookupPageId ends in a NullReferenceException.
// Not measured here: a lookup opened while the control holds a value and the list has rows (LTY80LKTests.Codeunit.al pins that without where()),
//   and field() in the relation of a control on a page without a source table (does not compile, AL0186).
// BC versions: 27, 28, 29

table 91570 "LKW Child"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKW Child List";

    fields
    {
        field(1; "Parent Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Parent Code", "Code") { Clustered = true; }
    }
}

page 91571 "LKW Child List"
{
    PageType = List;
    SourceTable = "LKW Child";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LKW Log";
        Groups: Text;
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Groups += 'g' + Format(i) + '=' + Rec.GetFilters() + ';';
        end;
        Rec.FilterGroup(0);
        Log.SetGroups(Groups);
    end;
}

codeunit 91572 "LKW Log"
{
    SingleInstance = true;

    var
        Groups: Text;

    procedure SetGroups(NewGroups: Text)
    begin
        Groups := NewGroups;
    end;

    procedure GetGroups(): Text
    begin
        exit(Groups);
    end;
}

table 91573 "LKW Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Parent Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(3; "By Field"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Child".Code where("Parent Code" = field("Parent Code"));
        }
        field(4; "By Const"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Child".Code where("Parent Code" = const('P2'));
        }
        field(5; "By Filter"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Child".Code where("Parent Code" = filter('P2' | ''));
        }
        field(6; "Plain 1"; Code[10]) { DataClassification = SystemMetadata; }
        field(7; "Plain 2"; Code[10]) { DataClassification = SystemMetadata; }
        field(8; "Plain 3"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 91574 "LKW Temp Dialog"
{
    PageType = StandardDialog;
    SourceTable = "LKW Host";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field(FieldByField; Rec."By Field") { ApplicationArea = All; }
                field(FieldByConst; Rec."By Const") { ApplicationArea = All; }
                field(FieldByFilter; Rec."By Filter") { ApplicationArea = All; }
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = field("Parent Code")); }
                field(CtlByConst; Rec."Plain 2") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = const('P2')); }
                field(CtlByFilter; Rec."Plain 3") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = filter('P2' | '')); }
            }
        }
    }
}

page 91575 "LKW Card"
{
    PageType = Card;
    SourceTable = "LKW Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field(FieldByField; Rec."By Field") { ApplicationArea = All; }
                field(FieldByConst; Rec."By Const") { ApplicationArea = All; }
                field(FieldByFilter; Rec."By Filter") { ApplicationArea = All; }
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = field("Parent Code")); }
                field(CtlByConst; Rec."Plain 2") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = const('P2')); }
                field(CtlByFilter; Rec."Plain 3") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = filter('P2' | '')); }
            }
        }
    }
}

page 91576 "LKW Stored Dialog"
{
    PageType = StandardDialog;
    SourceTable = "LKW Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field(FieldByField; Rec."By Field") { ApplicationArea = All; }
                field(FieldByConst; Rec."By Const") { ApplicationArea = All; }
                field(FieldByFilter; Rec."By Filter") { ApplicationArea = All; }
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = field("Parent Code")); }
                field(CtlByConst; Rec."Plain 2") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = const('P2')); }
                field(CtlByFilter; Rec."Plain 3") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = filter('P2' | '')); }
            }
        }
    }
}

page 91577 "LKW Variable Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(VarByConst; ConstVar) { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = const('P2')); }
                field(VarByFilter; FilterVar) { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = filter('P2' | '')); }
            }
        }
    }

    var
        ConstVar: Code[10];
        FilterVar: Code[10];
}

codeunit 91578 "LKW Lookup Where Relation"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LKW Log";
        Choice: Text;
        Rows: Text;
        TpFilter: Text;

    local procedure Initialize(NewChoice: Text)
    var
        Child: Record "LKW Child";
        Host: Record "LKW Host";
    begin
        Observer.Discard();
        Child.DeleteAll();
        Host.DeleteAll();
        AddChild('', 'N1');
        AddChild('P1', 'A1');
        AddChild('P1', 'A2');
        AddChild('P2', 'B1');
        AddChild('P2', 'B2');
        Log.SetGroups('');
        Choice := NewChoice;
        Rows := 'handler not run';
        TpFilter := '';
    end;

    local procedure AddChild(ParentCode: Code[10]; ChildCode: Code[10])
    var
        Child: Record "LKW Child";
    begin
        Child.Init();
        Child."Parent Code" := ParentCode;
        Child."Code" := ChildCode;
        Child.Insert();
    end;

    local procedure AddHost(ParentCode: Code[10])
    var
        Host: Record "LKW Host";
    begin
        Host.Init();
        Host."No." := 'H1';
        Host."Parent Code" := ParentCode;
        Host.Insert();
    end;

    local procedure Check(Value: Text; Expected: Text)
    begin
        Observer.Observe('reading', 'rows=' + Rows + ' value=' + Value + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups());
        Observer.Expect('reading', Expected);
        Observer.Verify();
    end;

    // Choice: FIRST = First() and OK, SECOND = First(), Next() and OK, CANCEL = First(), Next() and Cancel.
    [ModalPageHandler]
    procedure ChildListHandler(var L: TestPage "LKW Child List")
    begin
        TpFilter := L.Filter.GetFilter("Parent Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        if Choice <> 'FIRST' then
            L.Next();
        if Choice = 'CANCEL' then
            L.Cancel().Invoke()
        else
            L.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_FieldByField_FirstRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_FieldByField_SecondRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('SECOND');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_FieldByField_Cancel()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('CANCEL');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value= tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_FieldByField_BlankHostField()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=N1, value=N1 tpfilter='''' groups=g0=Parent Code: '''';');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_FieldByConst_FirstRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.FieldByConst.Lookup();
        Value := P.FieldByConst.Value();
        P.Close();
        Check(Value, 'rows=B1,B2, value=B1 tpfilter=P2 groups=g0=Parent Code: P2;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_FieldByFilter_FirstRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.FieldByFilter.Lookup();
        Value := P.FieldByFilter.Value();
        P.Close();
        Check(Value, 'rows=N1,B1,B2, value=N1 tpfilter=P2|'''' groups=g0=Parent Code: P2|'''';');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_ControlByField_FirstRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.CtlByField.Lookup();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_ControlByField_SecondRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('SECOND');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.CtlByField.Lookup();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_ControlByField_BlankHostField()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P.CtlByField.Lookup();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Value, 'rows=N1, value=N1 tpfilter='''' groups=g0=Parent Code: '''';');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_ControlByConst_SecondRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('SECOND');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.CtlByConst.Lookup();
        Value := P.CtlByConst.Value();
        P.Close();
        Check(Value, 'rows=B1,B2, value=B2 tpfilter=P2 groups=g0=Parent Code: P2;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure TempDialog_ControlByFilter_SecondRow_OK()
    var
        P: TestPage "LKW Temp Dialog";
        Value: Text;
    begin
        Initialize('SECOND');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.CtlByFilter.Lookup();
        Value := P.CtlByFilter.Value();
        P.Close();
        Check(Value, 'rows=N1,B1,B2, value=B1 tpfilter=P2|'''' groups=g0=Parent Code: P2|'''';');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure StoredDialog_FieldByField_SecondRow_OK()
    var
        P: TestPage "LKW Stored Dialog";
        Value: Text;
    begin
        Initialize('SECOND');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure Card_OpenNew_FieldByField_FirstRow_OK()
    var
        P: TestPage "LKW Card";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure Card_OpenNew_FieldByField_BlankHostField()
    var
        P: TestPage "LKW Card";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenNew();
        P.New();
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=N1, value=N1 tpfilter='''' groups=g0=Parent Code: '''';');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure Card_OpenEdit_FieldByField_SecondRow_OK()
    var
        P: TestPage "LKW Card";
        Value: Text;
    begin
        Initialize('SECOND');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure Card_OpenEdit_FieldByField_Cancel()
    var
        P: TestPage "LKW Card";
        Value: Text;
    begin
        Initialize('CANCEL');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        P.FieldByField.Lookup();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value= tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure Card_OpenEdit_FieldByConst_SecondRow_OK()
    var
        P: TestPage "LKW Card";
        Value: Text;
    begin
        Initialize('SECOND');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        P.FieldByConst.Lookup();
        Value := P.FieldByConst.Value();
        P.Close();
        Check(Value, 'rows=B1,B2, value=B2 tpfilter=P2 groups=g0=Parent Code: P2;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure Card_OpenEdit_ControlByField_FirstRow_OK()
    var
        P: TestPage "LKW Card";
        Value: Text;
    begin
        Initialize('FIRST');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        P.CtlByField.Lookup();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 groups=g0=Parent Code: P1;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure Card_OpenEdit_ControlByConst_FirstRow_OK()
    var
        P: TestPage "LKW Card";
        Value: Text;
    begin
        Initialize('FIRST');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        P.CtlByConst.Lookup();
        Value := P.CtlByConst.Value();
        P.Close();
        Check(Value, 'rows=B1,B2, value=B1 tpfilter=P2 groups=g0=Parent Code: P2;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure VariableDialog_ControlByConst_SecondRow_OK()
    var
        P: TestPage "LKW Variable Dialog";
        Value: Text;
    begin
        Initialize('SECOND');
        P.OpenEdit();
        P.VarByConst.Lookup();
        Value := P.VarByConst.Value();
        P.Close();
        Check(Value, 'rows=B1,B2, value=B2 tpfilter=P2 groups=g0=Parent Code: P2;');
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure VariableDialog_ControlByFilter_FirstRow_OK()
    var
        P: TestPage "LKW Variable Dialog";
        Value: Text;
    begin
        Initialize('FIRST');
        P.OpenEdit();
        P.VarByFilter.Lookup();
        Value := P.VarByFilter.Value();
        P.Close();
        Check(Value, 'rows=N1,B1,B2, value=N1 tpfilter=P2|'''' groups=g0=Parent Code: P2|'''';');
    end;

    // ---- More shapes (appended; the cells above keep their lines)
    // Measured by corpus CI on the cells as of commit 38c8c89737, the same on 27.5, 28.5 and 29.0:
    //   - a Code[20] value that fits reads like the cells above; 12 characters against a Code[10] related field raise StringLengthExceeded out of
    //     Lookup() and no list opens (LongHostField_*);
    //   - a control with Editable = false or Enabled = false, and a page with Editable = false: the list opens and the pick is written and stored;
    //   - a filtered list with no row: invoking OK fails (TestActionNotFound, the list has no OK action); Cancel leaves the value (NoMatchingRow_*);
    //   - filter() of a quoted value with a blank reads P 2|'' in the filter text, without quotes (SpacedFilter_*). The value is in single quotes:
    //     in double quotes, const() and filter() of a Code field do not compile (AL0186), on a table field or on a control;
    //   - a related table with a DrillDownPageId and no LookupPageId: Lookup() ends the test with a NullReferenceException that the TryFunction
    //     does not catch (DrillDownPageOnly_*, kept as procedures that are not tests).
    // Guesses, the next CI run decides: what Editable() and Enabled() of the looked-up control answer in the *NotEditable* and *NotEnabled* cells.

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure LongHostField_ValueFits_SecondRow_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost2('', 'P1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_FieldByLong(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByLong.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure LongHostField_TwelveCharacters()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost2('', 'ABCDEFGHIJKL');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_FieldByLong(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByLong.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=TestWrapped:StringLengthExceeded: The length of the string is 12, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKL rows=handler not run value= tpfilter= groups=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure LongHostField_Control_ValueFits_SecondRow_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost2('', 'P1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_CtlByLong(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.CtlByLong.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure LongHostField_Control_TwelveCharacters()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost2('', 'ABCDEFGHIJKL');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_CtlByLong(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.CtlByLong.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=TestWrapped:StringLengthExceeded: The length of the string is 12, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKL rows=handler not run value= tpfilter= groups=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure ControlNotEditable_SecondRow_OK()
    var
        P: TestPage "LKW Card Ctl NotEditable";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardCtlNotEditable_FieldByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        Reading += ' editable=' + Format(P.FieldByField.Editable());  // guess
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Field";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1; editable=No stored=A2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure ControlNotEnabled_SecondRow_OK()
    var
        P: TestPage "LKW Card Ctl NotEnabled";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardCtlNotEnabled_FieldByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        Reading += ' editable=' + Format(P.FieldByField.Editable()) + ' enabled=' + Format(P.FieldByField.Enabled());  // guess
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Field";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1; editable=Yes enabled=No stored=A2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure PageNotEditable_SecondRow_OK()
    var
        P: TestPage "LKW Card Page NotEditable";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardPageNotEditable_FieldByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        Reading += ' editable=' + Format(P.FieldByField.Editable());  // guess
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Field";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1; editable=No stored=A2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure ControlRelationNotEditable_SecondRow_OK()
    var
        P: TestPage "LKW Card Ctl NotEditable";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost('P1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardCtlNotEditable_CtlByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.CtlByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        Reading += ' editable=' + Format(P.CtlByField.Editable());  // guess
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."Plain 1";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1; editable=No stored=A2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure NoMatchingRow_Blank_OK()
    var
        P: TestPage "LKW Card";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost('P9');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_Card_FieldByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Field";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=TestActionNotFound: The built-in action = OK is not found on the page. rows= value= tpfilter=P9 groups=g0=Parent Code: P9; stored=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure NoMatchingRow_Blank_Cancel()
    var
        P: TestPage "LKW Card";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('CANCEL');
        AddHost('P9');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_Card_FieldByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Field";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows= value= tpfilter=P9 groups=g0=Parent Code: P9; stored=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure NoMatchingRow_Held_OK()
    var
        P: TestPage "LKW Card";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost('P9');
        Host.Get('H1');
        Host."By Field" := 'A1';
        Host.Modify();
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_Card_FieldByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Field";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=TestActionNotFound: The built-in action = OK is not found on the page. rows= value=A1 tpfilter=P9 groups=g0=Parent Code: P9; stored=A1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure NoMatchingRow_Held_Cancel()
    var
        P: TestPage "LKW Card";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('CANCEL');
        AddHost('P9');
        Host.Get('H1');
        Host."By Field" := 'A1';
        Host.Modify();
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_Card_FieldByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Field";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows= value=A1 tpfilter=P9 groups=g0=Parent Code: P9; stored=A1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure NoMatchingRow_Const_OK()
    var
        P: TestPage "LKW Card";
        Host: Record "LKW Host";
        Child: Record "LKW Child";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost('P1');
        Child.SetRange("Parent Code", 'P2');
        Child.DeleteAll();
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_Card_FieldByConst(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldByConst.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."By Const";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=TestActionNotFound: The built-in action = OK is not found on the page. rows= value= tpfilter=P2 groups=g0=Parent Code: P2; stored=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure NoMatchingRow_ControlByField_OK()
    var
        P: TestPage "LKW Card";
        Host: Record "LKW Host";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost('P9');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_Card_CtlByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.CtlByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Host.Get('H1');
        Reading += ' stored=' + Host."Plain 1";
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=TestActionNotFound: The built-in action = OK is not found on the page. rows= value= tpfilter=P9 groups=g0=Parent Code: P9; stored=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure SpacedConst_TableField_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost2('', '');
        AddChild('P 2', 'C1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_FieldSpacedConst(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldSpacedConst.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=C1, value=C1 tpfilter=P 2 groups=g0=Parent Code: P 2;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure SpacedFilter_TableField_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost2('', '');
        AddChild('P 2', 'C1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_FieldSpacedFilter(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.FieldSpacedFilter.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=N1,C1, value=N1 tpfilter=P 2|'''' groups=g0=Parent Code: P 2|'''';');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure SpacedConst_Control_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost2('', '');
        AddChild('P 2', 'C1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_CtlSpacedConst(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.CtlSpacedConst.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=C1, value=C1 tpfilter=P 2 groups=g0=Parent Code: P 2;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChildListHandler')]
    procedure SpacedFilter_Control_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('FIRST');
        AddHost2('', '');
        AddChild('P 2', 'C1');
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_CtlSpacedFilter(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.CtlSpacedFilter.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Child List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=N1,C1, value=N1 tpfilter=P 2|'''' groups=g0=Parent Code: P 2|'''';');
        Observer.Verify();
    end;

    // BC 27.5, 28.5 and 29.0: Lookup() ends the test with "Unexpected CLR exception thrown.: System.NullReferenceException", which the
    // TryFunction does not catch, so this is not a test. The expected reading below is the unconfirmed first guess.
    local procedure DrillDownPageOnly_ByField_SecondRow_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost2('P1', '');
        SeedDrill();
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_DrillByField(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.DrillByField.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Drill List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2, value=A2 tpfilter=P1 groups=g0=Parent Code: P1;');
        Observer.Verify();
    end;

    // BC 27.5, 28.5 and 29.0: Lookup() ends the test with "Unexpected CLR exception thrown.: System.NullReferenceException", which the
    // TryFunction does not catch, so this is not a test. The expected reading below is the unconfirmed first guess.
    local procedure DrillDownPageOnly_ByConst_SecondRow_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost2('P1', '');
        SeedDrill();
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_DrillByConst(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.DrillByConst.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Drill List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=B1,B2, value=B2 tpfilter=P2 groups=g0=Parent Code: P2;');
        Observer.Verify();
    end;

    // BC 27.5, 28.5 and 29.0: Lookup() ends the test with "Unexpected CLR exception thrown.: System.NullReferenceException", which the
    // TryFunction does not catch, so this is not a test. The expected reading below is the unconfirmed first guess.
    local procedure DrillDownPageOnly_NoWhere_SecondRow_OK()
    var
        P: TestPage "LKW Card More";
        Outcome: Text;
        Reading: Text;
    begin
        Initialize('SECOND');
        AddHost2('P1', '');
        SeedDrill();
        P.OpenEdit();
        P.GoToKey('H1');
        Outcome := LookupOutcome(TryLookup_CardMore_DrillPlain(P));
        Reading := 'lookup=' + Outcome + ' rows=' + Rows + ' value=' + P.DrillPlain.Value() + ' tpfilter=' + TpFilter + ' groups=' + Log.GetGroups();
        // A registered handler that Lookup() did not call would fail the test: use it up here, after the reading is taken.
        if Rows = 'handler not run' then
            Page.RunModal(Page::"LKW Drill List");
        P.Close();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'lookup=none rows=A1,A2,B1,B2, value=A2 tpfilter= groups=');
        Observer.Verify();
    end;

    local procedure LookupOutcome(Ok: Boolean): Text
    var
        Result: Text;
    begin
        if Ok then
            exit('none');
        Result := GetLastErrorCode() + ': ' + GetLastErrorText();
        ClearLastError();
        exit(Result);
    end;

    local procedure AddHost2(ParentCode: Code[10]; LongParent: Code[20])
    var
        Host: Record "LKW Host More";
    begin
        Host.DeleteAll();
        Host.Init();
        Host."No." := 'H1';
        Host."Parent Code" := ParentCode;
        Host."Long Parent" := LongParent;
        Host.Insert();
    end;

    local procedure SeedDrill()
    var
        Drill: Record "LKW Drill";
        Child: Record "LKW Child";
    begin
        Drill.DeleteAll();
        if Child.FindSet() then
            repeat
                if Child."Parent Code" <> '' then begin
                    Drill."Parent Code" := Child."Parent Code";
                    Drill."Code" := Child."Code";
                    Drill.Insert();
                end;
            until Child.Next() = 0;
    end;

    [ModalPageHandler]
    procedure DrillListHandler(var L: TestPage "LKW Drill List")
    begin
        TpFilter := L.Filter.GetFilter("Parent Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        if Choice <> 'FIRST' then
            L.Next();
        if Choice = 'CANCEL' then
            L.Cancel().Invoke()
        else
            L.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_FieldByLong(var P: TestPage "LKW Card More")
    begin
        P.FieldByLong.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_CtlByLong(var P: TestPage "LKW Card More")
    begin
        P.CtlByLong.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardCtlNotEditable_FieldByField(var P: TestPage "LKW Card Ctl NotEditable")
    begin
        P.FieldByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardCtlNotEnabled_FieldByField(var P: TestPage "LKW Card Ctl NotEnabled")
    begin
        P.FieldByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardPageNotEditable_FieldByField(var P: TestPage "LKW Card Page NotEditable")
    begin
        P.FieldByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardCtlNotEditable_CtlByField(var P: TestPage "LKW Card Ctl NotEditable")
    begin
        P.CtlByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_Card_FieldByField(var P: TestPage "LKW Card")
    begin
        P.FieldByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_Card_FieldByConst(var P: TestPage "LKW Card")
    begin
        P.FieldByConst.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_Card_CtlByField(var P: TestPage "LKW Card")
    begin
        P.CtlByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_FieldSpacedConst(var P: TestPage "LKW Card More")
    begin
        P.FieldSpacedConst.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_FieldSpacedFilter(var P: TestPage "LKW Card More")
    begin
        P.FieldSpacedFilter.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_CtlSpacedConst(var P: TestPage "LKW Card More")
    begin
        P.CtlSpacedConst.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_CtlSpacedFilter(var P: TestPage "LKW Card More")
    begin
        P.CtlSpacedFilter.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_DrillByField(var P: TestPage "LKW Card More")
    begin
        P.DrillByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_DrillByConst(var P: TestPage "LKW Card More")
    begin
        P.DrillByConst.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_CardMore_DrillPlain(var P: TestPage "LKW Card More")
    begin
        P.DrillPlain.Lookup();
    end;
}

table 51457 "LKW Host More"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Parent Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(3; "Long Parent"; Code[20]) { DataClassification = SystemMetadata; }
        field(4; "By Long"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Child".Code where("Parent Code" = field("Long Parent"));
        }
        field(5; "Spaced Const"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Child".Code where("Parent Code" = const('P 2'));
        }
        field(6; "Spaced Filter"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Child".Code where("Parent Code" = filter('P 2' | ''));
        }
        field(7; "Drill By Field"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Drill".Code where("Parent Code" = field("Parent Code"));
        }
        field(8; "Drill By Const"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Drill".Code where("Parent Code" = const('P2'));
        }
        field(9; "Drill Plain"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKW Drill".Code;
        }
        field(10; "Plain 1"; Code[10]) { DataClassification = SystemMetadata; }
        field(11; "Plain 2"; Code[10]) { DataClassification = SystemMetadata; }
        field(12; "Plain 3"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 51458 "LKW Drill"
{
    DataClassification = SystemMetadata;
    DrillDownPageId = "LKW Drill List";

    fields
    {
        field(1; "Parent Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Parent Code", "Code") { Clustered = true; }
    }
}

page 51457 "LKW Card More"
{
    PageType = Card;
    SourceTable = "LKW Host More";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field("Long Parent"; Rec."Long Parent") { ApplicationArea = All; }
                field(FieldByLong; Rec."By Long") { ApplicationArea = All; }
                field(CtlByLong; Rec."Plain 1") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = field("Long Parent")); }
                field(FieldSpacedConst; Rec."Spaced Const") { ApplicationArea = All; }
                field(FieldSpacedFilter; Rec."Spaced Filter") { ApplicationArea = All; }
                field(CtlSpacedConst; Rec."Plain 2") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = const('P 2')); }
                field(CtlSpacedFilter; Rec."Plain 3") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = filter('P 2' | '')); }
                field(DrillByField; Rec."Drill By Field") { ApplicationArea = All; }
                field(DrillByConst; Rec."Drill By Const") { ApplicationArea = All; }
                field(DrillPlain; Rec."Drill Plain") { ApplicationArea = All; }
            }
        }
    }
}

page 51458 "LKW Card Ctl NotEditable"
{
    PageType = Card;
    SourceTable = "LKW Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field(FieldByField; Rec."By Field") { ApplicationArea = All; Editable = false; }
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; Editable = false; TableRelation = "LKW Child".Code where("Parent Code" = field("Parent Code")); }
            }
        }
    }
}

page 51459 "LKW Card Ctl NotEnabled"
{
    PageType = Card;
    SourceTable = "LKW Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field(FieldByField; Rec."By Field") { ApplicationArea = All; Enabled = false; }
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; Enabled = false; TableRelation = "LKW Child".Code where("Parent Code" = field("Parent Code")); }
            }
        }
    }
}

page 51460 "LKW Card Page NotEditable"
{
    PageType = Card;
    SourceTable = "LKW Host";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field(FieldByField; Rec."By Field") { ApplicationArea = All; }
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; TableRelation = "LKW Child".Code where("Parent Code" = field("Parent Code")); }
            }
        }
    }
}

page 51461 "LKW Drill List"
{
    PageType = List;
    SourceTable = "LKW Drill";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Parent Code"; Rec."Parent Code") { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LKW Log";
        Groups: Text;
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Groups += 'g' + Format(i) + '=' + Rec.GetFilters() + ';';
        end;
        Rec.FilterGroup(0);
        Log.SetGroups(Groups);
    end;
}
