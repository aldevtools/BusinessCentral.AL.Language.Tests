// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-systemrowversion-method
// Scope: in-scope
// local object: ids 93165 to 93168 are free in the whole tree (check-object-ids and the cross-PR check).
// Probe (al-runner PR 10804, follow-up of TempRowVersionEvents.al): what the table triggers, the table extension triggers and the
//   OnBefore/OnAfter subscribers of a table read from SystemRowVersion (field 0) while Insert(true), Modify(true), Rename and Delete(true) run
//   on a temporary record. Each trigger reads the field five ways: the Record field, FieldRef.Value (RecordRef.GetTable, Field(0)),
//   TestField(SystemRowVersion, <version before the call>), TestField(SystemRowVersion, 0) and TestField(SystemRowVersion).
//   Readings are tagged against the version read right before the call: `0`, `same`, `up`, `down`; a TestField gives `ok` or `E`.
//   Rows: a new temporary row, a temporary row filled by TransferFields from a database row, one filled by Copy from a database
//   row, and a database row as control.
// BC versions: 27, 28, 29 by CI
table 93165 "Temp Row Version Trig"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('t-ins', Rec);
    end;

    trigger OnModify()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('t-mod', Rec);
    end;

    trigger OnRename()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('t-ren', Rec);
    end;

    trigger OnDelete()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('t-del', Rec);
    end;
}

tableextension 93166 "Temp Row Version Trig Ext" extends "Temp Row Version Trig"
{
    trigger OnInsert()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('x-ins', Rec);
    end;

    trigger OnModify()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('x-mod', Rec);
    end;

    trigger OnRename()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('x-ren', Rec);
    end;

    trigger OnDelete()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Read('x-del', Rec);
    end;
}

