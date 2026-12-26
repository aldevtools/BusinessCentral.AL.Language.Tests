// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160); own tables 93870 to 93874, pages 93870 to 93876, log codeunit 93870, test codeunit 93871
// local object: the value behind the where() condition, what the lookup list's code does to the filters and the host page are what the cells vary
// Area: the lookup of a TableRelation with where(), next to LookupRelationWhere.al: values that hold filter characters (field() on the table field
//   and on the page control, const() on both), a lookup list whose action, OnAfterGetCurrRecord or OnOpenPage changes the filters, a Card over a
//   temporary record and a StandardDialog over a stored table opened with OpenEdit.
// Rows of "TEL Child" (Parent Code/Code): /N1, P1/A1, P1/A2, P2/B1, P2/B2, R&D/X1, R/X2, D/X3, A|B/P1, A/P2, B/P3, A*/S1, AX/S2, A..B/T1, AA/T2,
//   C/Z9. The other three related tables hold the first five. Every code is in one row only.
// A reading is l=<error code of Lookup()> h=<handler calls> rows=<codes walked with First/Next> tpfilter=<TestPage.Filter.GetFilter("Parent Code")>
//   value=<control after Lookup> parent=<"Parent Code" of the host page> groups=<g<n>=Rec.GetFilters() of every filter group, read in the lookup
//   list's OnOpenPage before its own code>. The handler picks the first row with OK. A cell with an action adds after=<rows after the action>
//   tpfilter2= codefilter=<GetFilter("Code")>; rows= and tpfilter= are those before it. A difference raises the whole reading.
// Every expected value is a guess; the corpus CI run of this file is the measurement. The reason of each guess stands above its test.
// BC versions: 27, 28, 29

table 93870 "TEL Child"
{
    DataClassification = SystemMetadata;
    LookupPageId = "TEL Child List";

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

table 93871 "TEL Act Child"
{
    DataClassification = SystemMetadata;
    LookupPageId = "TEL Act List";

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

table 93872 "TEL Cur Child"
{
    DataClassification = SystemMetadata;
    LookupPageId = "TEL Cur List";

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

table 93873 "TEL Open Child"
{
    DataClassification = SystemMetadata;
    LookupPageId = "TEL Open List";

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

page 93870 "TEL Child List"
{
    PageType = List;
    SourceTable = "TEL Child";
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
        Log: Codeunit "TEL Log";
        Groups: Text;
        i: Integer;
    begin
        Groups := '';
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Groups += 'g' + Format(i) + '=' + Rec.GetFilters() + ';';
        end;
        Rec.FilterGroup(0);
        Log.SetGroups(Groups);
    end;
}

page 93871 "TEL Act List"
{
    PageType = List;
    SourceTable = "TEL Act Child";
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

    actions
    {
        area(Processing)
        {
            action(RemoveFilter)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange("Parent Code");
                    CurrPage.Update(false);
                end;
            }
            action(ReplaceFilter)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange("Parent Code", 'P2');
                    CurrPage.Update(false);
                end;
            }
            action(AddFilter)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange("Code", 'A2');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TEL Log";
        Groups: Text;
        i: Integer;
    begin
        Groups := '';
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Groups += 'g' + Format(i) + '=' + Rec.GetFilters() + ';';
        end;
        Rec.FilterGroup(0);
        Log.SetGroups(Groups);
    end;
}

page 93872 "TEL Cur List"
{
    PageType = List;
    SourceTable = "TEL Cur Child";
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
        Log: Codeunit "TEL Log";
        Groups: Text;
        i: Integer;
    begin
        Groups := '';
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Groups += 'g' + Format(i) + '=' + Rec.GetFilters() + ';';
        end;
        Rec.FilterGroup(0);
        Log.SetGroups(Groups);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Rec.SetRange("Parent Code", 'P2');
    end;
}

page 93873 "TEL Open List"
{
    PageType = List;
    SourceTable = "TEL Open Child";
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
        Log: Codeunit "TEL Log";
        Groups: Text;
        i: Integer;
    begin
        Groups := '';
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Groups += 'g' + Format(i) + '=' + Rec.GetFilters() + ';';
        end;
        Rec.FilterGroup(0);
        Log.SetGroups(Groups);
        case Log.GetMode() of
            'REPLACE':
                Rec.SetRange("Parent Code", 'P2');
            'REMOVE':
                Rec.SetRange("Parent Code");
        end;
    end;
}

table 93874 "TEL Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Parent Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(3; "By Field"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "TEL Child".Code where("Parent Code" = field("Parent Code"));
        }
        field(4; "By Const"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "TEL Child".Code where("Parent Code" = const('R&D'));
        }
        field(5; "Plain 1"; Code[10]) { DataClassification = SystemMetadata; }
        field(6; "Plain 2"; Code[10]) { DataClassification = SystemMetadata; }
        field(7; "By Act"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "TEL Act Child".Code where("Parent Code" = field("Parent Code"));
        }
        field(8; "By Cur"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "TEL Cur Child".Code where("Parent Code" = field("Parent Code"));
        }
        field(9; "By Open"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "TEL Open Child".Code where("Parent Code" = field("Parent Code"));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 93874 "TEL Temp Dialog"
{
    PageType = StandardDialog;
    SourceTable = "TEL Host";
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
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; TableRelation = "TEL Child".Code where("Parent Code" = field("Parent Code")); }
                field(FieldByConst; Rec."By Const") { ApplicationArea = All; }
                field(CtlByConst; Rec."Plain 2") { ApplicationArea = All; TableRelation = "TEL Child".Code where("Parent Code" = const('R&D')); }
                field(ByAct; Rec."By Act") { ApplicationArea = All; }
                field(ByCur; Rec."By Cur") { ApplicationArea = All; }
                field(ByOpen; Rec."By Open") { ApplicationArea = All; }
            }
        }
    }
}

