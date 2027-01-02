// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// @expect AL0122 | Cannot implicitly convert type 'Boolean' to 'Integer'
// An extension assigns the result of an internal, protected or public [TryFunction] of the extended table, page or report, or of another extension, to an Integer (bare, through Rec, in a with statement). Its own function: 6223.
table 50000 "MNC Type Table"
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
    internal procedure TryBaseInternal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    protected procedure TryBaseProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    procedure TryBasePublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

tableextension 50001 "MNC Type Table Ext" extends "MNC Type Table"
{
    [TryFunction]
    internal procedure TryExtInternal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    protected procedure TryExtProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    procedure TryExtPublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

tableextension 50002 "MNC Type Table Caller" extends "MNC Type Table"
{
    procedure Assign()
    var
        Result: Integer;
    begin
        Result := TryBaseInternal(1);
        Result := TryBaseProtected(1);
        Result := TryBasePublic(1);
        Result := TryExtInternal(1);
        Result := TryExtProtected(1);
        Result := TryExtPublic(1);
    end;

    procedure AssignThroughRec()
    var
        Result: Integer;
    begin
        Result := Rec.TryBaseInternal(1);
        Result := Rec.TryBaseProtected(1);
        Result := Rec.TryBasePublic(1);
        Result := Rec.TryExtInternal(1);
        Result := Rec.TryExtProtected(1);
        Result := Rec.TryExtPublic(1);
    end;

    procedure AssignInWith(var Other: Record "MNC Type Table")
    var
        Result: Integer;
    begin
        with Other do begin
            Result := TryBaseInternal(1);
            Result := TryBaseProtected(1);
            Result := TryBasePublic(1);
            Result := TryExtInternal(1);
            Result := TryExtProtected(1);
            Result := TryExtPublic(1);
        end;
    end;
}

page 50003 "MNC Type Page"
{

    [TryFunction]
    internal procedure TryBaseInternal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    protected procedure TryBaseProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    procedure TryBasePublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

pageextension 50004 "MNC Type Page Ext" extends "MNC Type Page"
{
    [TryFunction]
    internal procedure TryExtInternal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    protected procedure TryExtProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    procedure TryExtPublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

pageextension 50005 "MNC Type Page Caller" extends "MNC Type Page"
{
    procedure Assign()
    var
        Result: Integer;
    begin
        Result := TryBaseInternal(1);
        Result := TryBaseProtected(1);
        Result := TryBasePublic(1);
        Result := TryExtInternal(1);
        Result := TryExtProtected(1);
        Result := TryExtPublic(1);
    end;
}

report 50006 "MNC Type Report"
{
    ProcessingOnly = true;

    [TryFunction]
    internal procedure TryBaseInternal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    protected procedure TryBaseProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    procedure TryBasePublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

reportextension 50007 "MNC Type Report Ext" extends "MNC Type Report"
{
    [TryFunction]
    internal procedure TryExtInternal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    protected procedure TryExtProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    procedure TryExtPublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

reportextension 50008 "MNC Type Report Caller" extends "MNC Type Report"
{
    procedure Assign()
    var
        Result: Integer;
    begin
        Result := TryBaseInternal(1);
        Result := TryBaseProtected(1);
        Result := TryBasePublic(1);
        Result := TryExtInternal(1);
        Result := TryExtProtected(1);
        Result := TryExtPublic(1);
    end;
}
