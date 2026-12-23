// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160); own tables 91570 and 91573, log codeunit 91572, pages 91571 and 91574 to 91577,
//   test codeunit 91578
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
// Not derived, the CI run decides:
//   - filter group 0 for a relation on a table field, and for field() and filter() on a control;
//   - the whole reading with the host field blank (read here as a filter for the blank value, so only /N1 shows);
//   - the filter text of a filter() relation (read here as written, P2|'');
//   - a relation on a control of a page without a source table;
//   - New() on a StandardDialog after OpenNew.
// Not measured here: a lookup opened while the control holds a value (LTY80LKTests.Codeunit.al pins that without where()), and
//   field() in the relation of a control on a page without a source table (does not compile, AL0186).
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
}
