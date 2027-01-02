// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// The tables, the log with its manually bound database event subscribers, and the statement codeunit of
// G1uEmptyBoundFlowTests.al.

// One cell: which table, which statement and who changes the set of filter group 1. Never inserted.
table 77200 "LT G1U Req"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Code[10]) { }
        field(2; "Table Id"; Integer) { }
        field(3; Stmt; Code[10]) { }
        field(6; Holder; Boolean) { }
        field(10; Giver; Code[10]) { }
        field(11; Mode; Code[10]) { }
        field(12; Op; Integer) { }
        field(13; Fld; Integer) { }
    }
    keys
    {
        key(PK; Name) { Clustered = true; }
    }
}

table 77201 "LT G1U Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Val; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// A FlowFilter and the FlowField that reads it. The database events are on for this table.
table 77202 "LT G1U FT On"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
        field(4; FF; Integer) { FieldClass = FlowFilter; }
        field(5; Flow; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT G1U Line".Val where("No." = field("No."), Val = field(FF)));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1U Ctx";
    begin
        C.FlowOn('OnModify', Rec);
    end;

    trigger OnDelete()
    var
        C: Codeunit "LT G1U Ctx";
    begin
        C.FlowOn('OnDelete', Rec);
    end;
}

// The same shape. The database events stay off for this table.
table 77203 "LT G1U FT Off"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
        field(4; FF; Integer) { FieldClass = FlowFilter; }
        field(5; Flow; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT G1U Line".Val where("No." = field("No."), Val = field(FF)));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        C: Codeunit "LT G1U Ctx";
    begin
        C.FlowOff('OnModify', Rec);
    end;

    trigger OnDelete()
    var
        C: Codeunit "LT G1U Ctx";
    begin
        C.FlowOff('OnDelete', Rec);
    end;
}