codeunit 93167 "Temp Row Version Reads"
{
    SingleInstance = true;

    var
        Lines: Text;
        Errs: Text;
        Ref: BigInteger;

    procedure Start(What: Text; Reference: BigInteger)
    begin
        Ref := Reference;
        Lines += ' | ' + What + ':';
    end;

    procedure Read(What: Text; var Rec: Record "Temp Row Version Trig")
    var
        RecRef: RecordRef;
        FRef: FieldRef;
        FromField: BigInteger;
    begin
        RecRef.GetTable(Rec);
        FRef := RecRef.Field(0);
        FromField := FRef.Value;
        Lines += ' ' + What + '=' + Tag(Rec.SystemRowVersion) + '/' + Tag(FromField) +
            '/r:' + Outcome(What + ' ref', TestRef(Rec)) +
            '/z:' + Outcome(What + ' zero', TestZero(Rec)) +
            '/n:' + Outcome(What + ' none', TestNone(Rec));
    end;

    procedure Caller(Version: BigInteger)
    begin
        Lines += ' caller=' + Tag(Version);
    end;

    local procedure Tag(Version: BigInteger): Text
    begin
        if Version = 0 then
            exit('0');
        if Version = Ref then
            exit('same');
        if Version > Ref then
            exit('up');
        exit('down');
    end;

    local procedure Outcome(What: Text; Passed: Boolean): Text
    var
        Shaped: Text;
    begin
        if Passed then
            exit('ok');
        Shaped := Shape(GetLastErrorText());
        // Errs keeps each shaped text once, labeled with the first place that raised it; the per-cell ok/E in Lines pins every place.
        if StrPos(Errs, Shaped) = 0 then
            Errs += ' [' + What + '] ' + Shaped;
        ClearLastError();
        exit('E');
    end;

    local procedure Shape(Value: Text): Text
    var
        Result: Text;
        i: Integer;
        LastDigit: Boolean;
        IsDigit: Boolean;
    begin
        for i := 1 to StrLen(Value) do begin
            IsDigit := Value[i] in ['0' .. '9'];
            if not (IsDigit and LastDigit) then
                if IsDigit then
                    Result += '#'
                else
                    Result += Value[i];
            LastDigit := IsDigit;
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TestRef(var Rec: Record "Temp Row Version Trig")
    begin
        Rec.TestField(SystemRowVersion, Ref);
    end;

    [TryFunction]
    local procedure TestZero(var Rec: Record "Temp Row Version Trig")
    begin
        Rec.TestField(SystemRowVersion, 0);
    end;

    [TryFunction]
    local procedure TestNone(var Rec: Record "Temp Row Version Trig")
    begin
        Rec.TestField(SystemRowVersion);
    end;

    procedure Take(): Text
    var
        Taken: Text;
    begin
        Taken := Lines;
        Lines := '';
        Errs := '';
        exit(Taken);
    end;

    procedure TakeErrors(): Text
    var
        Taken: Text;
    begin
        Taken := Errs;
        Lines := '';
        Errs := '';
        exit(Taken);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('b-ins', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('a-ins', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "Temp Row Version Trig"; var xRec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('b-mod', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Temp Row Version Trig"; var xRec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('a-mod', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BeforeRename(var Rec: Record "Temp Row Version Trig"; var xRec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('b-ren', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnAfterRenameEvent', '', false, false)]
    local procedure AfterRename(var Rec: Record "Temp Row Version Trig"; var xRec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('a-ren', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('b-del', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Version Trig", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "Temp Row Version Trig"; RunTrigger: Boolean)
    begin
        Read('a-del', Rec);
    end;
}

codeunit 93168 "Temp Row Version Trigger Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('actual: %1 || expected: %2', Actual, Expected);
    end;

    local procedure RunOps(var Rec: Record "Temp Row Version Trig")
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Reads.Start('ins', Rec.SystemRowVersion);
        Rec.Id := 1;
        Rec.Insert(true);
        Reads.Caller(Rec.SystemRowVersion);
        Reads.Start('mod', Rec.SystemRowVersion);
        Rec.Name := 'a';
        Rec.Modify(true);
        Reads.Caller(Rec.SystemRowVersion);
        Reads.Start('ren', Rec.SystemRowVersion);
        Rec.Rename(2);
        Reads.Caller(Rec.SystemRowVersion);
        Reads.Start('del', Rec.SystemRowVersion);
        Rec.Delete(true);
        Reads.Caller(Rec.SystemRowVersion);
    end;

    local procedure NewDbRow(var Db: Record "Temp Row Version Trig")
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Db.DeleteAll();
        Db.Id := 100;
        Db.Insert(true);
        Db.Get(100);
        Reads.Take();
    end;

    local procedure Scenario(State: Integer)
    var
        Db: Record "Temp Row Version Trig";
        Tmp: Record "Temp Row Version Trig" temporary;
        Reads: Codeunit "Temp Row Version Reads";
    begin
        case State of
            0:
                begin
                    Db.DeleteAll();
                    Reads.Take();
                    RunOps(Db);
                end;
            1:
                begin
                    Reads.Take();
                    RunOps(Tmp);
                end;
            2:
                begin
                    NewDbRow(Db);
                    Tmp.TransferFields(Db, true);
                    RunOps(Tmp);
                end;
            3:
                begin
                    NewDbRow(Db);
                    Tmp.Copy(Db);
                    RunOps(Tmp);
                end;
        end;
    end;

    // CLAIM: readings of a database row in every trigger and subscriber of Insert, Modify, Rename and Delete
    [Test]
    procedure Persistent_Control()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(0);
        Check(Reads.Take(), ' | ins: b-ins=0/0/r:ok/z:ok/n:E t-ins=0/0/r:ok/z:ok/n:E x-ins=0/0/r:ok/z:ok/n:E a-ins=up/up/r:E/z:E/n:ok caller=up | mod: b-mod=same/same/r:ok/z:E/n:ok t-mod=same/same/r:ok/z:E/n:ok x-mod=same/same/r:ok/z:E/n:ok a-mod=up/up/r:E/z:E/n:ok caller=up | ren: b-ren=same/same/r:ok/z:E/n:ok t-ren=same/same/r:ok/z:E/n:ok x-ren=same/same/r:ok/z:E/n:ok a-ren=up/up/r:E/z:E/n:ok caller=up | del: b-del=same/same/r:ok/z:E/n:ok t-del=same/same/r:ok/z:E/n:ok x-del=same/same/r:ok/z:E/n:ok a-del=same/same/r:ok/z:E/n:ok caller=same');
    end;

    // CLAIM: the distinct error texts of the database row run
    [Test]
    procedure Persistent_ControlErrors()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(0);
        Check(Reads.TakeErrors(), ' [b-ins none] timestamp must have a value in Temp Row Version Trig: Id=#. It cannot be zero or empty. [a-ins ref] timestamp must be equal to ''#''  in Temp Row Version Trig: Id=#. Current value is ''#''.');
    end;

    // CLAIM: on a new temporary row every reading is 0 and the TestField with a value of 0 passes
    [Test]
    procedure TempNew_Triggers()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(1);
        Check(Reads.Take(), ' | ins: b-ins=0/0/r:ok/z:ok/n:E t-ins=0/0/r:ok/z:ok/n:E x-ins=0/0/r:ok/z:ok/n:E a-ins=0/0/r:ok/z:ok/n:E caller=0 | mod: b-mod=0/0/r:ok/z:ok/n:E t-mod=0/0/r:ok/z:ok/n:E x-mod=0/0/r:ok/z:ok/n:E a-mod=0/0/r:ok/z:ok/n:E caller=0 | ren: b-ren=0/0/r:ok/z:ok/n:E t-ren=0/0/r:ok/z:ok/n:E x-ren=0/0/r:ok/z:ok/n:E a-ren=0/0/r:ok/z:ok/n:E caller=0 | del: b-del=0/0/r:ok/z:ok/n:E t-del=0/0/r:ok/z:ok/n:E x-del=0/0/r:ok/z:ok/n:E a-del=0/0/r:ok/z:ok/n:E caller=0');
    end;

    // CLAIM: the distinct error texts of the new temporary row run
    [Test]
    procedure TempNew_TriggersErrors()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(1);
        Check(Reads.TakeErrors(), ' [b-ins none] timestamp must have a value in Temp Row Version Trig: Id=#. It cannot be zero or empty.');
    end;

    // CLAIM: on a row filled by TransferFields every reading is the database row's version
    [Test]
    procedure TempTransferFields_Triggers()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(2);
        Check(Reads.Take(), ' | ins: b-ins=same/same/r:ok/z:E/n:ok t-ins=same/same/r:ok/z:E/n:ok x-ins=same/same/r:ok/z:E/n:ok a-ins=same/same/r:ok/z:E/n:ok caller=same | mod: b-mod=same/same/r:ok/z:E/n:ok t-mod=same/same/r:ok/z:E/n:ok x-mod=same/same/r:ok/z:E/n:ok a-mod=same/same/r:ok/z:E/n:ok caller=same | ren: b-ren=same/same/r:ok/z:E/n:ok t-ren=same/same/r:ok/z:E/n:ok x-ren=same/same/r:ok/z:E/n:ok a-ren=same/same/r:ok/z:E/n:ok caller=same | del: b-del=same/same/r:ok/z:E/n:ok t-del=same/same/r:ok/z:E/n:ok x-del=same/same/r:ok/z:E/n:ok a-del=same/same/r:ok/z:E/n:ok caller=same');
    end;

    // CLAIM: the distinct error texts of the TransferFields run
    [Test]
    procedure TempTransferFields_TriggersErrors()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(2);
        Check(Reads.TakeErrors(), ' [b-ins zero] timestamp must be equal to ''#''  in Temp Row Version Trig: Id=#. Current value is ''#''.');
    end;

    // CLAIM: on a row filled by Copy every reading is the database row's version
    [Test]
    procedure TempCopy_Triggers()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(3);
        Check(Reads.Take(), ' | ins: b-ins=same/same/r:ok/z:E/n:ok t-ins=same/same/r:ok/z:E/n:ok x-ins=same/same/r:ok/z:E/n:ok a-ins=same/same/r:ok/z:E/n:ok caller=same | mod: b-mod=same/same/r:ok/z:E/n:ok t-mod=same/same/r:ok/z:E/n:ok x-mod=same/same/r:ok/z:E/n:ok a-mod=same/same/r:ok/z:E/n:ok caller=same | ren: b-ren=same/same/r:ok/z:E/n:ok t-ren=same/same/r:ok/z:E/n:ok x-ren=same/same/r:ok/z:E/n:ok a-ren=same/same/r:ok/z:E/n:ok caller=same | del: b-del=same/same/r:ok/z:E/n:ok t-del=same/same/r:ok/z:E/n:ok x-del=same/same/r:ok/z:E/n:ok a-del=same/same/r:ok/z:E/n:ok caller=same');
    end;

    // CLAIM: the distinct error texts of the Copy run
    [Test]
    procedure TempCopy_TriggersErrors()
    var
        Reads: Codeunit "Temp Row Version Reads";
    begin
        Scenario(3);
        Check(Reads.TakeErrors(), ' [b-ins zero] timestamp must be equal to ''#''  in Temp Row Version Trig: Id=#. Current value is ''#''.');
    end;
}
