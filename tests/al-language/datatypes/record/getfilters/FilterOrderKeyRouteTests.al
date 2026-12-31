table 88919 "GFS Route"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; C; Integer) { }
        field(9; "Early Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(AB; A, B) { }
        key(OnlyA; A) { }
        key(ABC; A, B, C) { }
    }
}

// The key text of Find('=' / '>=' / '<=') with a filter on a FlowField without a CalcFormula, by the way the current key
// was selected. The text lists the fields of the current key, then the primary key, whatever selected the key.
// CurrentKeyIndex numbers: 1 Id, 2 (A, B), 3 (A), 4 (A, B, C).
codeunit 88923 "GFS Key Route Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Wrong: Text;
        NotExistTok: Label 'The %1 does not exist. Identification fields and values: %2', Locked = true;
        DirectionTok: Label 'The %1 does not exist. %2\\Identification fields and values:\\%3', Locked = true;

    [Test]
    procedure KeyRoute_CurrentKeyIndex_SetTable()
    var
        Row: Record "GFS Route";
    begin
        Prepare();
        IndexToRecord(1, Row);
        RecordForms('index 1', Row, 'Id');
        IndexToRecord(2, Row);
        RecordForms('index 2', Row, 'A,B,Id');
        IndexToRecord(3, Row);
        RecordForms('index 3', Row, 'A,Id');
        IndexToRecord(4, Row);
        RecordForms('index 4', Row, 'A,B,C,Id');
        Verify();
    end;

    [Test]
    procedure KeyRoute_CurrentKeyIndex_RecordRef()
    var
        Ref: RecordRef;
        KeyNo: Integer;
    begin
        Prepare();
        for KeyNo := 1 to 4 do begin
            Clear(Ref);
            Ref.Open(Database::"GFS Route");
            Ref.CurrentKeyIndex(KeyNo);
            case KeyNo of
                1:
                    RefForms('index 1', Ref, 'Id');
                2:
                    RefForms('index 2', Ref, 'A,B,Id');
                3:
                    RefForms('index 3', Ref, 'A,Id');
                4:
                    RefForms('index 4', Ref, 'A,B,C,Id');
            end;
        end;
        Verify();
    end;

    [Test]
    procedure KeyRoute_SetCurrentKeyAndCurrentKeyIndex()
    var
        Row: Record "GFS Route";
        Ref: RecordRef;
    begin
        Prepare();
        Clear(Row);
        Row.SetCurrentKey(A);
        Ref.GetTable(Row);
        Ref.CurrentKeyIndex(2);
        Ref.SetTable(Row);
        RecordForms('A then index 2', Row, 'A,B,Id');
        Clear(Row);
        Clear(Ref);
        Row.SetCurrentKey(A);
        Ref.GetTable(Row);
        Ref.CurrentKeyIndex(3);
        Ref.SetTable(Row);
        RecordForms('A then index 3', Row, 'A,Id');
        Clear(Row);
        Clear(Ref);
        Row.SetCurrentKey(C);
        Ref.GetTable(Row);
        Ref.CurrentKeyIndex(3);
        Ref.SetTable(Row);
        RecordForms('C then index 3', Row, 'A,Id');
        Clear(Row);
        IndexToRecord(3, Row);
        Row.SetCurrentKey(A);
        RecordForms('index 3 then A', Row, 'A,B,Id');
        Verify();
    end;

    [Test]
    procedure KeyRoute_SetViewSorting()
    var
        Row: Record "GFS Route";
        Ref: RecordRef;
    begin
        Prepare();
        Ref.Open(Database::"GFS Route");
        Ref.SetView('sorting(A)');
        Ref.SetTable(Row);
        RecordForms('ref view A to record', Row, 'A,B,Id');
        Clear(Row);
        Row.SetView('sorting(A)');
        RecordForms('record view A', Row, 'A,B,Id');
        Verify();
    end;

    [Test]
    procedure KeyRoute_CopyResetAndRecordAssignment()
    var
        Row: Record "GFS Route";
        Other: Record "GFS Route";
    begin
        Prepare();
        IndexToRecord(3, Row);
        Other.Copy(Row);
        RecordForms('Copy', Other, 'A,Id');
        IndexToRecord(3, Row);
        Clear(Other);
        Other := Row;
        RecordForms('record assignment', Other, 'Id');
        Row.Reset();
        RecordForms('record Reset', Row, 'Id');
        Verify();
    end;

    [Test]
    procedure KeyRoute_RecordRefViewsAndCopies()
    var
        Row: Record "GFS Route";
        Ref: RecordRef;
        OtherRef: RecordRef;
    begin
        Prepare();
        Ref.Open(Database::"GFS Route");
        Ref.SetView('sorting(A)');
        RefForms('ref view A', Ref, 'A,B,Id');
        Clear(Ref);
        Ref.Open(Database::"GFS Route");
        Ref.SetView('sorting(A,B,C)');
        RefForms('ref view ABC', Ref, 'A,B,C,Id');
        Clear(Ref);
        IndexToRecord(3, Row);
        Ref.GetTable(Row);
        RefForms('GetTable', Ref, 'A,Id');
        Clear(Row);
        Clear(Ref);
        Row.SetCurrentKey(A);
        Ref.GetTable(Row);
        RefForms('GetTable after SetCurrentKey', Ref, 'A,B,Id');
        Clear(Ref);
        Ref.Open(Database::"GFS Route");
        Ref.CurrentKeyIndex(3);
        OtherRef := Ref;
        RefForms('RecordRef assignment', OtherRef, 'A,Id');
        Clear(Ref);
        Clear(OtherRef);
        Ref.Open(Database::"GFS Route");
        Ref.CurrentKeyIndex(3);
        OtherRef := Ref.Duplicate();
        RefForms('Duplicate', OtherRef, 'A,Id');
        Clear(Ref);
        Ref.Open(Database::"GFS Route");
        Ref.CurrentKeyIndex(3);
        Ref.Reset();
        RefForms('RecordRef Reset', Ref, 'Id');
        Verify();
    end;

    local procedure Prepare()
    var
        Row: Record "GFS Route";
    begin
        Wrong := '';
        Row.DeleteAll();
        Row.Id := 1;
        Row.A := 1;
        Row.B := 1;
        Row.C := 1;
        Row.Insert();
        Commit(); // asserterror rolls back to here
    end;

    local procedure IndexToRecord(KeyNo: Integer; var Row: Record "GFS Route")
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"GFS Route");
        Ref.CurrentKeyIndex(KeyNo);
        Ref.SetTable(Row);
    end;

    local procedure RecordForms(Name: Text; var Row: Record "GFS Route"; Fields: Text)
    var
        Form: Text;
    begin
        Row.SetRange("Early Bare", 1);
        Row.SetRange(Id, 55);
        foreach Form in '=,>=,<=,>'.Split(',') do begin
            asserterror
            begin
                Row.Find(Form);
                Error('found');
            end;
            Check(Name, Form, Fields);
        end;
    end;

    local procedure RefForms(Name: Text; var Ref: RecordRef; Fields: Text)
    var
        Field: FieldRef;
        Form: Text;
    begin
        Field := Ref.Field(9);
        Field.SetRange(1);
        Field := Ref.Field(1);
        Field.SetRange(55);
        foreach Form in '=,>=,<=,>'.Split(',') do begin
            asserterror
            begin
                Ref.Find(Form);
                Error('found');
            end;
            Check(Name, Form, Fields);
        end;
    end;

    local procedure Check(Name: Text; Form: Text; Fields: Text)
    var
        Row: Record "GFS Route";
        Expected: Text;
    begin
        if Form = '>' then
            Expected := StrSubstNo(DirectionTok, Row.TableCaption(), Form, KeyOf('Id'))
        else
            Expected := StrSubstNo(NotExistTok, Row.TableCaption(), KeyOf(Fields));
        if GetLastErrorText() <> Expected then
            Wrong += ' [' + Name + ' ' + Form + ': ' + GetLastErrorText() + ']';
    end;

    local procedure Verify()
    begin
        if Wrong <> '' then
            Error('%1', Wrong);
    end;

    local procedure KeyOf(Fields: Text) Result: Text
    var
        Name: Text;
    begin
        foreach Name in Fields.Split(',') do begin
            if Result <> '' then
                Result += ',';
            Result += Name + '=''0''';
        end;
    end;
}
