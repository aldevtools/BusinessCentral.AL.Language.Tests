// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160); own tables 62736 to 62741, pages 62736 to 62739, log codeunit 62742, test codeunit 62743
// local object: the parts of the lookup list page and of the related table are what the cells vary
// Area: the all-together cell of LookupRelationWhereLists.al (lookup list H) with further facts of list pages and their tables, and 40 rows in
//   the filtered view. Page: a repeater with ShowCaption = false; Image on the action group and the action, Caption and ToolTip; a shown
//   FlowField column (exist with two FlowFilters); a shown Boolean column over a field with InitValue = true and Editable = false; eight more
//   hidden columns, one over a field with its own TableRelation where(); RunPageLink with three links; DataCaptionFields naming a hidden field
//   that is not filtered; ApplicationArea other than All. Table: five secondary keys, a DropDown fieldgroup, two FlowFields and two
//   FlowFilters, three DataCaptionFields, LookupPageId without DrillDownPageId, field triggers, a procedure and an integration event.
//   Cell J has all of it; J0 is J without the FlowField column.
// A reading is that of LookupRelationWhereLists.al, plus first=<Slot Code the first First() of the handler lands on>:
//   rows=<Slot Codes walked with First/Next> first= value=<control after Lookup> tpfilter=<TestPage.Filter.GetFilter("Area Code")>
//   log=<what ran of the host page, the related table and the lookup list, in order> got=<OnAfterGetRecord ran,OnAfterGetCurrRecord ran>.
// Every expected value is a guess; the corpus CI run of this file is the measurement. The guess: none of the added facts changes what cell H of
//   LookupRelationWhereLists.al reads, all 40 rows are walked, and First() lands on the first of them.
// BC versions: 27, 28, 29