// Empty text in the key, a Text field and a Code field.
table 77204 "LT G1U FX"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Note; Integer) { }
        field(4; Txt; Text[30]) { }
        field(5; Cd; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The state and the log of one cell. The subscribers run only while a test has bound this codeunit.
codeunit 77680 "LT G1U Ctx"
{
    SingleInstance = true;
    EventSubscriberInstance = Manual;

    var
        Q: Record "LT G1U Req";
        SR: RecordRef;
        T: Text;
        Armed: Boolean;
        Changed: Boolean;

    // Seeds the rows, makes one write of the table, sets the holder's filters, runs the statement and returns
    // pre = the set before it, the log, the error, the set afterwards and the rows without the set.
    procedure RunCell(var Req: Record "LT G1U Req") Result: Text
    var
        W: RecordRef;
        Pre: Text;
        Err: Text;
    begin
        Q := Req;
        T := '';
        Armed := false;
        Changed := false;
        Seed();
        W.Open(Q."Table Id");
        W.Field(1).Value('ZZ');
        W.Insert();
        W.Delete();
        Commit();
        Clear(SR);
        SR.Open(Q."Table Id");
        SR.FilterGroup(1);
        if Q.Holder then
            if Q.Mode = 'START' then
                SetForm()
            else
                SR.Field(2).SetRange(2, 6);
        SR.FilterGroup(0);
        Pre := SetNow();
        Armed := true;
        if Codeunit.Run(Codeunit::"LT G1U Stmt", Q) then
            Err := 'E-none'
        else
            Err := GetLastErrorText();
        Armed := false;
        Result := 'pre=' + Pre + ' ' + T + ' err=' + Err + ' set=' + SetNow() + ' rows=' + AllRows();
        Clear(SR);
        Clean();
    end;

    local procedure Clean()
    var
        R: RecordRef;
        Line: Record "LT G1U Line";
    begin
        R.Open(Q."Table Id");
        R.DeleteAll();
        Line.DeleteAll();
        Commit();
    end;

    local procedure Seed()
    var
        R: RecordRef;
        Line: Record "LT G1U Line";
        I: Integer;
    begin
        Clean();
        if Q."Table Id" = Database::"LT G1U FX" then begin
            AddFX('', 2, 'x', '');
            AddFX('A', 3, '', 'B');
            AddFX('B', 4, 'b', 'A');
            AddFX('C', 9, '', '');
            AddFX('D', 9, 'd', 'D');
        end else begin
            R.Open(Q."Table Id");
            for I := 1 to 3 do begin
                R.Init();
                R.Field(1).Value(Format(I));
                R.Field(2).Value(I + 1);
                R.Insert();
            end;
            R.Init();
            R.Field(1).Value('9');
            R.Field(2).Value(9);
            R.Insert();
            for I := 1 to 3 do begin
                Line."No." := Format(I);
                Line.Val := 10 * (I + 1);
                Line.Insert();
            end;
        end;
        Commit();
    end;

    local procedure AddFX(No: Code[20]; Qty: Integer; Txt: Text[30]; Cd: Code[20])
    var
        FX: Record "LT G1U FX";
    begin
        FX."No." := No;
        FX.Qty := Qty;
        FX.Txt := Txt;
        FX.Cd := Cd;
        FX.Insert();
    end;

    // Op 1 '>', 2 '>=', 3 '<', 4 '<=', 5 'v..', 6 '..v' with an empty bound; 7 the range 30..50.
    local procedure SetForm()
    var
        F: FieldRef;
    begin
        F := SR.Field(Q.Fld);
        case Q.Op of
            1:
                F.SetFilter('>%1', '');
            2:
                F.SetFilter('>=%1', '');
            3:
                F.SetFilter('<%1', '');
            4:
                F.SetFilter('<=%1', '');
            5:
                F.SetFilter('%1..', '');
            6:
                F.SetFilter('..%1', '');
            7:
                F.SetRange(30, 50);
        end;
    end;

    procedure FlowOn(Name: Text; var R: Record "LT G1U FT On")
    begin
        if not Armed then
            exit;
        R.CalcFields(Flow);
        T += Name + ' ' + R."No." + ' s' + Format(R.Flow) + '|';
        if (Q.Giver = 'TRG') and not Changed then begin
            Act();
            R.CalcFields(Flow);
            T += 'post ' + Name + ' ' + R."No." + ' s' + Format(R.Flow) + '|';
        end;
    end;

    procedure FlowOff(Name: Text; var R: Record "LT G1U FT Off")
    begin
        if not Armed then
            exit;
        R.CalcFields(Flow);
        T += Name + ' ' + R."No." + ' s' + Format(R.Flow) + '|';
        if (Q.Giver = 'TRG') and not Changed then begin
            Act();
            R.CalcFields(Flow);
            T += 'post ' + Name + ' ' + R."No." + ' s' + Format(R.Flow) + '|';
        end;
    end;

    // The giver changes the set once: REPLACE takes the first filter back, GAIN keeps it.
    local procedure Act()
    begin
        Changed := true;
        SR.FilterGroup(1);
        if Q.Mode = 'REPLACE' then
            SR.Field(2).SetRange();
        SetForm();
        SR.FilterGroup(0);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if not (TableId in [Database::"LT G1U FT On", Database::"LT G1U FT Off", Database::"LT G1U FX"]) then
            exit;
        if Armed then
            T += 'ask|';
        if TableId = Database::"LT G1U FT Off" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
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

    local procedure Seen(Ev: Text; var RecRef: RecordRef)
    begin
        if not Armed then
            exit;
        if RecRef.Number <> Q."Table Id" then
            exit;
        See(Ev, RecRef);
        if (Q.Giver = 'EV') and not Changed then begin
            Act();
            See('post ' + Ev, RecRef);
        end;
    end;

    local procedure RowName(var RecRef: RecordRef): Text
    begin
        exit('''' + Format(RecRef.Field(1).Value) + '''');
    end;

    // The event letter, "No.", the RecordRef's filters per group, n = Count() and s = the FlowField.
    local procedure See(Ev: Text; var RecRef: RecordRef)
    var
        G: Integer;
        I: Integer;
        F: Text;
        X: Text;
    begin
        G := RecRef.FilterGroup();
        X := Ev + RowName(RecRef);
        for I := 0 to 3 do begin
            RecRef.FilterGroup(I);
            F := RecRef.GetFilters();
            if F <> '' then
                X += ' ' + Format(I) + '[' + F + ']';
        end;
        RecRef.FilterGroup(G);
        X += ' n' + Format(RecRef.Count());
        if Q."Table Id" <> Database::"LT G1U FX" then
            if RecRef.Field(5).CalcField() then
                X += ' s' + Format(RecRef.Field(5).Value);
        T += X + '|';
    end;

    local procedure SetNow(): Text
    var
        RR: RecordRef;
    begin
        RR.Open(Q."Table Id");
        RR.FilterGroup(1);
        exit('[' + RR.GetFilters() + ']');
    end;

    // Takes the set back and lists every row as "No.":Note.
    local procedure AllRows() X: Text
    var
        RR: RecordRef;
    begin
        RR.Open(Q."Table Id");
        RR.FilterGroup(1);
        RR.Field(2).SetRange();
        RR.Field(3).SetRange();
        if Q."Table Id" = Database::"LT G1U FX" then begin
            RR.Field(1).SetRange();
            RR.Field(4).SetRange();
            RR.Field(5).SetRange();
        end else
            RR.Field(4).SetRange();
        RR.FilterGroup(0);
        if RR.FindSet() then
            repeat
                X += RowName(RR) + ':' + Format(RR.Field(3).Value) + ' ';
            until RR.Next() = 0;
        X := DelChr(X, '>', ' ');
    end;
}

// The statement of the cell, without an error of its own.
codeunit 77681 "LT G1U Stmt"
{
    TableNo = "LT G1U Req";

    trigger OnRun()
    var
        FTOn: Record "LT G1U FT On";
        FTOff: Record "LT G1U FT Off";
        FX: Record "LT G1U FX";
        M: Boolean;
    begin
        M := Rec.Stmt = 'M';
        case Rec."Table Id" of
            Database::"LT G1U FT On":
                if M then
                    FTOn.ModifyAll(Note, 30, true)
                else
                    FTOn.DeleteAll(true);
            Database::"LT G1U FT Off":
                if M then
                    FTOff.ModifyAll(Note, 30, true)
                else
                    FTOff.DeleteAll(true);
            Database::"LT G1U FX":
                if M then
                    FX.ModifyAll(Note, 30, true)
                else
                    FX.DeleteAll(true);
        end;
    end;
}
