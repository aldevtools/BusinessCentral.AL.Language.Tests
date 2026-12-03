// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SAO Log (63000, SingleInstance, used by SAO Order Tests only)
// Probe (al-runner issue 9772): several table extensions of ONE app on one table. Each declares OnBeforeValidate and
//   OnAfterValidate in modify() of two base fields (one with, one without an OnValidate of the table) and all twelve table
//   triggers (OnBeforeInsert, OnInsert, OnAfterInsert and the same for Modify, Delete, Rename). Per table the object id
//   order, the object name order and the file order of the extensions disagree in a different way, so the logged order
//   tells which one BC follows. Written against local BC 27.5, 28.5 and 29.0 containers; the corpus CI matrix checks it.
// BC versions: 27, 28, 29

// Extensions: 63010 "SAO T1 Z" in SaoT1Z.al, 63011 "SAO T1 A" in SaoT1A.al.
table 63001 "SAO T1 Id Vs Name File"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Watched; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('base-validate');
            end;
        }
        field(3; Plain; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-delete');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-rename');
    end;
}

// Extensions: 63012 "SAO T2 A" in SaoT2Z.al, 63013 "SAO T2 B" in SaoT2A.al.
table 63002 "SAO T2 Id Name Vs File"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Watched; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('base-validate');
            end;
        }
        field(3; Plain; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-delete');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-rename');
    end;
}

// Extensions: 63014 "SAO T3 B" in SaoT3A.al, 63015 "SAO T3 A" in SaoT3Z.al.
table 63003 "SAO T3 Id File Vs Name"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Watched; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('base-validate');
            end;
        }
        field(3; Plain; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-delete');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-rename');
    end;
}

// Extensions: 63016 "SAO T4 B" in SaoT4C.al, 63017 "SAO T4 C" in SaoT4A.al, 63018 "SAO T4 A" in SaoT4B.al.
table 63004 "SAO T4 Three"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Watched; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('base-validate');
            end;
        }
        field(3; Plain; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-insert');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-modify');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-delete');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('base-rename');
    end;
}

page 63031 "SAO T4 Card"
{
    PageType = Card;
    SourceTable = "SAO T4 Three";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Watched; Rec.Watched) { ApplicationArea = All; }
            field(Plain; Rec.Plain) { ApplicationArea = All; }
        }
    }
}
