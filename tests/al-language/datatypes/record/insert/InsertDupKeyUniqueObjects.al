table 64910 "LT DKU Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; K; Code[10]) { }
        field(2; U; Code[10]) { }
        field(3; A; Text[10]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
        key(UK; U) { Unique = true; }
    }

    trigger OnInsert()
    var
        Mode: Codeunit "LT DKU Mode";
        O: Record "LT DKU Row";
    begin
        if Mode.TakeIdInTrigger() then begin
            O.Get(Mode.IdOf());
            Rec.SystemId := O.SystemId;
        end;
        // Rec becomes a stored row: its primary key and its SystemId are both taken
        if Mode.TakeRowInTrigger() then begin
            Rec.Get(Mode.IdOf());
            Rec.Modify();
        end;
    end;
}

codeunit 85054 "LT DKU Mode"
{
    SingleInstance = true;

    var
        Setup: Integer;
        NewK: Code[10];
        NewU: Code[10];
        IdRow: Code[10];
        Guard: Boolean;
        InTrigger: Boolean;
        RowInTrigger: Boolean;
        Lines: List of [Text];

    procedure Arm(NewSetup: Integer; K: Code[10]; U: Code[10]; Id: Code[10]; G: Boolean)
    begin
        Setup := NewSetup;
        NewK := K;
        NewU := U;
        IdRow := Id;
        Guard := G;
        InTrigger := NewSetup in [31, 34, 35];
        RowInTrigger := NewSetup in [36, 37];
        Clear(Lines);
    end;

    procedure GetSetup(): Integer
    begin
        exit(Setup);
    end;

    procedure K(): Code[10]
    begin
        exit(NewK);
    end;

    procedure U(): Code[10]
    begin
        exit(NewU);
    end;

    procedure IdOf(): Code[10]
    begin
        exit(IdRow);
    end;

    procedure Guarded(): Boolean
    begin
        exit(Guard);
    end;

    procedure TakeIdInTrigger(): Boolean
    begin
        if not InTrigger then
            exit(false);
        InTrigger := false;
        exit(true);
    end;

    procedure TakeRowInTrigger(): Boolean
    begin
        if not RowInTrigger then
            exit(false);
        RowInTrigger := false;
        exit(true);
    end;

    procedure Put(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Entries(): List of [Text]
    begin
        exit(Lines);
    end;
}

codeunit 85055 "LT DKU Worker"
{
    trigger OnRun()
    var
        Mode: Codeunit "LT DKU Mode";
        U: Record "LT DKU Row";
        S: Record "LT DKU Row";
        Ok: Boolean;
    begin
        U.K := Mode.K();
        U.U := Mode.U();
        U.A := 'new';
        // setups 32 to 37: the Insert is the last statement of an asserterror, as a statement (even) or with its answer used
        if Mode.GetSetup() >= 32 then begin
            if Mode.GetSetup() mod 2 = 0 then
                asserterror U.Insert(true)
            else
                asserterror Ok := U.Insert(true);
            Mode.Put('after ok=' + Format(Ok));
            exit;
        end;
        if Mode.GetSetup() = 30 then begin
            S.Get(Mode.IdOf());
            U.SystemId := S.SystemId;
            if Mode.Guarded() then
                Mode.Put('ins=' + Format(U.Insert(true, true)))
            else
                U.Insert(true, true);
        end else
            if Mode.Guarded() then
                Mode.Put('ins=' + Format(U.Insert(true)))
            else
                U.Insert(true);
        S.Get('K1');
        Mode.Put('same1=' + Format(U.SystemId = S.SystemId));
        S.Get('K2');
        Mode.Put('same2=' + Format(U.SystemId = S.SystemId));
    end;
}
