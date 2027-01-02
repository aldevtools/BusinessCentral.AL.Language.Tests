// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160); own tables 51504 to 51513, pages 51504 to 51513, log codeunit 51514, test codeunit 51515
// local object: the parts of the lookup list page and of the related table are what the cells vary
// Area: the lookup of a TableRelation with where(field()) as LookupRelationWhere.al measures it, with lookup lists that have the parts real list
//   pages have. A StandardDialog over a temporary table: OpenNew, New, SetValue of the filter field, Lookup, First, OK. One list each with
//   DataCaptionFields (page and table), no trigger at all, columns with Visible = false (the filtered one too), systempart Links and Notes with
//   Visible = false, a navigation action with RunObject and RunPageLink, a plain action, OnAfterGetRecord and OnAfterGetCurrRecord; and one list
//   with all of them. No list has an OnOpenPage.
// The related tables: two-field key, "Area Code" Code[10] (NotBlank, Editable = false, its own TableRelation) and "Slot Code" Code[20]
//   (NotBlank), OnInsert, OnModify, OnDelete and OnValidate triggers. The looked-up field is Code[20], its control has Importance = Additional,
//   and the host page has an OnOpenPage that sets another field and calls CurrPage.Update(), and an OnQueryClosePage.
// The host page saves its empty row while it opens (CurrPage.Update), so the test types a "No." on the new row: without it, the SetValue of
//   "Area Code" failed with "The record in table LKR Pick already exists" (commit 38c8c89737, all eight tests). The cause is inferred: the same
//   flow without OnOpenPage (LookupRelationWhere.al, "LKW Temp Dialog") inserts its row.
// A reading is rows=<Slot Codes walked with First/Next> value=<control after Lookup> tpfilter=<TestPage.Filter.GetFilter("Area Code")>
//   log=<what ran of the host page, the related table and the lookup list, in order> got=<Yes/No: OnAfterGetRecord ran, OnAfterGetCurrRecord ran>.
// Derived, from LookupRelationWhere.al: the list shows the rows of the typed area, the filter reads as that value, OK writes the row the handler
//   stands on.
// Not derived, the CI run decides: that none of these parts changes that; that no table trigger and no action trigger runs; that both
//   OnAfterGet triggers run; that the host page runs OnOpenPage once and OnQueryClosePage once.
// BC versions: 27, 28, 29

table 51504 "LKR Area"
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

page 51504 "LKR Area Card"
{
    PageType = Card;
    SourceTable = "LKR Area";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

codeunit 51514 "LKR Log"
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

table 51505 "LKR Slot A"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List A";
    DrillDownPageId = "LKR Slot List A";
    DataCaptionFields = "Area Code", "Slot Code";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51505 "LKR Slot List A"
{
    PageType = List;
    SourceTable = "LKR Slot A";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    DataCaptionFields = "Area Code";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
            }
        }
    }
}

table 51506 "LKR Slot B"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List B";
    DrillDownPageId = "LKR Slot List B";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51506 "LKR Slot List B"
{
    PageType = List;
    SourceTable = "LKR Slot B";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
            }
        }
    }
}

table 51507 "LKR Slot C"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List C";
    DrillDownPageId = "LKR Slot List C";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51507 "LKR Slot List C"
{
    PageType = List;
    SourceTable = "LKR Slot C";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; Visible = false; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; Visible = false; }
            }
        }
    }
}

table 51508 "LKR Slot D"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List D";
    DrillDownPageId = "LKR Slot List D";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51508 "LKR Slot List D"
{
    PageType = List;
    SourceTable = "LKR Slot D";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            systempart(RecordLinks; Links) { ApplicationArea = All; Visible = false; }
            systempart(RecordNotes; Notes) { ApplicationArea = All; Visible = false; }
        }
    }
}

table 51509 "LKR Slot E"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List E";
    DrillDownPageId = "LKR Slot List E";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51509 "LKR Slot List E"
{
    PageType = List;
    SourceTable = "LKR Slot E";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            group(Related)
            {
                action(OpenArea)
                {
                    ApplicationArea = All;
                    RunObject = page "LKR Area Card";
                    RunPageLink = "Code" = field("Area Code");
                }
            }
        }
    }
}

table 51510 "LKR Slot F"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List F";
    DrillDownPageId = "LKR Slot List F";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51510 "LKR Slot List F"
{
    PageType = List;
    SourceTable = "LKR Slot F";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Touch)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LKR Log";
                begin
                    Log.Add('action');
                end;
            }
        }
    }
}

table 51511 "LKR Slot G"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List G";
    DrillDownPageId = "LKR Slot List G";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51511 "LKR Slot List G"
{
    PageType = List;
    SourceTable = "LKR Slot G";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Record();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Current();
    end;
}

