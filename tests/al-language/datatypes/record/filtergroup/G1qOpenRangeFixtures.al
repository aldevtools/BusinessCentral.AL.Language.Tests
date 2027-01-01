// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// The log, login and row codeunits of G1qOpenRangeEvents.al. The global database triggers are on for the tables of
// G1qOpenRangeTables.al only.
codeunit 77671 "LT G1Q Ctx"
{
    SingleInstance = true;

    var
        SR: RecordRef;
        CR: RecordRef;
        T: Text;
        Change: Text;
        How: Text;
        Armed: Boolean;
        Table: Integer;
        FieldNo: Integer;

    // Another variable than the writer sets the set in filter group 1.
    procedure Hold(TableId: Integer; Form: Text)
    begin
        Clear(SR);
        SR.Open(TableId);
        SR.FilterGroup(1);
        SetForm(SR, Form);
        SR.FilterGroup(0);
    end;

    // Returns the set before the write and starts the log. NewChange is the set the first database event sets.
    procedure Arm(TableId: Integer; NewFieldNo: Integer; NewChange: Text; NewHow: Text) Pre: Text
    var
        Seeder: Codeunit "LT G1Q Seed";
    begin
        // Each test has its own table, so the rows are made here, before the log starts.
        Armed := false;
        Seeder.Seed(TableId, NewFieldNo);
        Table := TableId;
        FieldNo := NewFieldNo;
        Pre := SetNow();
        T := '';
        Change := NewChange;
        How := NewHow;
        Armed := true;
    end;

    procedure Check(Expected: Text; Pre: Text; var WR: RecordRef)
    var
        Assert: Codeunit Assert;
        Writer: Text;
        Now: Text;
    begin
        Armed := false;
        Writer := Filters(WR);
        Now := SetNow();
        Assert.AreEqual(Expected, StrSubstNo('pre=%1 %2 w=%3 set=%4 rows=%5', Pre, T, Writer, Now, Rows()), 'pre, event log, writer filters, set, rows');
    end;

    procedure Apply(TableId: Integer; Form: Text)
    var
        RR: RecordRef;
    begin
        RR.Open(TableId);
        RR.FilterGroup(1);
        SetForm(RR, Form);
        RR.FilterGroup(0);
    end;

    local procedure SetForm(var RR: RecordRef; Form: Text)
    begin
        case Form of
            'Range26':
                RR.Field(2).SetFilter('2..6');
            'Q3':
                RR.Field(2).SetFilter('>=3');
            'Q5':
                RR.Field(2).SetFilter('>=5');
            'Q4':
                RR.Field(2).SetFilter('<=4');
            'IntGe':
                RR.Field(6).SetFilter('>=%1', 4);
            'IntLe':
                RR.Field(6).SetFilter('<=%1', 4);
            'IntGt':
                RR.Field(6).SetFilter('>%1', 4);
            'IntLt':
                RR.Field(6).SetFilter('<%1', 4);
            'IntFrom':
                RR.Field(6).SetFilter('%1..', 4);
            'IntTo':
                RR.Field(6).SetFilter('..%1', 4);
            'DecGe':
                RR.Field(16).SetFilter('>=%1', 4.5);
            'DecLe':
                RR.Field(16).SetFilter('<=%1', 4.5);
            'DecGt':
                RR.Field(16).SetFilter('>%1', 4.5);
            'DecLt':
                RR.Field(16).SetFilter('<%1', 4.5);
            'DecFrom':
                RR.Field(16).SetFilter('%1..', 4.5);
            'DecTo':
                RR.Field(16).SetFilter('..%1', 4.5);
            'DateGe':
                RR.Field(11).SetFilter('>=%1', DMY2Date(5, 2, 2026));
            'DateLe':
                RR.Field(11).SetFilter('<=%1', DMY2Date(5, 2, 2026));
            'DateGt':
                RR.Field(11).SetFilter('>%1', DMY2Date(5, 2, 2026));
            'DateLt':
                RR.Field(11).SetFilter('<%1', DMY2Date(5, 2, 2026));
            'DateFrom':
                RR.Field(11).SetFilter('%1..', DMY2Date(5, 2, 2026));
            'DateTo':
                RR.Field(11).SetFilter('..%1', DMY2Date(5, 2, 2026));
            'TxtGe':
                RR.Field(5).SetFilter('>=%1', 'x5');
            'TxtLe':
                RR.Field(5).SetFilter('<=%1', 'x5');
            'TxtGt':
                RR.Field(5).SetFilter('>%1', 'x5');
            'TxtLt':
                RR.Field(5).SetFilter('<%1', 'x5');
            'TxtFrom':
                RR.Field(5).SetFilter('%1..', 'x5');
            'TxtTo':
                RR.Field(5).SetFilter('..%1', 'x5');
            'CodGe':
                RR.Field(4).SetFilter('>=%1', 'A5');
            'CodLe':
                RR.Field(4).SetFilter('<=%1', 'A5');
            'CodGt':
                RR.Field(4).SetFilter('>%1', 'A5');
            'CodLt':
                RR.Field(4).SetFilter('<%1', 'A5');
            'CodFrom':
                RR.Field(4).SetFilter('%1..', 'A5');
            'CodTo':
                RR.Field(4).SetFilter('..%1', 'A5');
            'KeyGe':
                RR.Field(1).SetFilter('>=%1', '5');
            'KeyLe':
                RR.Field(1).SetFilter('<=%1', '5');
            'KeyGt':
                RR.Field(1).SetFilter('>%1', '5');
            'KeyLt':
                RR.Field(1).SetFilter('<%1', '5');
            'KeyFrom':
                RR.Field(1).SetFilter('%1..', '5');
            'KeyTo':
                RR.Field(1).SetFilter('..%1', '5');
        end;
    end;

    local procedure SetNow(): Text
    var
        RR: RecordRef;
    begin
        RR.Open(Table);
        RR.FilterGroup(1);
        exit('[' + RR.GetFilters() + ']');
    end;

    // Takes the set back and lists every row as "No.":Qty:Note.
    local procedure Rows() X: Text
    var
        RR: RecordRef;
    begin
        RR.Open(Table);
        RR.FilterGroup(1);
        RR.Field(1).SetRange();
        RR.Field(2).SetRange();
        RR.Field(FieldNo).SetRange();
        RR.FilterGroup(0);
        if RR.FindSet() then
            repeat
                X += Format(RR.Field(1).Value) + ':' + Format(RR.Field(2).Value) + ':' + Format(RR.Field(3).Value) + ' ';
            until RR.Next() = 0;
    end;

    local procedure Filters(var RR: RecordRef) X: Text
    var
        I: Integer;
        G: Integer;
    begin
        G := RR.FilterGroup();
        for I := 0 to 2 do begin
            RR.FilterGroup(I);
            X += Format(I) + '[' + RR.GetFilters() + ']';
        end;
        RR.FilterGroup(G);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if (TableId < Database::"LT G1Q T001") or (TableId > Database::"LT G1Q T087") then
            exit;
        if Armed then
            T += 'ask|';
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnIns(RecRef: RecordRef)
    begin
        Seen('i', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnMod(RecRef: RecordRef)
    begin
        Seen('m', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDel(RecRef: RecordRef)
    begin
        Seen('d', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseRename', '', false, false)]
    local procedure OnRen(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        Seen('r', RecRef);
        Seen('x', xRecRef);
    end;

    // While a test is armed only its own statement writes.
    local procedure Seen(Ev: Text; var RecRef: RecordRef)
    begin
        if not Armed then
            exit;
        See(Ev, RecRef);
        if Change <> '' then begin
            Act();
            See('post ' + Ev, RecRef);
        end;
    end;

    // The event letter, "No.", the RecordRef's filters per group and n = Count().
    local procedure See(Ev: Text; var RecRef: RecordRef)
    var
        G: Integer;
        I: Integer;
        F: Text;
        X: Text;
    begin
        G := RecRef.FilterGroup();
        X := Ev + Format(RecRef.Field(1).Value);
        if G <> 0 then
            X += ' g' + Format(G);
        for I := 0 to 3 do begin
            RecRef.FilterGroup(I);
            F := RecRef.GetFilters();
            if F <> '' then
                X += ' ' + Format(I) + '[' + F + ']';
        end;
        RecRef.FilterGroup(G);
        X += ' n' + Format(RecRef.Count());
        T += X + '|';
    end;

    // The first database event of the statement changes the set: 'replace' takes Qty 2..6 back first.
    local procedure Act()
    var
        Form: Text;
    begin
        Form := Change;
        Change := '';
        Clear(CR);
        CR.Open(Table);
        CR.FilterGroup(1);
        if How = 'replace' then
            CR.Field(2).SetRange();
        CR.FilterGroup(0);
        Apply(Table, Form);
    end;
}

codeunit 77672 "LT G1Q Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Ctx: Codeunit "LT G1Q Ctx";
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Normal then
            exit;
        Ctx.Apply(Database::"LT G1Q T042", 'IntGe');
        Ctx.Apply(Database::"LT G1Q T043", 'IntGe');
        Ctx.Apply(Database::"LT G1Q T044", 'IntGe');
    end;
}

codeunit 77673 "LT G1Q Seed"
{
    // Rows 1 to 8; rows 3, 5, 7 and 8 carry the matching values of Cd, Txt and Dt. FieldNo is the field the set of the
    // table's test filters (2 = Qty, 1 = "No.": no further field).
    procedure Seed(TableId: Integer; FieldNo: Integer)
    var
        R: RecordRef;
        I: Integer;
        M: Boolean;
    begin
        R.Open(TableId);
        for I := 1 to 8 do begin
            M := I in [3, 5, 7, 8];
            R.Init();
            R.Field(1).Value(Format(I));
            R.Field(2).Value(I);
            R.Field(3).Value(0);
            case FieldNo of
                4:
                    if M then
                        R.Field(4).Value('A' + Format(I))
                    else
                        R.Field(4).Value('B' + Format(I));
                5:
                    if M then
                        R.Field(5).Value('x' + Format(I))
                    else
                        R.Field(5).Value('y' + Format(I));
                6:
                    R.Field(6).Value(I);
                11:
                    if M then
                        R.Field(11).Value(DMY2Date(I, 2, 2026))
                    else
                        R.Field(11).Value(DMY2Date(I, 2, 2025));
                16:
                    R.Field(16).Value(I + 0.5);
            end;
            R.Insert();
        end;
    end;
}