table 62736 "LKF Area"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 62739 "LKF Usage"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(2; "Area Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(3; "Slot Code"; Code[20]) { DataClassification = SystemMetadata; }
        field(4; "Used On"; Date) { DataClassification = SystemMetadata; }
        field(5; Sort; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 62740 "LKF Note"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Area Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Slot Code"; Code[20]) { DataClassification = SystemMetadata; }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }
}

page 62738 "LKF Note Card"
{
    PageType = Card;
    SourceTable = "LKF Note";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 62742 "LKF Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        GotRecord: Boolean;
        GotCurrent: Boolean;

    procedure Clear()
    begin
        Entries := '';
        GotRecord := false;
        GotCurrent := false;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Record()
    begin
        GotRecord := true;
    end;

    procedure Current()
    begin
        GotCurrent := true;
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Got(): Text
    begin
        exit(Format(GotRecord) + ',' + Format(GotCurrent));
    end;
}

table 62737 "LKF Slot J"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKF Slot List J";
    DataCaptionFields = "Area Code", "Slot Code", Title;

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKF Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKF Log";
            begin
                Log.Add('validate area');
            end;
        }
        field(2; "Slot Code"; Code[20])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;

            trigger OnValidate()
            var
                Log: Codeunit "LKF Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LKF Log";
            begin
                Log.Add('validate title');
            end;
        }
        field(4; Active; Boolean)
        {
            DataClassification = SystemMetadata;
            InitValue = true;
            Editable = false;
        }
        field(5; "Date Filter"; Date) { FieldClass = FlowFilter; }
        field(6; "Sort Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(7; "In Use"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LKF Usage" where("Area Code" = field("Area Code"), "Slot Code" = field("Slot Code"), "Used On" = field("Date Filter"), Sort = field("Sort Filter")));
            Editable = false;
        }
        field(8; "Use Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LKF Usage" where("Area Code" = field("Area Code"), "Slot Code" = field("Slot Code")));
            Editable = false;
        }
        field(9; "Ref Area"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKF Area";
        }
        field(10; "Ref Slot"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKF Note"."Slot Code" where("Area Code" = field("Ref Area"));
        }
        field(12; "Extra 1"; Text[20]) { DataClassification = SystemMetadata; }
        field(13; "Extra 2"; Text[20]) { DataClassification = SystemMetadata; }
        field(14; "Extra 3"; Text[20]) { DataClassification = SystemMetadata; }
        field(15; "Extra 4"; Text[20]) { DataClassification = SystemMetadata; }
        field(16; "Extra 5"; Text[20]) { DataClassification = SystemMetadata; }
        field(17; "Extra 6"; Text[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
        key(ByTitle; Title) { }
        key(ByActive; Active) { }
        key(ByRefArea; "Ref Area", "Ref Slot") { }
        key(ByExtra1; "Extra 1") { }
        key(ByExtra2; "Extra 2") { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Slot Code", Title) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('delete');
    end;

    procedure FullTitle(): Text
    begin
        OnBeforeFullTitle(Rec);
        exit("Slot Code" + ' ' + Title);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeFullTitle(var Slot: Record "LKF Slot J")
    begin
    end;
}

page 62736 "LKF Slot List J"
{
    PageType = List;
    SourceTable = "LKF Slot J";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    DataCaptionFields = "Ref Area";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowCaption = false;

                field("Area Code"; Rec."Area Code") { ApplicationArea = All; Visible = false; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = Basic, Suite; }
                field("In Use"; Rec."In Use") { ApplicationArea = All; }
                field(Active; Rec.Active) { ApplicationArea = Suite; }
                field(Title; Rec.Title) { ApplicationArea = All; Visible = false; }
                field("Ref Area"; Rec."Ref Area") { ApplicationArea = All; Visible = false; }
                field("Ref Slot"; Rec."Ref Slot") { ApplicationArea = All; Visible = false; }
                field("Extra 1"; Rec."Extra 1") { ApplicationArea = All; Visible = false; }
                field("Extra 2"; Rec."Extra 2") { ApplicationArea = All; Visible = false; }
                field("Extra 3"; Rec."Extra 3") { ApplicationArea = All; Visible = false; }
                field("Extra 4"; Rec."Extra 4") { ApplicationArea = All; Visible = false; }
                field("Extra 5"; Rec."Extra 5") { ApplicationArea = All; Visible = false; }
                field("Extra 6"; Rec."Extra 6") { ApplicationArea = All; Visible = false; }
            }
        }
        area(FactBoxes)
        {
            systempart(RecordLinks; Links) { ApplicationArea = All; Visible = false; }
            systempart(RecordNotes; Notes) { ApplicationArea = All; Visible = false; }
        }
    }

    actions
    {
        area(Navigation)
        {
            group(Related)
            {
                Caption = 'Related';
                Image = Allocations;

                action(OpenNote)
                {
                    ApplicationArea = Basic;
                    Image = List;
                    ToolTip = 'Opens the note of the slot.';
                    RunObject = page "LKF Note Card";
                    RunPageLink = "Area Code" = field("Area Code"), "Slot Code" = field("Slot Code"), Title = field(Title);
                }
            }
        }
        area(Processing)
        {
            action(Touch)
            {
                ApplicationArea = Suite;

                trigger OnAction()
                var
                    Log: Codeunit "LKF Log";
                begin
                    Log.Add('action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Record();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Current();
    end;
}

table 62738 "LKF Slot J0"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKF Slot List J0";
    DataCaptionFields = "Area Code", "Slot Code", Title;

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKF Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKF Log";
            begin
                Log.Add('validate area');
            end;
        }
        field(2; "Slot Code"; Code[20])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;

            trigger OnValidate()
            var
                Log: Codeunit "LKF Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LKF Log";
            begin
                Log.Add('validate title');
            end;
        }
        field(4; Active; Boolean)
        {
            DataClassification = SystemMetadata;
            InitValue = true;
            Editable = false;
        }
        field(5; "Date Filter"; Date) { FieldClass = FlowFilter; }
        field(6; "Sort Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(7; "In Use"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LKF Usage" where("Area Code" = field("Area Code"), "Slot Code" = field("Slot Code"), "Used On" = field("Date Filter"), Sort = field("Sort Filter")));
            Editable = false;
        }
        field(8; "Use Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LKF Usage" where("Area Code" = field("Area Code"), "Slot Code" = field("Slot Code")));
            Editable = false;
        }
        field(9; "Ref Area"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKF Area";
        }
        field(10; "Ref Slot"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKF Note"."Slot Code" where("Area Code" = field("Ref Area"));
        }
        field(12; "Extra 1"; Text[20]) { DataClassification = SystemMetadata; }
        field(13; "Extra 2"; Text[20]) { DataClassification = SystemMetadata; }
        field(14; "Extra 3"; Text[20]) { DataClassification = SystemMetadata; }
        field(15; "Extra 4"; Text[20]) { DataClassification = SystemMetadata; }
        field(16; "Extra 5"; Text[20]) { DataClassification = SystemMetadata; }
        field(17; "Extra 6"; Text[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
        key(ByTitle; Title) { }
        key(ByActive; Active) { }
        key(ByRefArea; "Ref Area", "Ref Slot") { }
        key(ByExtra1; "Extra 1") { }
        key(ByExtra2; "Extra 2") { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Slot Code", Title) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('delete');
    end;

    procedure FullTitle(): Text
    begin
        OnBeforeFullTitle(Rec);
        exit("Slot Code" + ' ' + Title);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeFullTitle(var Slot: Record "LKF Slot J0")
    begin
    end;
}

page 62737 "LKF Slot List J0"
{
    PageType = List;
    SourceTable = "LKF Slot J0";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    DataCaptionFields = "Ref Area";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowCaption = false;

                field("Area Code"; Rec."Area Code") { ApplicationArea = All; Visible = false; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = Basic, Suite; }
                field(Active; Rec.Active) { ApplicationArea = Suite; }
                field(Title; Rec.Title) { ApplicationArea = All; Visible = false; }
                field("Ref Area"; Rec."Ref Area") { ApplicationArea = All; Visible = false; }
                field("Ref Slot"; Rec."Ref Slot") { ApplicationArea = All; Visible = false; }
                field("Extra 1"; Rec."Extra 1") { ApplicationArea = All; Visible = false; }
                field("Extra 2"; Rec."Extra 2") { ApplicationArea = All; Visible = false; }
                field("Extra 3"; Rec."Extra 3") { ApplicationArea = All; Visible = false; }
                field("Extra 4"; Rec."Extra 4") { ApplicationArea = All; Visible = false; }
                field("Extra 5"; Rec."Extra 5") { ApplicationArea = All; Visible = false; }
                field("Extra 6"; Rec."Extra 6") { ApplicationArea = All; Visible = false; }
            }
        }
        area(FactBoxes)
        {
            systempart(RecordLinks; Links) { ApplicationArea = All; Visible = false; }
            systempart(RecordNotes; Notes) { ApplicationArea = All; Visible = false; }
        }
    }

    actions
    {
        area(Navigation)
        {
            group(Related)
            {
                Caption = 'Related';
                Image = Allocations;

                action(OpenNote)
                {
                    ApplicationArea = Basic;
                    Image = List;
                    ToolTip = 'Opens the note of the slot.';
                    RunObject = page "LKF Note Card";
                    RunPageLink = "Area Code" = field("Area Code"), "Slot Code" = field("Slot Code"), Title = field(Title);
                }
            }
        }
        area(Processing)
        {
            action(Touch)
            {
                ApplicationArea = Suite;

                trigger OnAction()
                var
                    Log: Codeunit "LKF Log";
                begin
                    Log.Add('action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Record();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Current();
    end;
}

table 62741 "LKF Pick"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Area Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(3; Note; Text[30]) { DataClassification = SystemMetadata; }
        field(10; "Slot J"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKF Slot J"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(11; "Slot J0"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKF Slot J0"."Slot Code" where("Area Code" = field("Area Code"));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 62739 "LKF Pick Dialog"
{
    PageType = StandardDialog;
    SourceTable = "LKF Pick";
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
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(SlotJ; Rec."Slot J") { ApplicationArea = All; Importance = Additional; }
                field(SlotJ0; Rec."Slot J0") { ApplicationArea = All; Importance = Additional; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('open');
        Rec.Note := 'opened';
        CurrPage.Update();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LKF Log";
    begin
        Log.Add('query');
        exit(true);
    end;
}

codeunit 62743 "LKF Lookup List Facts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LKF Log";
        Rows: Text;
        FirstRow: Text;
        TpFilter: Text;

    [Test]
    [HandlerFunctions('HandlerJ')]
    procedure ListWithFurtherFacts_FirstRow_OK()
    var
        P: TestPage "LKF Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotJ.Lookup();
        Value := P.SlotJ.Value();
        P.Close();
        Check(Value, 'rows=R01,R02,R03,R04,R05,R06,R07,R08,R09,R10,R11,R12,R13,R14,R15,R16,R17,R18,R19,R20,R21,R22,R23,R24,R25,R26,R27,R28,R29,R30,R31,R32,R33,R34,R35,R36,R37,R38,R39,R40, first=R01 value=R01 tpfilter=P1 log=open;query; got=Yes,Yes'); // guess
    end;

    [Test]
    [HandlerFunctions('HandlerJ0')]
    procedure ListWithoutTheFlowFieldColumn_FirstRow_OK()
    var
        P: TestPage "LKF Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotJ0.Lookup();
        Value := P.SlotJ0.Value();
        P.Close();
        Check(Value, 'rows=R01,R02,R03,R04,R05,R06,R07,R08,R09,R10,R11,R12,R13,R14,R15,R16,R17,R18,R19,R20,R21,R22,R23,R24,R25,R26,R27,R28,R29,R30,R31,R32,R33,R34,R35,R36,R37,R38,R39,R40, first=R01 value=R01 tpfilter=P1 log=open;query; got=Yes,Yes'); // guess
    end;

    // Area P1 has the slots R01 to R40, area P2 has B1; R01 and R03 are in use.
    local procedure Initialize()
    var
        Region: Record "LKF Area";
        SlotJ: Record "LKF Slot J";
        SlotJ0: Record "LKF Slot J0";
        Usage: Record "LKF Usage";
        i: Integer;
    begin
        Observer.Discard();
        Region.DeleteAll();
        Region."Code" := 'P1';
        Region.Insert();
        Region."Code" := 'P2';
        Region.Insert();
        SlotJ.DeleteAll();
        SlotJ0.DeleteAll();
        for i := 1 to 40 do begin
            SlotJ.Init();
            SlotJ."Area Code" := 'P1';
            SlotJ."Slot Code" := 'R' + Format(i, 2, '<Integer,2><Filler Character,0>');
            SlotJ.Insert();
            SlotJ0.Init();
            SlotJ0."Area Code" := 'P1';
            SlotJ0."Slot Code" := SlotJ."Slot Code";
            SlotJ0.Insert();
        end;
        SlotJ."Area Code" := 'P2';
        SlotJ."Slot Code" := 'B1';
        SlotJ.Insert();
        SlotJ0."Area Code" := 'P2';
        SlotJ0."Slot Code" := 'B1';
        SlotJ0.Insert();
        Usage.DeleteAll();
        Usage."Area Code" := 'P1';
        Usage."Entry No." := 1;
        Usage."Slot Code" := 'R01';
        Usage.Insert();
        Usage."Entry No." := 2;
        Usage."Slot Code" := 'R03';
        Usage.Insert();
        Log.Clear();
        Rows := 'handler not run';
        FirstRow := '';
        TpFilter := '';
    end;

    local procedure Check(Value: Text; Expected: Text)
    begin
        Observer.Observe('reading', 'rows=' + Rows + ' first=' + FirstRow + ' value=' + Value + ' tpfilter=' + TpFilter + ' log=' + Log.Get() + ' got=' + Log.Got());
        Observer.Expect('reading', Expected);
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlerJ(var L: TestPage "LKF Slot List J")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        FirstRow := 'none';
        if L.First() then begin
            FirstRow := L."Slot Code".Value();
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        end;
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerJ0(var L: TestPage "LKF Slot List J0")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        FirstRow := 'none';
        if L.First() then begin
            FirstRow := L."Slot Code".Value();
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        end;
        if L.First() then;
        L.OK().Invoke();
    end;
}
