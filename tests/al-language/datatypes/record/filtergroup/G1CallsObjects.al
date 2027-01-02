// Objects of G1CallsUnderSet.al. A filter in filter group 1 stays on the table for the session, so they are used by nothing else.

enum 78690 "G1C Kind"
{
    Extensible = false;
    value(0; " ") { }
    value(1; A) { }
    value(2; B) { }
    value(3; C) { }
}

table 78690 "G1C Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Kind; Enum "G1C Kind") { }
    }
    keys { key(PK; Code) { } }
}

table 78691 "G1C Deny"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; User; Code[10]) { }
    }
    keys { key(PK; Id, User) { } }
}

table 78692 "G1C Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Kind; Enum "G1C Kind") { }
        field(4; "Parent Code"; Code[10]) { }
        field(5; Amount; Decimal) { }
        field(10; "User Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(11; "Lookup Kind"; Enum "G1C Kind")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1C Parent".Kind where(Code = field("Parent Code")));
        }
        field(12; Denied; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("G1C Deny" where(Id = field(Id), User = field("User Filter")));
        }
    }
    keys
    {
        key(PK; Id) { SumIndexFields = Amount; }
        key(ByTag; Tag) { }
    }
}

// Run returns, separated by ' / ': what the call returned, the reading variable's filters in its current group, its group 1
// filters, its count and rows, the count and rows of a third variable, and every stored row after the set is taken back
// (a row whose Tag or Amount differs from its Id shows them).
codeunit 78693 "REC G1C Calls"
{
    var
        Setter: Record "G1C Row";
        Results: Text;
        State: Text;
        SetKind: Text;
        Sid2: Guid;

    procedure Run(Call: Text; NewKind: Text; OnTemp: Boolean): Text
    var
        Row: Record "G1C Row";
        TempRow: Record "G1C Row" temporary;
        All: Record "G1C Row";
    begin
        SetKind := NewKind;
        Results := '';
        State := '';
        Setup();
        if OnTemp then begin
            if All.FindSet() then
                repeat
                    TempRow := All;
                    TempRow.Insert();
                until All.Next() = 0;
            TempRow.Reset();
            if TempRow.FindFirst() then;
            TempRow.Init();
            SetIt(Setter);
            Act(Call, TempRow, true);
        end else begin
            SetIt(Setter);
            Act(Call, Row, false);
        end;
        exit(Results + ' / ' + State + ' / ' + Finish());
    end;

    // Takes every filter of group 1 back, on every field a call can filter.
    procedure TakeBack()
    begin
        Setter.FilterGroup(1);
        Setter.SetRange(Id);
        Setter.SetRange(Tag);
        Setter.SetRange(Kind);
        Setter.SetRange("Lookup Kind");
        Setter.SetRange("User Filter");
        Setter.SetRange(Denied);
        Setter.FilterGroup(0);
    end;

    local procedure Setup()
    var
        Parent: Record "G1C Parent";
        Deny: Record "G1C Deny";
        Row: Record "G1C Row";
        I: Integer;
    begin
        Clear(Setter);
        TakeBack();
        Parent.DeleteAll();
        Deny.DeleteAll();
        Row.DeleteAll();
        AddParent('PA', Enum::"G1C Kind"::A);
        AddParent('PB', Enum::"G1C Kind"::B);
        AddParent('PC', Enum::"G1C Kind"::C);
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := I;
            Row.Tag := I;
            Row.Amount := I;
            case I of
                1, 3, 5:
                    Row.Kind := Enum::"G1C Kind"::A;
                6:
                    Row.Kind := Enum::"G1C Kind"::C;
                else
                    Row.Kind := Enum::"G1C Kind"::B;
            end;
            Row."Parent Code" := SelectStr(I, 'PB,PA,PC,PA,PA,PB');
            Row.Insert();
            if I = 2 then
                Sid2 := Row.SystemId;
            if I in [1, 3, 6] then begin
                Deny.Id := I;
                Deny.User := 'ME';
                Deny.Insert();
            end;
        end;
        Commit();
    end;

    local procedure AddParent(ParentCode: Code[10]; ParentKind: Enum "G1C Kind")
    var
        Parent: Record "G1C Parent";
    begin
        Parent.Code := ParentCode;
        Parent.Kind := ParentKind;
        Parent.Insert();
    end;

    // S: a stored Enum field. F: a FlowFilter alone. L: a lookup FlowField. X: an exist FlowField and its FlowFilter.
    local procedure SetIt(var Target: Record "G1C Row")
    begin
        Target.FilterGroup(1);
        case SetKind of
            'S':
                Target.SetFilter(Kind, '<>%1&<>%2', Enum::"G1C Kind"::B, Enum::"G1C Kind"::C);
            'L':
                Target.SetFilter("Lookup Kind", '<>%1&<>%2', Enum::"G1C Kind"::B, Enum::"G1C Kind"::C);
            'F':
                Target.SetRange("User Filter", 'ME');
            'X':
                begin
                    Target.SetRange("User Filter", 'ME');
                    Target.SetRange(Denied, false);
                end;
        end;
        Target.FilterGroup(0);
    end;

    local procedure SetInLocal()
    var
        ScopedRow: Record "G1C Row";
    begin
        SetIt(ScopedRow);
    end;

    local procedure Finish(): Text
    var
        Third: Record "G1C Row";
        Stored: Record "G1C Row";
        Text: Text;
    begin
        Text := StrSubstNo('%1:%2 / ', Third.Count(), Ids(Third));
        TakeBack();
        if Stored.FindSet() then
            repeat
                Text += Format(Stored.Id);
                if (Stored.Tag <> Stored.Id) or (Stored.Amount <> Stored.Id) then
                    Text += StrSubstNo('(%1;%2)', Stored.Tag, Stored.Amount);
            until Stored.Next() = 0;
        exit(Text);
    end;

    local procedure Ids(var Row: Record "G1C Row") Text: Text
    begin
        if Row.FindSet() then
            repeat
                Text += Format(Row.Id);
            until Row.Next() = 0;
    end;

    local procedure Obs(var Row: Record "G1C Row")
    var
        CurrentGroup: Integer;
        Own: Text;
        Group1: Text;
    begin
        Own := Row.GetFilters();
        CurrentGroup := Row.FilterGroup();
        Row.FilterGroup(1);
        Group1 := Row.GetFilters();
        Row.FilterGroup(CurrentGroup);
        State := StrSubstNo('%1 / %2 / %3:', Own, Group1, Row.Count());
        State += Ids(Row);
    end;

    local procedure Ref(var RecRef: RecordRef)
    var
        CurrentGroup: Integer;
        Own: Text;
        Group1: Text;
        Rows: Text;
    begin
        Own := RecRef.GetFilters();
        CurrentGroup := RecRef.FilterGroup();
        RecRef.FilterGroup(1);
        Group1 := RecRef.GetFilters();
        RecRef.FilterGroup(CurrentGroup);
        State := StrSubstNo('%1 / %2 / %3:', Own, Group1, RecRef.Count());
        if RecRef.FindSet() then
            repeat
                Rows += Format(RecRef.Field(1).Value);
            until RecRef.Next() = 0;
        State += Rows;
    end;

    local procedure Res(Value: Variant)
    begin
        if Results <> '' then
            Results += ',';
        Results += Format(Value);
    end;

    local procedure ResViews(var Row: Record "G1C Row")
    begin
        Row.FilterGroup(1);
        Res(Row.GetView(false));
        Row.FilterGroup(0);
        Res(Row.GetView(false));
    end;

    local procedure ByValue(Row: Record "G1C Row")
    begin
        Obs(Row);
    end;

    local procedure ByValueSetTable(Row: Record "G1C Row")
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"G1C Row");
        if RecRef.FindFirst() then;
        RecRef.SetTable(Row);
        Res(Row.Id);
        Obs(Row);
    end;

    local procedure ByVar(var Row: Record "G1C Row")
    begin
        Obs(Row);
    end;

    local procedure Act(Call: Text; var R: Record "G1C Row"; OnTemp: Boolean)
    var
        O: Record "G1C Row";
        C: Record "G1C Row";
        RR: RecordRef;
        V: Variant;
    begin
        O.SetRange(Id, 2, 4);
        case Call of
            'None':
                ;
            'Views':
                ResViews(R);
            'Init':
                R.Init();
            'Validate':
                R.Validate(Amount, 5);
            'ValidateNoValue':
                R.Validate(Tag);
            'TestFieldFails':
                R.TestField(Tag);
            'TestFieldPasses':
                begin
                    R.Get(2);
                    R.TestField(Tag, 2);
                end;
            'FieldError':
                R.FieldError(Tag, 'x');
            'Names':
                begin
                    Res(R.FieldCaption(Tag));
                    Res(R.FieldNo(Tag));
                    Res(R.FieldName(Tag));
                    Res(R.TableName());
                    Res(R.TableCaption());
                    Res(R.FieldActive(Tag));
                end;
            'Flags':
                begin
                    Res(R.IsTemporary());
                    Res(R.ReadPermission());
                    Res(R.WritePermission());
                    Res(R.CurrentCompany() <> '');
                    Res(R.CurrentKey());
                end;
            'RecordId':
                Res(R.RecordId());
            'Position':
                begin
                    Res(R.GetPosition(false));
                    R.SetPosition(R.GetPosition());
                end;
            'SecurityFiltering':
                Res(R.SecurityFiltering());
            'LockTable':
                R.LockTable();
            'ReadIsolation':
                R.ReadIsolation(IsolationLevel::ReadCommitted);
            'ReadIsolationGet':
                Res(R.ReadIsolation());
            'AreFieldsLoaded':
                Res(R.AreFieldsLoaded(Tag));
            'Links':
                begin
                    R.Get(1);
                    R.AddLink('http://x');
                    Res(R.HasLinks());
                    R.DeleteLinks();
                end;
            'Relation':
                Res(R.Relation(Tag));
            'CalcFields':
                begin
                    R.Get(3);
                    R.CalcFields("Lookup Kind", Denied);
                    Res(R."Lookup Kind");
                    Res(R.Denied);
                end;
            'CountApprox':
                Res(R.CountApprox());
            'ReadConsistency':
                Res(R.ReadConsistency());
            'TransferFields':
                R.TransferFields(O);
            'SetRange':
                R.SetRange(Id, 2, 5);
            'SetFilter':
                R.SetFilter(Id, '1|3|6');
            'SetRangeBack':
                begin
                    R.SetRange(Id, 2);
                    R.SetRange(Id);
                end;
            'Reset':
                begin
                    R.SetRange(Id, 2, 5);
                    R.Reset();
                end;
            'Clear':
                begin
                    R.SetRange(Id, 2, 5);
                    Clear(R);
                end;
            'CopyFilters':
                R.CopyFilters(O);
            'CopyFilter':
                begin
                    R.SetRange(Id, 2, 5);
                    R.CopyFilter(Id, O.Tag);
                    Res(O.GetFilters());
                end;
            'SetView':
                R.SetView('where(Id=filter(2..5))');
            'SetRecFilter':
                begin
                    R.Get(2);
                    R.SetRecFilter();
                end;
            'SetCurrentKey':
                begin
                    Res(R.SetCurrentKey(Tag));
                    R.SetAscending(Tag, false);
                    ResViews(R);
                end;
            'Ascending':
                begin
                    R.Ascending(false);
                    Res(R.Ascending());
                    Res(R.GetAscending(Id));
                    ResViews(R);
                end;
            'Marks':
                begin
                    R.Get(1);
                    R.Mark(true);
                    R.Get(2);
                    R.Mark(true);
                    R.MarkedOnly(true);
                    Res(R.Mark());
                end;
            'ClearMarks':
                R.ClearMarks();
            'FilterGroup2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 5);
                    R.FilterGroup(0);
                end;
            'FilterGroupCrossColumn':
                begin
                    R.FilterGroup(-1);
                    R.SetRange(Id, 2);
                    R.SetRange(Tag, 5);
                    R.FilterGroup(0);
                end;
            'SetLoadFields':
                begin
                    R.SetLoadFields(Tag);
                    R.AddLoadFields(Amount);
                    Res(R.FindSet());
                end;
            'SetBaseLoadFields':
                R.SetBaseLoadFields();
            'SetAutoCalcFields':
                begin
                    Res(R.SetAutoCalcFields("Lookup Kind"));
                    if R.FindFirst() then
                        Res(R."Lookup Kind");
                end;
            'GetFilter':
                begin
                    R.SetRange(Id, 2, 5);
                    Res(R.GetFilter(Id));
                    Res(R.GetFilter(Kind));
                    Res(R.GetRangeMin(Id));
                    Res(R.GetRangeMax(Id));
                    Res(R.HasFilter());
                end;
            'SetupOwnSet':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 1, 4);
                    R.FilterGroup(0);
                end;
            'ChangeCompany':
                Res(R.ChangeCompany());
            'GetOutsideSet':
                begin
                    Res(R.Get(2));
                    Res(R.Id);
                end;
            'GetBySystemId':
                begin
                    Res(R.GetBySystemId(Sid2));
                    Res(R.Id);
                end;
            'FindLast':
                begin
                    Res(R.FindLast());
                    Res(R.Id);
                end;
            'FindSetForUpdate':
                begin
                    Res(R.FindSet(true));
                    Res(R.Id);
                end;
            'Find':
                begin
                    Res(R.Find('-'));
                    Res(R.Id);
                    Res(R.Find('+'));
                    Res(R.Id);
                    R.Id := 2;
                    Res(R.Find('='));
                    Res(R.Find('>'));
                    Res(R.Id);
                end;
            'NextWithoutFind':
                begin
                    Res(R.Next());
                    Res(R.Id);
                end;
            'NextSteps':
                begin
                    R.FindSet();
                    Res(R.Next(2));
                    Res(R.Id);
                    Res(R.Next(-1));
                    Res(R.Id);
                end;
            'CalcSums':
                begin
                    R.CalcSums(Amount);
                    Res(R.Amount);
                end;
            'LoadFields':
                begin
                    R.Get(1);
                    Res(R.LoadFields(Tag));
                end;
            'Insert':
                begin
                    R.Id := 9;
                    R.Kind := Enum::"G1C Kind"::C;
                    R.Tag := 9;
                    R.Amount := 9;
                    Res(R.Insert(true));
                end;
            'InsertExisting':
                begin
                    R.Id := 2;
                    Res(R.Insert());
                end;
            'ModifyOutsideSet':
                begin
                    R.Id := 2;
                    R.Tag := 8;
                    R.Kind := Enum::"G1C Kind"::B;
                    R."Parent Code" := 'PA';
                    R.Amount := 2;
                    Res(R.Modify(true));
                end;
            'DeleteOutsideSet':
                begin
                    R.Id := 2;
                    Res(R.Delete(true));
                end;
            'ModifyAll':
                R.ModifyAll(Tag, 9);
            'DeleteAll':
                R.DeleteAll(true);
            'RenameOutsideSet':
                begin
                    R.Id := 2;
                    R.Tag := 2;
                    R.Amount := 2;
                    R."Parent Code" := 'PA';
                    Res(R.Rename(12));
                end;
            'ByValue':
                begin
                    ByValue(R);
                    exit;
                end;
            'ByVar':
                begin
                    ByVar(R);
                    exit;
                end;
            'Assign':
                begin
                    C := R;
                    Obs(C);
                    exit;
                end;
            'CopyTo':
                begin
                    C.Copy(R);
                    Obs(C);
                    exit;
                end;
            'CopyFrom':
                begin
                    C.SetRange(Id, 2, 5);
                    R.Copy(C);
                end;
            'CopyShareFalse':
                R.Copy(O, false);
            'Variant':
                begin
                    V := R;
                    C := V;
                    Obs(C);
                    exit;
                end;
            'ByValueSetTable':
                begin
                    ByValueSetTable(R);
                    exit;
                end;
            'SetTable':
                begin
                    RR.Open(Database::"G1C Row");
                    Res(RR.FindFirst());
                    RR.SetTable(R);
                    Res(R.Id);
                end;
            'GetTable':
                begin
                    RR.GetTable(R);
                    Ref(RR);
                    exit;
                end;
            'SetterClear':
                Clear(Setter);
            'SetterReset':
                Setter.Reset();
            'SetterClearThenCount':
                begin
                    Clear(Setter);
                    Res(Setter.Count());
                end;
            'SetterOutOfScope':
                begin
                    Clear(Setter);
                    TakeBack();
                    SetInLocal();
                end;
            'G1Reset':
                begin
                    R.FilterGroup(1);
                    R.Reset();
                end;
            'G1Clear':
                begin
                    R.FilterGroup(1);
                    Clear(R);
                end;
            'G1CopyFilters':
                begin
                    R.FilterGroup(1);
                    R.CopyFilters(O);
                end;
            'G1CopyFiltersEmpty':
                begin
                    O.Reset();
                    R.FilterGroup(1);
                    R.CopyFilters(O);
                end;
            'G1SetView':
                begin
                    R.FilterGroup(1);
                    R.SetView('where(Tag=filter(2..5))');
                end;
            'G1SetViewEmpty':
                begin
                    R.FilterGroup(1);
                    R.SetView('');
                end;
            'G1SetRecFilter':
                begin
                    R.Get(2);
                    R.FilterGroup(1);
                    R.SetRecFilter();
                end;
            'G1Copy':
                begin
                    R.FilterGroup(1);
                    R.Copy(O);
                end;
            'G1CopyFilter':
                begin
                    O.SetRange(Id);
                    R.FilterGroup(1);
                    R.CopyFilter(Id, O.Tag);
                end;
            'G1Reads':
                begin
                    R.FilterGroup(1);
                    R.Init();
                    R.SetCurrentKey(Tag);
                    Res(R.Get(2));
                    Res(R.FindFirst());
                    Res(R.Count());
                end;
            'G1SetRangeNoValue':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Amount);
                end;
            else begin
                ActRef(Call, OnTemp);
                exit;
            end;
        end;
        Obs(R);
    end;

    local procedure ActRef(Call: Text; OnTemp: Boolean)
    var
        RR: RecordRef;
        Other: RecordRef;
        O: Record "G1C Row";
        F: FieldRef;
        K: KeyRef;
    begin
        RR.Open(Database::"G1C Row", OnTemp);
        case Call of
            'RRNone':
                ;
            'RRNames':
                begin
                    Res(RR.Number());
                    Res(RR.Name());
                    Res(RR.Caption());
                    Res(RR.FieldCount() > 0);
                    Res(RR.KeyCount());
                    Res(RR.FieldExist(2));
                end;
            'RRKeyAndField':
                begin
                    K := RR.KeyIndex(1);
                    F := RR.FieldIndex(1);
                    F := RR.Field(2);
                    Res(K.FieldCount());
                    Res(F.Number());
                    Res(RR.CurrentKeyIndex());
                end;
            'RRInit':
                begin
                    RR.Init();
                    Res(RR.RecordId());
                end;
            'RRFieldValidate':
                begin
                    F := RR.Field(5);
                    F.Validate(5);
                end;
            'RRFieldTestFails':
                begin
                    F := RR.Field(2);
                    F.TestField();
                end;
            'RRFieldSetRange':
                begin
                    F := RR.Field(1);
                    F.SetRange(2, 5);
                end;
            'RRFieldSetFilter':
                begin
                    F := RR.Field(1);
                    F.SetFilter('1|3|6');
                    Res(F.GetFilter());
                end;
            'RRFindLast':
                begin
                    Res(RR.FindLast());
                    Res(RR.Field(1).Value);
                end;
            'RRGet':
                begin
                    O.Id := 2;
                    Res(RR.Get(O.RecordId()));
                end;
            'RRGetBySystemId':
                Res(RR.GetBySystemId(Sid2));
            'RRReset':
                RR.Reset();
            'RRCloseOpen':
                begin
                    RR.Close();
                    RR.Open(Database::"G1C Row", OnTemp);
                end;
            'RRInsert':
                begin
                    RR.Field(1).Value := 9;
                    RR.Field(3).Value := 3;
                    Res(RR.Insert(true));
                end;
            'RRModify':
                begin
                    RR.Field(1).Value := 2;
                    RR.Field(2).Value := 8;
                    Res(RR.Modify());
                end;
            'RRDelete':
                begin
                    RR.Field(1).Value := 2;
                    Res(RR.Delete());
                end;
            'RRDeleteAll':
                RR.DeleteAll();
            'RRGetTable':
                begin
                    O.SetRange(Id, 2, 5);
                    RR.GetTable(O);
                end;
            'RRSetTable':
                begin
                    RR.SetTable(O);
                    Obs(O);
                    exit;
                end;
            'RRDuplicate':
                begin
                    Other := RR.Duplicate();
                    Ref(Other);
                    exit;
                end;
            'RRAssign':
                begin
                    Other := RR;
                    Ref(Other);
                    exit;
                end;
            'RRSetView':
                RR.SetView('where(Id=filter(2..5))');
            'RRSetRecFilter':
                begin
                    O.Id := 2;
                    RR.Get(O.RecordId());
                    RR.SetRecFilter();
                end;
            'RRReadIsolation':
                RR.ReadIsolation(IsolationLevel::ReadCommitted);
            'RRSetLoadFields':
                Res(RR.SetLoadFields(2));
            'RRCurrentKeyIndex':
                begin
                    RR.CurrentKeyIndex(2);
                    Res(RR.CurrentKey());
                    Res(RR.GetView(false));
                end;
            'RRQueries':
                begin
                    Res(RR.IsEmpty());
                    Res(RR.HasFilter());
                    Res(RR.IsTemporary());
                    Res(RR.CountApprox());
                end;
            'G1RRReset':
                begin
                    RR.FilterGroup(1);
                    RR.Reset();
                end;
            'G1RRSetView':
                begin
                    RR.FilterGroup(1);
                    RR.SetView('where(Tag=filter(2..5))');
                end;
            'G1RRFieldSetRange':
                begin
                    RR.FilterGroup(1);
                    RR.Field(2).SetRange(2, 5);
                end;
            else
                Error('unknown call %1', Call);
        end;
        Ref(RR);
    end;
}
