// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none; every object is local, beside the APH objects of PAGActionSaveHostTriggers.al
// BC versions: 27.5+
// local object: the page triggers, the temporary source and the actions are what the tests check.

// local object: the temporary source of the APH TP pages. Its OnModify writes a row of a real table.
table 92703 "APH Temp"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Description; Text[50]) { }
        field(3; Note; Text[50]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    var
        Written: Record "APH Written";
        Log: Codeunit "APH Log";
    begin
        Log.Add('M(' + Description + '|' + Note + ')');
        Written.Id := Written.Count() + 1;
        Written.Description := Description;
        Written.Insert();
    end;
}

// local object: what the OnModify of the temporary row wrote.
table 92704 "APH Written"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Description; Text[50]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: the actions that write the stored row through another record.
codeunit 92703 "APH Matrix Worker"
{
    procedure CopyCommit(var Host: Record "APH Header")
    begin
        CopyOpen(Host);
        Commit();
    end;

    procedure CopyOpen(var Host: Record "APH Header")
    var
        Copy: Record "APH Header";
        Log: Codeunit "APH Log";
    begin
        Copy.Get(Host.Id);
        Log.Add('A(' + Host.Description + '|' + Copy.Description + ')');
        Copy.Note := 'By action';
        Copy.Modify(true);
    end;

    procedure TempIdle(var Host: Record "APH Temp")
    var
        Log: Codeunit "APH Log";
    begin
        Log.Add('A(' + Host.Description + '|' + Host.Note + ')');
    end;

    procedure Seed(var Host: Record "APH Temp")
    var
        Id: Integer;
    begin
        for Id := 2 downto 1 do begin
            Host.Init();
            Host.Id := Id;
            Host.Description := 'Original';
            Host.Note := 'Old note';
            Host.Insert();
        end;
        Host.FindFirst();
    end;
}

// local object: OnAfterGetRecord.
page 92703 "APH MX R"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    var
        Worker: Codeunit "APH Worker";
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: OnAfterGetRecord with OnModifyRecord.
page 92704 "APH MX R M"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('PM');
    end;

    var
        Worker: Codeunit "APH Worker";
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: OnAfterGetCurrRecord.
page 92705 "APH MX C"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    var
        Worker: Codeunit "APH Worker";
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: OnAfterGetCurrRecord with OnModifyRecord.
page 92706 "APH MX C M"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('PM');
    end;

    var
        Worker: Codeunit "APH Worker";
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: OnAfterGetRecord and OnAfterGetCurrRecord.
page 92707 "APH MX RC"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    var
        Worker: Codeunit "APH Worker";
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: OnAfterGetRecord and OnAfterGetCurrRecord with OnModifyRecord.
page 92708 "APH MX RC M"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + '|' + Rec.Note + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('PM');
    end;

    var
        Worker: Codeunit "APH Worker";
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: OnFindRecord and OnNextRecord.
page 92709 "APH MX F"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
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
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: OnFindRecord and OnNextRecord with OnModifyRecord.
page 92710 "APH MX F M"
{
    PageType = Document;
    SourceTable = "APH Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(CopyCommit) { ApplicationArea = All; trigger OnAction() begin Writer.CopyCommit(Rec); end; }
            action(CopyOpen) { ApplicationArea = All; trigger OnAction() begin Writer.CopyOpen(Rec); end; }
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

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('PM');
    end;

    var
        Worker: Codeunit "APH Worker";
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, no record trigger, with a part.
page 92711 "APH TP None"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
}

// local object: temporary source, no record trigger, no part.
page 92712 "APH TP None Solo"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
}

// local object: temporary source, OnAfterGetCurrRecord, with a part.
page 92713 "APH TP Curr"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, OnAfterGetCurrRecord, no part.
page 92714 "APH TP Curr Solo"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, OnAfterGetRecord, with a part.
page 92715 "APH TP Rec"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + ')');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, OnAfterGetRecord, no part.
page 92716 "APH TP Rec Solo"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + ')');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, both AfterGet triggers, with a part.
page 92717 "APH TP Both"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, both AfterGet triggers, no part.
page 92718 "APH TP Both Solo"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, OnFindRecord and OnNextRecord, with a part.
page 92719 "APH TP Find"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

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
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, OnFindRecord and OnNextRecord, no part.
page 92720 "APH TP Find Solo"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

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
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, OnAfterGetCurrRecord and OnModifyRecord, with a part.
page 92721 "APH TP Guard"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
            part(Lines; "APH Lines") { SubPageLink = Id = field(Id); }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('PM');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}

// local object: temporary source, OnAfterGetCurrRecord and OnModifyRecord, no part.
page 92722 "APH TP Guard Solo"
{
    PageType = Document;
    SourceTable = "APH Temp";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General) { field(Id; Rec.Id) { } field(Description; Rec.Description) { } field(Note; Rec.Note) { } }
        }
    }

    actions
    {
        area(Processing) { action(Idle) { ApplicationArea = All; trigger OnAction() begin Writer.TempIdle(Rec); end; } }
    }

    trigger OnOpenPage()
    begin
        Writer.Seed(Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec.Description + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('PM');
    end;

    var
        Writer: Codeunit "APH Matrix Worker";
        Log: Codeunit "APH Log";
}
