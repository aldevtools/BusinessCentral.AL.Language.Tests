codeunit 60886 "PLS Log"
{
    SingleInstance = true;

    var
        Done: TextBuilder;
        Kind: Text[1];
        FirstNo: Integer;
        LastNo: Integer;

    // A run of one kind with line numbers 2 apart is written as one token, e.g. r200..240.
    procedure Add(NewKind: Text[1]; No: Integer)
    begin
        if (NewKind = Kind) and (NewKind = 'r') then
            if ((FirstNo = LastNo) and (Abs(No - LastNo) = 2)) or
               ((FirstNo <> LastNo) and (No - LastNo = 2 * Sign(LastNo - FirstNo))) then begin
                LastNo := No;
                exit;
            end;
        Flush();
        Kind := NewKind;
        FirstNo := No;
        LastNo := No;
    end;

    local procedure Sign(I: Integer): Integer
    begin
        if I < 0 then
            exit(-1);
        exit(1);
    end;

    local procedure Flush()
    begin
        if Kind = '' then
            exit;
        Done.Append(Kind + Format(FirstNo, 0, 9));
        if LastNo <> FirstNo then
            Done.Append('..' + Format(LastNo, 0, 9));
        Done.Append(' ');
        Kind := '';
    end;

    procedure Reset()
    begin
        Clear(Done);
        Kind := '';
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := DelChr(Done.ToText(), '>', ' ');
        Clear(Done);
    end;
}

codeunit 60882 "PLS Cfg"
{
    SingleInstance = true;

    var
        InsertNo: Integer;

    procedure Set(NewInsertNo: Integer)
    begin
        InsertNo := NewInsertNo;
    end;

    procedure Get(): Integer
    begin
        exit(InsertNo);
    end;
}

table 60999 "PLS Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Link Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 60983 "PLS Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Doc No."; Code[10]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

codeunit 60869 "PLS Data"
{
    // D1 holds the even numbers around 200, D2 the odd numbers around 201. Above1/Below1 = rows above/below that line.
    procedure Make(Above1: Integer; Below1: Integer; Above2: Integer; Below2: Integer)
    begin
        MakeAt(200, Above1, Below1, Above2, Below2);
    end;

    // The same around Centre and Centre + 1.
    procedure MakeAt(Centre: Integer; Above1: Integer; Below1: Integer; Above2: Integer; Below2: Integer)
    var
        Doc: Record "PLS Doc";
        Line: Record "PLS Line";
        i: Integer;
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        Doc."No." := 'D1';
        Doc."Link Code" := 'D1';
        Doc.Insert();
        Doc."No." := 'D2';
        Doc."Link Code" := 'D2';
        Doc.Insert();
        for i := -Above1 to Below1 do
            Add('D1', Centre + 2 * i);
        for i := -Above2 to Below2 do
            Add('D2', Centre + 1 + 2 * i);
        Commit();
    end;

    local procedure Add(DocNo: Code[10]; LineNo: Integer)
    var
        Line: Record "PLS Line";
    begin
        Line."Line No." := LineNo;
        Line."Doc No." := DocNo;
        Line.Insert();
    end;
}

codeunit 60867 "PLS Log R"
{
    SingleInstance = true;

    var
        Done: TextBuilder;
        Kind: Text[1];
        FirstNo: Integer;
        LastNo: Integer;

    // A run of one kind with line numbers 2 apart is written as one token, e.g. r200..240.
    procedure Add(NewKind: Text[1]; No: Integer)
    begin
        if (NewKind = Kind) and (NewKind = 'r') then
            if ((FirstNo = LastNo) and (Abs(No - LastNo) = 2)) or
               ((FirstNo <> LastNo) and (No - LastNo = 2 * Sign(LastNo - FirstNo))) then begin
                LastNo := No;
                exit;
            end;
        Flush();
        Kind := NewKind;
        FirstNo := No;
        LastNo := No;
    end;

    local procedure Sign(I: Integer): Integer
    begin
        if I < 0 then
            exit(-1);
        exit(1);
    end;

    local procedure Flush()
    begin
        if Kind = '' then
            exit;
        Done.Append(Kind + Format(FirstNo, 0, 9));
        if LastNo <> FirstNo then
            Done.Append('..' + Format(LastNo, 0, 9));
        Done.Append(' ');
        Kind := '';
    end;

    procedure Reset()
    begin
        Clear(Done);
        Kind := '';
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := DelChr(Done.ToText(), '>', ' ');
        Clear(Done);
    end;
}

