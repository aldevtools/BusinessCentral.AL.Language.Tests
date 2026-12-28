// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none; table, log and worker are in PAGActionSaveHostTriggers.al
// BC versions: 27.5+

// local object: host with no record trigger and no part.
page 92699 "APH Solo None"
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
        }
    }

    actions
    {
        area(Processing)
        {
            action(Idle) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); end; }
            action(Stay) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(false); end; }
            action(Push) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(true); end; }
        }
    }

    var
        Worker: Codeunit "APH Worker";
        Log: Codeunit "APH Log";
}

// local object: host with OnAfterGetCurrRecord and no part.
page 92700 "APH Solo Curr"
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
        }
    }

    actions
    {
        area(Processing)
        {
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

// local object: host with OnFindRecord and OnNextRecord and no part.
page 92701 "APH Solo Find"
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
        }
    }

    actions
    {
        area(Processing)
        {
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

// local object: host with a part, OnAfterGetCurrRecord and OnModifyRecord. OnModifyRecord sets no exit value.
page 92702 "APH Host Guard"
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
            action(Idle) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); end; }
            action(Stay) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(false); end; }
            action(Push) { ApplicationArea = All; trigger OnAction() begin Worker.Idle(Rec); CurrPage.Update(true); end; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('PM');
    end;

    var
        Worker: Codeunit "APH Worker";
        Log: Codeunit "APH Log";
}
