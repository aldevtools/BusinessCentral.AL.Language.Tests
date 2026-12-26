// local object: the tests assert trigger order, commit, and need pages with their own triggers.
table 67022 "TP CloseSave Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "TP CloseSave Log";
        Other: Record "TP CloseSave Other";
    begin
        Log.Add('ti');
        if (Rec.Name = 'BAD') or (Rec."Code" = 'BAD') then
            case Log.Res() of
                'DLG':
                    Error('Refused %1', Rec."Code");
                'EMPTY':
                    Error('');
                'TF':
                    Rec.TestField(Note);
                'EXISTS':
                    begin
                        Other."Code" := 'X';
                        Other.Insert();
                    end;
            end;
    end;

    trigger OnModify()
    var
        Log: Codeunit "TP CloseSave Log";
        Other: Record "TP CloseSave Other";
    begin
        Log.Add('tm');
        if (Rec.Name = 'BAD') or (Rec."Code" = 'BAD') then
            case Log.Res() of
                'DLG':
                    Error('Refused %1', Rec."Code");
                'EMPTY':
                    Error('');
                'TF':
                    Rec.TestField(Note);
                'EXISTS':
                    begin
                        Other."Code" := 'X';
                        Other.Insert();
                    end;
            end;
    end;
}

table 67023 "TP CloseSave Tmp Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "TP CloseSave Log";
        Other: Record "TP CloseSave Other";
    begin
        Log.Add('ti');
        if (Rec.Name = 'BAD') or (Rec."Code" = 'BAD') then
            case Log.Res() of
                'DLG':
                    Error('Refused %1', Rec."Code");
                'EMPTY':
                    Error('');
                'TF':
                    Rec.TestField(Note);
                'EXISTS':
                    begin
                        Other."Code" := 'X';
                        Other.Insert();
                    end;
            end;
    end;

    trigger OnModify()
    var
        Log: Codeunit "TP CloseSave Log";
        Other: Record "TP CloseSave Other";
    begin
        Log.Add('tm');
        if (Rec.Name = 'BAD') or (Rec."Code" = 'BAD') then
            case Log.Res() of
                'DLG':
                    Error('Refused %1', Rec."Code");
                'EMPTY':
                    Error('');
                'TF':
                    Rec.TestField(Note);
                'EXISTS':
                    begin
                        Other."Code" := 'X';
                        Other.Insert();
                    end;
            end;
    end;
}

table 67024 "TP CloseSave Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}