page 93875 "TEL Temp Card"
{
    PageType = Card;
    SourceTable = "TEL Host";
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
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; TableRelation = "TEL Child".Code where("Parent Code" = field("Parent Code")); }
            }
        }
    }
}

page 93876 "TEL Stored Dialog"
{
    PageType = StandardDialog;
    SourceTable = "TEL Host";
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
                field(CtlByField; Rec."Plain 1") { ApplicationArea = All; TableRelation = "TEL Child".Code where("Parent Code" = field("Parent Code")); }
            }
        }
    }
}

codeunit 93870 "TEL Log"
{
    SingleInstance = true;

    var
        Groups: Text;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        Groups := '';
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure SetGroups(NewGroups: Text)
    begin
        Groups := NewGroups;
    end;

    procedure GetGroups(): Text
    begin
        exit(Groups);
    end;
}

codeunit 93871 "TEL Lookup Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TEL Log";
        Rows: Text;
        FirstRows: Text;
        AfterText: Text;
        TpFilter: Text;
        HostParent: Text;
        Value: Text;
        Handled: Integer;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure TableField_Field_Ampersand()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('R&D');
        LookupCode := Outcome(TryLookup_TempDialog_FieldByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=X1, tpfilter=''R&D'' value=X1 parent=R&D groups=g0=Parent Code: ''R&D'';');
    end;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure Control_Field_Ampersand()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('R&D');
        LookupCode := Outcome(TryLookup_TempDialog_CtlByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=X1, tpfilter=''R&D'' value=X1 parent=R&D groups=g0=Parent Code: ''R&D'';');
    end;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure TableField_Field_Pipe()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('A|B');
        LookupCode := Outcome(TryLookup_TempDialog_FieldByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=P1, tpfilter=''A|B'' value=P1 parent=A|B groups=g0=Parent Code: ''A|B'';');
    end;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure Control_Field_Pipe()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('A|B');
        LookupCode := Outcome(TryLookup_TempDialog_CtlByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=P1, tpfilter=''A|B'' value=P1 parent=A|B groups=g0=Parent Code: ''A|B'';');
    end;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure TableField_Field_Star()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('A*');
        LookupCode := Outcome(TryLookup_TempDialog_FieldByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=S1, tpfilter=''A*'' value=S1 parent=A* groups=g0=Parent Code: ''A*'';');
    end;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure Control_Field_Star()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('A*');
        LookupCode := Outcome(TryLookup_TempDialog_CtlByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=S1, tpfilter=''A*'' value=S1 parent=A* groups=g0=Parent Code: ''A*'';');
    end;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure TableField_Field_Range()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('A..B');
        LookupCode := Outcome(TryLookup_TempDialog_FieldByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=T1, tpfilter=''A..B'' value=T1 parent=A..B groups=g0=Parent Code: ''A..B'';');
    end;

    // Guess: the value of the host field filters as one value, not as filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure Control_Field_Range()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('A..B');
        LookupCode := Outcome(TryLookup_TempDialog_CtlByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=T1, tpfilter=''A..B'' value=T1 parent=A..B groups=g0=Parent Code: ''A..B'';');
    end;

    // Guess: const() takes a value, not filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure TableField_Const_Ampersand()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        LookupCode := Outcome(TryLookup_TempDialog_FieldByConst(P));
        HostParent := P."Parent Code".Value();
        Value := P.FieldByConst.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=X1, tpfilter=''R&D'' value=X1 parent= groups=g0=Parent Code: ''R&D'';');
    end;

    // Guess: const() takes a value, not filter text.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure Control_Const_Ampersand()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        LookupCode := Outcome(TryLookup_TempDialog_CtlByConst(P));
        HostParent := P."Parent Code".Value();
        Value := P.CtlByConst.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=X1, tpfilter=''R&D'' value=X1 parent= groups=g0=Parent Code: ''R&D'';');
    end;

    // Guess: the list shows every row, and a row outside the condition is refused when it is written.
    [Test]
    [HandlerFunctions('RemoveHandler')]
    procedure Action_RemovesFilter()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempDialog_ByAct(P));
        HostParent := P."Parent Code".Value();
        Value := P.ByAct.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=TestValidation h=1 rows=A1,A2, tpfilter=P1 value= parent=P1 groups=g0=Parent Code: P1; after=N1,A1,A2,B1,B2, tpfilter2= codefilter=');
    end;

    // Guess: the list shows the rows of the other value, and such a row is refused when it is written.
    [Test]
    [HandlerFunctions('ReplaceHandler')]
    procedure Action_ReplacesFilter()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempDialog_ByAct(P));
        HostParent := P."Parent Code".Value();
        Value := P.ByAct.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=TestValidation h=1 rows=A1,A2, tpfilter=P1 value= parent=P1 groups=g0=Parent Code: P1; after=B1,B2, tpfilter2=P2 codefilter=');
    end;

    // Guess: both filters hold, and the row inside the condition is written.
    [Test]
    [HandlerFunctions('AddHandler')]
    procedure Action_AddsFilter()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempDialog_ByAct(P));
        HostParent := P."Parent Code".Value();
        Value := P.ByAct.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=A1,A2, tpfilter=P1 value=A2 parent=P1 groups=g0=Parent Code: P1; after=A2, tpfilter2=P1 codefilter=A2');
    end;

    // Guess: the trigger replaces the filter of the relation, and the picked row is refused.
    [Test]
    [HandlerFunctions('CurHandler')]
    procedure AfterGetCurrRecord_SetsFilter()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempDialog_ByCur(P));
        HostParent := P."Parent Code".Value();
        Value := P.ByCur.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=TestValidation h=1 rows=B1,B2, tpfilter=P2 value= parent=P1 groups=g0=Parent Code: P1;');
    end;

    // Guess: OnOpenPage runs after the relation filtered and replaces it, and the picked row is refused.
    [Test]
    [HandlerFunctions('OpenHandler')]
    procedure OnOpenPage_ReplacesFilter()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('REPLACE');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempDialog_ByOpen(P));
        HostParent := P."Parent Code".Value();
        Value := P.ByOpen.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=TestValidation h=1 rows=B1,B2, tpfilter=P2 value= parent=P1 groups=g0=Parent Code: P1;');
    end;

    // Guess: every row shows, and the first one is refused.
    [Test]
    [HandlerFunctions('OpenHandler')]
    procedure OnOpenPage_RemovesFilter()
    var
        P: TestPage "TEL Temp Dialog";
        LookupCode: Text;
    begin
        Initialize('REMOVE');
        P.OpenNew();
        P.New();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempDialog_ByOpen(P));
        HostParent := P."Parent Code".Value();
        Value := P.ByOpen.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=TestValidation h=1 rows=N1,A1,A2,B1,B2, tpfilter= value= parent=P1 groups=g0=Parent Code: P1;');
    end;

    // Guess: the host page changes nothing.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure TempCard_TableField()
    var
        P: TestPage "TEL Temp Card";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempCard_FieldByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=A1,A2, tpfilter=P1 value=A1 parent=P1 groups=g0=Parent Code: P1;');
    end;

    // Guess: the host page changes nothing.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure TempCard_Control()
    var
        P: TestPage "TEL Temp Card";
        LookupCode: Text;
    begin
        Initialize('');
        P.OpenNew();
        P."Parent Code".SetValue('P1');
        LookupCode := Outcome(TryLookup_TempCard_CtlByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=A1,A2, tpfilter=P1 value=A1 parent=P1 groups=g0=Parent Code: P1;');
    end;

    // Guess: the host page changes nothing.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure StoredDialogOpenEdit_TableField()
    var
        P: TestPage "TEL Stored Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        AddHost('P1');
        P.OpenEdit();
        LookupCode := Outcome(TryLookup_StoredDialog_FieldByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.FieldByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=A1,A2, tpfilter=P1 value=A1 parent=P1 groups=g0=Parent Code: P1;');
    end;

    // Guess: the host page changes nothing.
    [Test]
    [HandlerFunctions('ChildHandler')]
    procedure StoredDialogOpenEdit_Control()
    var
        P: TestPage "TEL Stored Dialog";
        LookupCode: Text;
    begin
        Initialize('');
        AddHost('P1');
        P.OpenEdit();
        LookupCode := Outcome(TryLookup_StoredDialog_CtlByField(P));
        HostParent := P."Parent Code".Value();
        Value := P.CtlByField.Value();
        P.Close();
        Check(Reading(LookupCode), 'l=none h=1 rows=A1,A2, tpfilter=P1 value=A1 parent=P1 groups=g0=Parent Code: P1;');
    end;

    [ModalPageHandler]
    procedure ChildHandler(var L: TestPage "TEL Child List")
    begin
        Handled += 1;
        TpFilter := L.Filter.GetFilter("Parent Code");
        Walk_Child(L);
        // A list without a row has no OK action.
        if L.First() then
            L.OK().Invoke()
        else
            L.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure RemoveHandler(var L: TestPage "TEL Act List")
    begin
        Handled += 1;
        TpFilter := L.Filter.GetFilter("Parent Code");
        Walk_Act(L);
        FirstRows := Rows;
        L.RemoveFilter.Invoke();
        Walk_Act(L);
        AfterText := ' after=' + Rows + ' tpfilter2=' + L.Filter.GetFilter("Parent Code") + ' codefilter=' + L.Filter.GetFilter("Code");
        Rows := FirstRows;
        // A list without a row has no OK action.
        if L.First() then
            L.OK().Invoke()
        else
            L.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure ReplaceHandler(var L: TestPage "TEL Act List")
    begin
        Handled += 1;
        TpFilter := L.Filter.GetFilter("Parent Code");
        Walk_Act(L);
        FirstRows := Rows;
        L.ReplaceFilter.Invoke();
        Walk_Act(L);
        AfterText := ' after=' + Rows + ' tpfilter2=' + L.Filter.GetFilter("Parent Code") + ' codefilter=' + L.Filter.GetFilter("Code");
        Rows := FirstRows;
        // A list without a row has no OK action.
        if L.First() then
            L.OK().Invoke()
        else
            L.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure AddHandler(var L: TestPage "TEL Act List")
    begin
        Handled += 1;
        TpFilter := L.Filter.GetFilter("Parent Code");
        Walk_Act(L);
        FirstRows := Rows;
        L.AddFilter.Invoke();
        Walk_Act(L);
        AfterText := ' after=' + Rows + ' tpfilter2=' + L.Filter.GetFilter("Parent Code") + ' codefilter=' + L.Filter.GetFilter("Code");
        Rows := FirstRows;
        // A list without a row has no OK action.
        if L.First() then
            L.OK().Invoke()
        else
            L.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure CurHandler(var L: TestPage "TEL Cur List")
    begin
        Handled += 1;
        TpFilter := L.Filter.GetFilter("Parent Code");
        Walk_Cur(L);
        // A list without a row has no OK action.
        if L.First() then
            L.OK().Invoke()
        else
            L.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure OpenHandler(var L: TestPage "TEL Open List")
    begin
        Handled += 1;
        TpFilter := L.Filter.GetFilter("Parent Code");
        Walk_Open(L);
        // A list without a row has no OK action.
        if L.First() then
            L.OK().Invoke()
        else
            L.Cancel().Invoke();
    end;

    local procedure Walk_Child(var L: TestPage "TEL Child List")
    begin
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
    end;

    local procedure Walk_Act(var L: TestPage "TEL Act List")
    begin
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
    end;

    local procedure Walk_Cur(var L: TestPage "TEL Cur List")
    begin
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
    end;

    local procedure Walk_Open(var L: TestPage "TEL Open List")
    begin
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
    end;

    [TryFunction]
    local procedure TryLookup_TempDialog_FieldByField(var P: TestPage "TEL Temp Dialog")
    begin
        P.FieldByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempDialog_CtlByField(var P: TestPage "TEL Temp Dialog")
    begin
        P.CtlByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempDialog_FieldByConst(var P: TestPage "TEL Temp Dialog")
    begin
        P.FieldByConst.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempDialog_CtlByConst(var P: TestPage "TEL Temp Dialog")
    begin
        P.CtlByConst.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempDialog_ByAct(var P: TestPage "TEL Temp Dialog")
    begin
        P.ByAct.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempDialog_ByCur(var P: TestPage "TEL Temp Dialog")
    begin
        P.ByCur.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempDialog_ByOpen(var P: TestPage "TEL Temp Dialog")
    begin
        P.ByOpen.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempCard_FieldByField(var P: TestPage "TEL Temp Card")
    begin
        P.FieldByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_TempCard_CtlByField(var P: TestPage "TEL Temp Card")
    begin
        P.CtlByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_StoredDialog_FieldByField(var P: TestPage "TEL Stored Dialog")
    begin
        P.FieldByField.Lookup();
    end;

    [TryFunction]
    local procedure TryLookup_StoredDialog_CtlByField(var P: TestPage "TEL Stored Dialog")
    begin
        P.CtlByField.Lookup();
    end;

    local procedure Initialize(Mode: Text)
    var
        Child: Record "TEL Child";
        Act: Record "TEL Act Child";
        Cur: Record "TEL Cur Child";
        Opened: Record "TEL Open Child";
        Host: Record "TEL Host";
    begin
        // A test that fails before Verify() leaves its observations behind.
        Observer.Discard();
        Child.DeleteAll();
        Act.DeleteAll();
        Cur.DeleteAll();
        Opened.DeleteAll();
        Host.DeleteAll();
        AddChild('', 'N1');
        AddChild('P1', 'A1');
        AddChild('P1', 'A2');
        AddChild('P2', 'B1');
        AddChild('P2', 'B2');
        AddSpecial('R&D', 'X1');
        AddSpecial('R', 'X2');
        AddSpecial('D', 'X3');
        AddSpecial('A|B', 'P1');
        AddSpecial('A', 'P2');
        AddSpecial('B', 'P3');
        AddSpecial('A*', 'S1');
        AddSpecial('AX', 'S2');
        AddSpecial('A..B', 'T1');
        AddSpecial('AA', 'T2');
        AddSpecial('C', 'Z9');
        Log.Reset(Mode);
        Rows := 'handler not run';
        FirstRows := '';
        AfterText := '';
        TpFilter := '';
        HostParent := '';
        Value := '';
        Handled := 0;
    end;

    local procedure AddChild(ParentCode: Code[10]; ChildCode: Code[10])
    var
        Act: Record "TEL Act Child";
        Cur: Record "TEL Cur Child";
        Opened: Record "TEL Open Child";
    begin
        AddSpecial(ParentCode, ChildCode);
        Act."Parent Code" := ParentCode;
        Act."Code" := ChildCode;
        Act.Insert();
        Cur."Parent Code" := ParentCode;
        Cur."Code" := ChildCode;
        Cur.Insert();
        Opened."Parent Code" := ParentCode;
        Opened."Code" := ChildCode;
        Opened.Insert();
    end;

    local procedure AddSpecial(ParentCode: Code[10]; ChildCode: Code[10])
    var
        Child: Record "TEL Child";
    begin
        Child."Parent Code" := ParentCode;
        Child."Code" := ChildCode;
        Child.Insert();
    end;

    local procedure AddHost(ParentCode: Code[10])
    var
        Host: Record "TEL Host";
    begin
        Host."No." := 'H1';
        Host."Parent Code" := ParentCode;
        Host.Insert();
    end;

    local procedure Outcome(Ok: Boolean): Text
    var
        Code: Text;
    begin
        if Ok then
            exit('none');
        Code := GetLastErrorCode();
        ClearLastError();
        exit(Code);
    end;

    local procedure Reading(LookupCode: Text): Text
    begin
        exit('l=' + LookupCode + ' h=' + Format(Handled) + ' rows=' + Rows + ' tpfilter=' + TpFilter + ' value=' + Value + ' parent=' + HostParent + ' groups=' + Log.GetGroups() + AfterText);
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('reading', Actual);
        Observer.Expect('reading', Expected);
        // Verify() shows only a part of a long value, so a difference raises the whole reading.
        if Actual <> Expected then
            Error('reading=[%1]', Actual);
        Observer.Verify();
    end;
}
