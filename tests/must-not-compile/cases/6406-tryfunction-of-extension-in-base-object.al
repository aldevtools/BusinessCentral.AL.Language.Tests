// @expect AL0118 | The name 'TryLocal' does not exist in the current context
// @expect AL0118 | The name 'TryInternal' does not exist in the current context
// @expect AL0118 | The name 'TryProtected' does not exist in the current context
// @expect AL0118 | The name 'TryPublic' does not exist in the current context
// @expect AL0132 | 'Record "MNC Base Table"' does not contain a definition for 'TryLocal'
// @expect AL0132 | 'Record "MNC Base Table"' does not contain a definition for 'TryInternal'
// @expect AL0132 | 'Record "MNC Base Table"' does not contain a definition for 'TryProtected'
// @expect AL0132 | 'Record "MNC Base Table"' does not contain a definition for 'TryPublic'
// @expect AL0118 | The name 'TryLocal' does not exist in the current context
// @expect AL0118 | The name 'TryInternal' does not exist in the current context
// @expect AL0118 | The name 'TryProtected' does not exist in the current context
// @expect AL0118 | The name 'TryPublic' does not exist in the current context
// @expect AL0118 | The name 'TryLocal' does not exist in the current context
// @expect AL0118 | The name 'TryInternal' does not exist in the current context
// @expect AL0118 | The name 'TryProtected' does not exist in the current context
// @expect AL0118 | The name 'TryPublic' does not exist in the current context
// The code of a table, a page or a report assigns the result of a [TryFunction] that its own extension declares, of every access, bare and through Rec.
table 50000 "MNC Base Table"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    procedure Assign()
    var
        Result: Boolean;
    begin
        Result := TryLocal(1);
        Result := TryInternal(1);
        Result := TryProtected(1);
        Result := TryPublic(1);
    end;

    procedure AssignThroughRec()
    var
        Result: Boolean;
    begin
        Result := Rec.TryLocal(1);
        Result := Rec.TryInternal(1);
        Result := Rec.TryProtected(1);
        Result := Rec.TryPublic(1);
    end;
}

tableextension 50001 "MNC Base Table Ext" extends "MNC Base Table"
{
    [TryFunction]
    local procedure TryLocal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    internal procedure TryInternal(Value: Integer)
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

    [TryFunction]
    procedure TryPublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

page 50002 "MNC Base Page"
{

    procedure Assign()
    var
        Result: Boolean;
    begin
        Result := TryLocal(1);
        Result := TryInternal(1);
        Result := TryProtected(1);
        Result := TryPublic(1);
    end;
}

pageextension 50003 "MNC Base Page Ext" extends "MNC Base Page"
{
    [TryFunction]
    local procedure TryLocal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    internal procedure TryInternal(Value: Integer)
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

    [TryFunction]
    procedure TryPublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}

report 50004 "MNC Base Report"
{
    ProcessingOnly = true;

    procedure Assign()
    var
        Result: Boolean;
    begin
        Result := TryLocal(1);
        Result := TryInternal(1);
        Result := TryProtected(1);
        Result := TryPublic(1);
    end;
}

reportextension 50005 "MNC Base Report Ext" extends "MNC Base Report"
{
    [TryFunction]
    local procedure TryLocal(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;

    [TryFunction]
    internal procedure TryInternal(Value: Integer)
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

    [TryFunction]
    procedure TryPublic(Value: Integer)
    begin
        if Value < 0 then
            Error('negative');
    end;
}
