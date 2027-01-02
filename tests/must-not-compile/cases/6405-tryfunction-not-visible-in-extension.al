// @expect AL0161 | 'TryBase(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryExt(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryBase(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryExt(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryBase(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryExt(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryBase(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryExt(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryBase(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryExt(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryLocal(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryProtected(Integer)' is inaccessible due to its protection level
// @expect AL0161 | 'TryOwn(Integer)' is inaccessible due to its protection level
// An extension assigns the result of a [TryFunction] it cannot see: a local one of the extended table, page or report or of another extension (bare, through Rec, in a with statement), its own local one through Rec, and a local or protected one of another table in a with statement.
table 50000 "MNC Hidden Table"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    [TryFunction]
    local procedure TryBase(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

tableextension 50001 "MNC Hidden Table Ext" extends "MNC Hidden Table"
{
    [TryFunction]
    local procedure TryExt(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

tableextension 50002 "MNC Hidden Table Caller" extends "MNC Hidden Table"
{
    procedure Assign()
    var
        Result: Boolean;
    begin
        Result := TryBase(1);
        Result := TryExt(1);
    end;

    procedure AssignThroughRec()
    var
        Result: Boolean;
    begin
        Result := Rec.TryBase(1);
        Result := Rec.TryExt(1);
    end;

    procedure AssignInWith(var Other: Record "MNC Hidden Table")
    var
        Result: Boolean;
    begin
        with Other do begin
            Result := TryBase(1);
            Result := TryExt(1);
        end;
    end;
}

page 50003 "MNC Hidden Page"
{

    [TryFunction]
    local procedure TryBase(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

pageextension 50004 "MNC Hidden Page Ext" extends "MNC Hidden Page"
{
    [TryFunction]
    local procedure TryExt(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

pageextension 50005 "MNC Hidden Page Caller" extends "MNC Hidden Page"
{
    procedure Assign()
    var
        Result: Boolean;
    begin
        Result := TryBase(1);
        Result := TryExt(1);
    end;
}

report 50006 "MNC Hidden Report"
{
    ProcessingOnly = true;

    [TryFunction]
    local procedure TryBase(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

reportextension 50007 "MNC Hidden Report Ext" extends "MNC Hidden Report"
{
    [TryFunction]
    local procedure TryExt(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

reportextension 50008 "MNC Hidden Report Caller" extends "MNC Hidden Report"
{
    procedure Assign()
    var
        Result: Boolean;
    begin
        Result := TryBase(1);
        Result := TryExt(1);
    end;
}

table 50009 "MNC Hidden Other"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 50010 "MNC Hidden Other Ext" extends "MNC Hidden Other"
{
    [TryFunction]
    local procedure TryLocal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    protected procedure TryProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

tableextension 50011 "MNC Hidden With" extends "MNC Hidden Table"
{
    procedure AssignOtherInWith(var Other: Record "MNC Hidden Other")
    var
        Result: Boolean;
    begin
        with Other do begin
            Result := TryLocal(1);
            Result := TryProtected(1);
        end;
    end;

    [TryFunction]
    local procedure TryOwn(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    procedure AssignOwnThroughRec()
    var
        Result: Boolean;
    begin
        Result := Rec.TryOwn(1);
    end;
}
