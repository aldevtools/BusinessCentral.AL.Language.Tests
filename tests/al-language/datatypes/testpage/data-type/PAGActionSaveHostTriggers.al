// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none; every object is local
// BC versions: 27.5+
// local object: the host triggers, the part and the actions that write Rec are what the tests check.

table 92693 "APH Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Description; Text[50]) { }
        field(3; Note; Text[50]) { }
        field(4; Saves; Integer) { }
        field(5; "Related Code"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("APH Detail"."Related Code" where(Id = field(Id)));
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "APH Log";
    begin
        Saves += 1;
        Log.Add('M(' + Description + '|' + Note + ')');
    end;
}

// local object: the row behind the FlowField and the part.
table 92694 "APH Detail"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Related Code"; Code[20]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: the order of the writes, the action and the host triggers.
codeunit 92693 "APH Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Reset()
    begin
        Entries := '';
    end;
}

// local object: the actions, shared by the host pages.
codeunit 92694 "APH Worker"
{
    // Changes nothing. A(Description|Note of Rec|stored Description|Note) when the action starts.
    procedure Idle(var Host: Record "APH Header")
    var
        Stored: Record "APH Header";
        Log: Codeunit "APH Log";
    begin
        Stored.Get(Host.Id);
        Log.Add('A(' + Host.Description + '|' + Host.Note + '|' + Stored.Description + '|' + Stored.Note + ')');
    end;

    // A(value of Rec|stored value) when the action starts.
    local procedure Start(var Host: Record "APH Header")
    var
        Stored: Record "APH Header";
        Log: Codeunit "APH Log";
    begin
        Stored.Get(Host.Id);
        Log.Add('A(' + Host.Description + '|' + Stored.Description + ')');
    end;

    local procedure Calc(var Host: Record "APH Header")
    begin
        Host.CalcFields("Related Code");
        Host.TestField("Related Code", 'LINKED');
    end;

    procedure CalcOnly(var Host: Record "APH Header")
    begin
        Start(Host);
        Calc(Host);
    end;

    // Writes a field that was not typed.
    procedure WriteOther(var Host: Record "APH Header")
    begin
        Start(Host);
        Host.Note := 'By action';
        Host.Modify(true);
        Calc(Host);
    end;

    // Writes the field that was typed.
    procedure WriteTyped(var Host: Record "APH Header")
    begin
        Start(Host);
        Host.Description := 'By action';
        Host.Modify(true);
        Calc(Host);
    end;
}

// local object: the part of every host page.
page 92693 "APH Lines"
{
    PageType = ListPart;
    SourceTable = "APH Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field("Related Code"; Rec."Related Code") { }
            }
        }
    }
}

// local object: host with no record trigger.
page 92694 "APH Host None"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
                field(Note; Rec.Note) { trigger OnValidate() begin Log.Add('V'); end; }
            }
            part(Lines; "APH Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(WriteOther) { ApplicationArea = All; trigger OnAction() begin Worker.WriteOther(Rec); end; }
            action(WriteTyped) { ApplicationArea = All; trigger OnAction() begin Worker.WriteTyped(Rec); end; }
            action(Idle) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); end; }
            action(Stay) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(false); end; }
            action(Push) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(true); end; }
        }
    }

    var
        Worker: Codeunit "APH Worker";
        Log: Codeunit "APH Log";
}

// local object: host with OnAfterGetCurrRecord.
page 92695 "APH Host Curr"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
                field(Note; Rec.Note) { trigger OnValidate() begin Log.Add('V'); end; }
            }
            part(Lines; "APH Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(WriteOther) { ApplicationArea = All; trigger OnAction() begin Worker.WriteOther(Rec); end; }
            action(WriteTyped) { ApplicationArea = All; trigger OnAction() begin Worker.WriteTyped(Rec); end; }
            action(Idle) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); end; }
            action(Stay) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(false); end; }
            action(Push) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(true); end; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    var
        Worker: Codeunit "APH Worker";
        Log: Codeunit "APH Log";
}

// local object: host with OnAfterGetRecord.
page 92696 "APH Host Rec"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "APH Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(WriteOther) { ApplicationArea = All; trigger OnAction() begin Worker.WriteOther(Rec); end; }
            action(WriteTyped) { ApplicationArea = All; trigger OnAction() begin Worker.WriteTyped(Rec); end; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + ')');
    end;

    var
        Worker: Codeunit "APH Worker";
        Log: Codeunit "APH Log";
}

// local object: host with both record triggers.
page 92697 "APH Host Both"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "APH Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(WriteOther) { ApplicationArea = All; trigger OnAction() begin Worker.WriteOther(Rec); end; }
            action(WriteTyped) { ApplicationArea = All; trigger OnAction() begin Worker.WriteTyped(Rec); end; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    var
        Worker: Codeunit "APH Worker";
        Log: Codeunit "APH Log";
}

// local object: host with OnFindRecord and OnNextRecord.
page 92698 "APH Host Find"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
                field(Note; Rec.Note) { trigger OnValidate() begin Log.Add('V'); end; }
            }
            part(Lines; "APH Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(WriteOther) { ApplicationArea = All; trigger OnAction() begin Worker.WriteOther(Rec); end; }
            action(WriteTyped) { ApplicationArea = All; trigger OnAction() begin Worker.WriteTyped(Rec); end; }
            action(Idle) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); end; }
            action(Stay) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(false); end; }
            action(Push) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(true); end; }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add('N(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    var
        Worker: Codeunit "APH Worker";
        Log: Codeunit "APH Log";
}