table 51512 "LKR Slot H"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LKR Slot List H";
    DrillDownPageId = "LKR Slot List H";
    DataCaptionFields = "Area Code", "Slot Code";

    fields
    {
        field(1; "Area Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            NotBlank = true;
            Editable = false;
            TableRelation = "LKR Area";

            trigger OnValidate()
            var
                Log: Codeunit "LKR Log";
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
                Log: Codeunit "LKR Log";
            begin
                Log.Add('validate slot');
            end;
        }
        field(3; Title; Text[50]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Area Code", "Slot Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('delete');
    end;
}

page 51512 "LKR Slot List H"
{
    PageType = List;
    SourceTable = "LKR Slot H";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    DataCaptionFields = "Area Code";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Area Code"; Rec."Area Code") { ApplicationArea = All; Visible = false; }
                field("Slot Code"; Rec."Slot Code") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; Visible = false; }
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
                action(OpenArea)
                {
                    ApplicationArea = All;
                    RunObject = page "LKR Area Card";
                    RunPageLink = "Code" = field("Area Code");
                }
            }
        }
        area(Processing)
        {
            action(Touch)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LKR Log";
                begin
                    Log.Add('action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Record();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Current();
    end;
}

table 51513 "LKR Pick"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Area Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(3; Note; Text[30]) { DataClassification = SystemMetadata; }
        field(10; "Slot A"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot A"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(11; "Slot B"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot B"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(12; "Slot C"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot C"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(13; "Slot D"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot D"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(14; "Slot E"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot E"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(15; "Slot F"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot F"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(16; "Slot G"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot G"."Slot Code" where("Area Code" = field("Area Code"));
        }
        field(17; "Slot H"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LKR Slot H"."Slot Code" where("Area Code" = field("Area Code"));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 51513 "LKR Pick Dialog"
{
    PageType = StandardDialog;
    SourceTable = "LKR Pick";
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
                field(SlotA; Rec."Slot A") { ApplicationArea = All; Importance = Additional; }
                field(SlotB; Rec."Slot B") { ApplicationArea = All; Importance = Additional; }
                field(SlotC; Rec."Slot C") { ApplicationArea = All; Importance = Additional; }
                field(SlotD; Rec."Slot D") { ApplicationArea = All; Importance = Additional; }
                field(SlotE; Rec."Slot E") { ApplicationArea = All; Importance = Additional; }
                field(SlotF; Rec."Slot F") { ApplicationArea = All; Importance = Additional; }
                field(SlotG; Rec."Slot G") { ApplicationArea = All; Importance = Additional; }
                field(SlotH; Rec."Slot H") { ApplicationArea = All; Importance = Additional; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('open');
        Rec.Note := 'opened';
        CurrPage.Update();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LKR Log";
    begin
        Log.Add('query');
        exit(true);
    end;
}

codeunit 51515 "LKR Lookup Lists"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LKR Log";
        Rows: Text;
        TpFilter: Text;

    [Test]
    [HandlerFunctions('HandlerA')]
    procedure DataCaptionFields_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotA.Lookup();
        Value := P.SlotA.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=No,No');
    end;

    [Test]
    [HandlerFunctions('HandlerB')]
    procedure NoOnOpenPage_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotB.Lookup();
        Value := P.SlotB.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=No,No');
    end;

    [Test]
    [HandlerFunctions('HandlerC')]
    procedure HiddenColumns_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotC.Lookup();
        Value := P.SlotC.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=No,No');
    end;

    [Test]
    [HandlerFunctions('HandlerD')]
    procedure HiddenSystemParts_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotD.Lookup();
        Value := P.SlotD.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=No,No');
    end;

    [Test]
    [HandlerFunctions('HandlerE')]
    procedure NavigationRunObject_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotE.Lookup();
        Value := P.SlotE.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=No,No');
    end;

    [Test]
    [HandlerFunctions('HandlerF')]
    procedure PlainAction_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotF.Lookup();
        Value := P.SlotF.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=No,No');
    end;

    [Test]
    [HandlerFunctions('HandlerG')]
    procedure AfterGetTriggers_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotG.Lookup();
        Value := P.SlotG.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=Yes,Yes');
    end;

    [Test]
    [HandlerFunctions('HandlerH')]
    procedure AllTogether_FirstRow_OK()
    var
        P: TestPage "LKR Pick Dialog";
        Value: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P."No.".SetValue('N1');
        P."Area Code".SetValue('P1');
        P.SlotH.Lookup();
        Value := P.SlotH.Value();
        P.Close();
        Check(Value, 'rows=A1,A2, value=A1 tpfilter=P1 log=open;query; got=Yes,Yes');
    end;

    local procedure Initialize()
    var
        Region: Record "LKR Area";
        SlotA: Record "LKR Slot A";
        SlotB: Record "LKR Slot B";
        SlotC: Record "LKR Slot C";
        SlotD: Record "LKR Slot D";
        SlotE: Record "LKR Slot E";
        SlotF: Record "LKR Slot F";
        SlotG: Record "LKR Slot G";
        SlotH: Record "LKR Slot H";
    begin
        Observer.Discard();
        Region.DeleteAll();
        Region."Code" := 'P1';
        Region.Insert();
        Region."Code" := 'P2';
        Region.Insert();
        SlotA.DeleteAll();
        SlotA."Area Code" := 'P1';
        SlotA."Slot Code" := 'A1';
        SlotA.Insert();
        SlotA."Slot Code" := 'A2';
        SlotA.Insert();
        SlotA."Area Code" := 'P2';
        SlotA."Slot Code" := 'B1';
        SlotA.Insert();
        SlotB.DeleteAll();
        SlotB."Area Code" := 'P1';
        SlotB."Slot Code" := 'A1';
        SlotB.Insert();
        SlotB."Slot Code" := 'A2';
        SlotB.Insert();
        SlotB."Area Code" := 'P2';
        SlotB."Slot Code" := 'B1';
        SlotB.Insert();
        SlotC.DeleteAll();
        SlotC."Area Code" := 'P1';
        SlotC."Slot Code" := 'A1';
        SlotC.Insert();
        SlotC."Slot Code" := 'A2';
        SlotC.Insert();
        SlotC."Area Code" := 'P2';
        SlotC."Slot Code" := 'B1';
        SlotC.Insert();
        SlotD.DeleteAll();
        SlotD."Area Code" := 'P1';
        SlotD."Slot Code" := 'A1';
        SlotD.Insert();
        SlotD."Slot Code" := 'A2';
        SlotD.Insert();
        SlotD."Area Code" := 'P2';
        SlotD."Slot Code" := 'B1';
        SlotD.Insert();
        SlotE.DeleteAll();
        SlotE."Area Code" := 'P1';
        SlotE."Slot Code" := 'A1';
        SlotE.Insert();
        SlotE."Slot Code" := 'A2';
        SlotE.Insert();
        SlotE."Area Code" := 'P2';
        SlotE."Slot Code" := 'B1';
        SlotE.Insert();
        SlotF.DeleteAll();
        SlotF."Area Code" := 'P1';
        SlotF."Slot Code" := 'A1';
        SlotF.Insert();
        SlotF."Slot Code" := 'A2';
        SlotF.Insert();
        SlotF."Area Code" := 'P2';
        SlotF."Slot Code" := 'B1';
        SlotF.Insert();
        SlotG.DeleteAll();
        SlotG."Area Code" := 'P1';
        SlotG."Slot Code" := 'A1';
        SlotG.Insert();
        SlotG."Slot Code" := 'A2';
        SlotG.Insert();
        SlotG."Area Code" := 'P2';
        SlotG."Slot Code" := 'B1';
        SlotG.Insert();
        SlotH.DeleteAll();
        SlotH."Area Code" := 'P1';
        SlotH."Slot Code" := 'A1';
        SlotH.Insert();
        SlotH."Slot Code" := 'A2';
        SlotH.Insert();
        SlotH."Area Code" := 'P2';
        SlotH."Slot Code" := 'B1';
        SlotH.Insert();
        Log.Clear();
        Rows := 'handler not run';
        TpFilter := '';
    end;

    local procedure Check(Value: Text; Expected: Text)
    begin
        Observer.Observe('reading', 'rows=' + Rows + ' value=' + Value + ' tpfilter=' + TpFilter + ' log=' + Log.Get() + ' got=' + Log.Got());
        Observer.Expect('reading', Expected);
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlerA(var L: TestPage "LKR Slot List A")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerB(var L: TestPage "LKR Slot List B")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerC(var L: TestPage "LKR Slot List C")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerD(var L: TestPage "LKR Slot List D")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerE(var L: TestPage "LKR Slot List E")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerF(var L: TestPage "LKR Slot List F")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerG(var L: TestPage "LKR Slot List G")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerH(var L: TestPage "LKR Slot List H")
    begin
        TpFilter := L.Filter.GetFilter("Area Code");
        Rows := '';
        if L.First() then
            repeat
                Rows += L."Slot Code".Value() + ',';
            until not L.Next();
        if L.First() then;
        L.OK().Invoke();
    end;
}
