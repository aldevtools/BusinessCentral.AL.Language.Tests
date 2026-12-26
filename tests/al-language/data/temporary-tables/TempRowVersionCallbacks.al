// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-systemrowversion-method
// Scope: in-scope
// local object: ids 93180 to 93183 are free in the whole tree (check-object-ids and the cross-PR check).
// Probe (al-runner PR 10804, follow-up of TempRowVersionEvents.al): what Rec.SystemRowVersion (field 0) reads after a table
//   extension's OnAfterInsert, OnAfterModify or OnAfterRename trigger loads another row into Rec (or a second buffer), in that
//   extension trigger, in the OnAfter subscriber that runs next and in the caller after the call, and what Record.FieldError and
//   FieldRef.FieldError of SystemRowVersion print at each of those places, for a new temporary row, a temporary row filled by
//   TransferFields from a database row, and a database row. The shared temporary table also holds a copy of database row 52
//   (version B); the transferred row carries the version A of database row 50. Tags: `0` zero, `A` version A, `B` version B,
//   `?` any other version (a version a database write just gave).
//   - Reload variants: 0 none, 1 same key through a second buffer (Copy(Rec, true) and Get; Rec keeps its version), 2 same key
//     into Rec (Get), 3 other key into Rec (Get(52)). Variants 0 to 2 leave the version of the target row (0 or A) in every
//     reader; variant 3 reads B in the extension trigger, the subscriber and the caller. Insert, Modify and Rename alike.
//   - FieldError of SystemRowVersion without a text names the field `timestamp` and prints the version of the row (0 for a new
//     temporary row, A for a transferred one) at every place, for Record and FieldRef, for Insert, Modify and Rename. A database
//     row prints its new version everywhere except one place: Record.FieldError in the extension's OnAfterInsert prints
//     9223372036854775807 (FieldRef.FieldError there, the subscriber and the caller print the new version).
//   Measured with a standalone app on local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session) on 2026-12-17: all three equal.
// BC versions: 27, 28, 29 by CI
table 93180 "Temp Row Callback Row"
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
}

tableextension 93181 "Temp Row Callback Row Ext" extends "Temp Row Callback Row"
{
    trigger OnAfterInsert()
    var
        Log: Codeunit "Temp Row Callback Log";
    begin
        Log.Callback('x-ins', Rec);
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "Temp Row Callback Log";
    begin
        Log.Callback('x-mod', Rec);
    end;

    trigger OnAfterRename()
    var
        Log: Codeunit "Temp Row Callback Log";
    begin
        Log.Callback('x-ren', Rec);
    end;
}

codeunit 93182 "Temp Row Callback Log"
{
    SingleInstance = true;

    var
        Line: Text;
        RefA: BigInteger;
        RefB: BigInteger;
        Mode: Integer;
        Variant: Integer;
        OtherId: Integer;

    /// Mode 1: versions after the reload variant. Mode 2: the FieldError texts, a version equal to RefA is tagged `same`.
    procedure Start(NewMode: Integer; NewVariant: Integer; A: BigInteger; B: BigInteger; Other: Integer)
    begin
        Mode := NewMode;
        Variant := NewVariant;
        RefA := A;
        RefB := B;
        OtherId := Other;
    end;

    procedure Take(): Text
    var
        Out: Text;
    begin
        Out := Line;
        Line := '';
        Mode := 0;
        exit(Out);
    end;

    local procedure Tag(Version: BigInteger): Text
    begin
        if Version = 0 then
            exit('0');
        if Version = RefA then
            exit('A');
        if Version = RefB then
            exit('B');
        exit('?');
    end;

    /// Ends one logged write: a separator, and no more logging until the next Start.
    procedure Separate()
    begin
        Line += ' |';
        Mode := 0;
    end;

    procedure Note(What: Text; Version: BigInteger)
    begin
        Line += ' ' + What + '=' + Tag(Version);
    end;

    [TryFunction]
    local procedure TryFieldError(var Rec: Record "Temp Row Callback Row")
    begin
        Rec.FieldError(SystemRowVersion);
    end;

    [TryFunction]
    local procedure TryRefFieldError(var Rec: Record "Temp Row Callback Row")
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        RecRef.Field(Rec.FieldNo(SystemRowVersion)).FieldError();
    end;

    local procedure ErrorText(var Rec: Record "Temp Row Callback Row"): Text
    var
        Text: Text;
    begin
        Text := GetLastErrorText();
        if Rec.SystemRowVersion <> 0 then
            Text := Text.Replace(Format(Rec.SystemRowVersion), '<' + Tag(Rec.SystemRowVersion) + '>');
        exit(Text);
    end;

    procedure Errors(What: Text; var Rec: Record "Temp Row Callback Row")
    begin
        if not TryFieldError(Rec) then
            Line += ' ' + What + '=[' + ErrorText(Rec) + ']';
        if not TryRefFieldError(Rec) then
            Line += '[' + ErrorText(Rec) + ']';
    end;

    procedure Callback(What: Text; var Rec: Record "Temp Row Callback Row")
    var
        Shared: Record "Temp Row Callback Row" temporary;
    begin
        case Mode of
            1:
                begin
                    case Variant of
                        1:
                            begin
                                Shared.Copy(Rec, true);
                                Shared.Get(Rec.Id);
                                Note(What + '~', Shared.SystemRowVersion);
                            end;
                        2:
                            Rec.Get(Rec.Id);
                        3:
                            Rec.Get(OtherId);
                    end;
                    Note(What, Rec.SystemRowVersion);
                end;
            2:
                Errors(What, Rec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Callback Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "Temp Row Callback Row"; RunTrigger: Boolean)
    begin
        Subscribe('s-ins', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Callback Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Temp Row Callback Row"; var xRec: Record "Temp Row Callback Row"; RunTrigger: Boolean)
    begin
        Subscribe('s-mod', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Temp Row Callback Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure AfterRename(var Rec: Record "Temp Row Callback Row"; var xRec: Record "Temp Row Callback Row"; RunTrigger: Boolean)
    begin
        Subscribe('s-ren', Rec);
    end;

    local procedure Subscribe(What: Text; var Rec: Record "Temp Row Callback Row")
    begin
        case Mode of
            1:
                Note(What, Rec.SystemRowVersion);
            2:
                Errors(What, Rec);
        end;
    end;
}

codeunit 93183 "Temp Row Callback Transfer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "Temp Row Callback Log";
        VersionA: BigInteger;
        VersionB: BigInteger;

    local procedure Check(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Log.Take();
        if Actual <> Expected then
            Error('%1', Actual);
    end;

    local procedure MakeDb(var DbA: Record "Temp Row Callback Row"; var DbB: Record "Temp Row Callback Row")
    begin
        DbA.DeleteAll();
        DbA.Id := 50;
        DbA.Insert();
        DbB.Id := 52;
        DbB.Insert();
        DbA.Get(50);
        DbB.Get(52);
        VersionA := DbA.SystemRowVersion;
        VersionB := DbB.SystemRowVersion;
    end;

    /// Op 1 Insert, 2 Modify, 3 Rename of the row 60 in Target (a temporary record that shares its table with the
    /// transferred row 52, or a database record). Mode as of Log.Start.
    local procedure Write(var Target: Record "Temp Row Callback Row"; Op: Integer; Mode: Integer; Variant: Integer; Tag: Text)
    begin
        Target.Id := 60;
        if Op > 1 then
            Target.Insert();
        Log.Start(Mode, Variant, VersionA, VersionB, 52);
        case Op of
            1:
                Target.Insert(true);
            2:
                begin
                    Target.Name := 'm';
                    Target.Modify(true);
                end;
            3:
                Target.Rename(61);
        end;
        if Mode = 1 then
            Log.Note(Tag, Target.SystemRowVersion)
        else
            Log.Errors(Tag, Target);
        Log.Separate();
    end;

    /// Kind 1 fresh temporary row, 2 temporary row transferred from row 50, 3 database row.
    local procedure Run(Kind: Integer; Mode: Integer; Variant: Integer; FirstOp: Integer; LastOp: Integer)
    var
        Op: Integer;
    begin
        for Op := FirstOp to LastOp do
            Phase(Op, Kind, Mode, Variant);
    end;

    local procedure Phase(Op: Integer; Kind: Integer; Mode: Integer; Variant: Integer)
    var
        DbA: Record "Temp Row Callback Row";
        DbB: Record "Temp Row Callback Row";
        Db: Record "Temp Row Callback Row";
        Other: Record "Temp Row Callback Row" temporary;
        Tmp: Record "Temp Row Callback Row" temporary;
        Tag: Text;
    begin
        MakeDb(DbA, DbB);
        Tag := 'c-' + SelectStr(Op, 'ins,mod,ren');
        if Kind = 3 then begin
            Db.DeleteAll();
            Write(Db, Op, Mode, Variant, Tag);
            exit;
        end;
        Other.Copy(Tmp, true);
        Other.TransferFields(DbB, true);
        Other.Id := 52;
        Other.Insert();
        if Kind = 2 then
            Tmp.TransferFields(DbA, true);
        Write(Tmp, Op, Mode, Variant, Tag);
    end;

    // CLAIM: a new temporary row reads 0 in the extension trigger, the subscriber and the caller when nothing is reloaded
    [Test]
    procedure Fresh_V0()
    begin
        Run(1, 1, 0, 1, 3);
        Check(' x-ins=0 s-ins=0 c-ins=0 | x-mod=0 s-mod=0 c-mod=0 | x-ren=0 s-ren=0 c-ren=0 |');
    end;

    // CLAIM: a same-key reload through a second buffer reads 0 there and leaves 0 in Rec, for a new temporary row
    [Test]
    procedure Fresh_V1()
    begin
        Run(1, 1, 1, 1, 3);
        Check(' x-ins~=0 x-ins=0 s-ins=0 c-ins=0 | x-mod~=0 x-mod=0 s-mod=0 c-mod=0 | x-ren~=0 x-ren=0 s-ren=0 c-ren=0 |');
    end;

    // CLAIM: a same-key Get into Rec reads 0 everywhere for a new temporary row
    [Test]
    procedure Fresh_V2()
    begin
        Run(1, 1, 2, 1, 3);
        Check(' x-ins=0 s-ins=0 c-ins=0 | x-mod=0 s-mod=0 c-mod=0 | x-ren=0 s-ren=0 c-ren=0 |');
    end;

    // CLAIM: Get of the other row into Rec reads that row's version B in the extension trigger, the subscriber and the caller
    [Test]
    procedure Fresh_V3()
    begin
        Run(1, 1, 3, 1, 3);
        Check(' x-ins=B s-ins=B c-ins=B | x-mod=B s-mod=B c-mod=B | x-ren=B s-ren=B c-ren=B |');
    end;

    // CLAIM: a transferred temporary row reads its version A everywhere when nothing is reloaded
    [Test]
    procedure Transferred_V0()
    begin
        Run(2, 1, 0, 1, 3);
        Check(' x-ins=A s-ins=A c-ins=A | x-mod=A s-mod=A c-mod=A | x-ren=A s-ren=A c-ren=A |');
    end;

    // CLAIM: a same-key reload through a second buffer reads A there and leaves A in Rec, for a transferred row
    [Test]
    procedure Transferred_V1()
    begin
        Run(2, 1, 1, 1, 3);
        Check(' x-ins~=A x-ins=A s-ins=A c-ins=A | x-mod~=A x-mod=A s-mod=A c-mod=A | x-ren~=A x-ren=A s-ren=A c-ren=A |');
    end;

    // CLAIM: a same-key Get into Rec reads A everywhere for a transferred row
    [Test]
    procedure Transferred_V2()
    begin
        Run(2, 1, 2, 1, 3);
        Check(' x-ins=A s-ins=A c-ins=A | x-mod=A s-mod=A c-mod=A | x-ren=A s-ren=A c-ren=A |');
    end;

    // CLAIM: Get of the other row into Rec reads B in the extension trigger, the subscriber and the caller, for a transferred row
    [Test]
    procedure Transferred_V3()
    begin
        Run(2, 1, 3, 1, 3);
        Check(' x-ins=B s-ins=B c-ins=B | x-mod=B s-mod=B c-mod=B | x-ren=B s-ren=B c-ren=B |');
    end;

    // CLAIM: FieldError of SystemRowVersion on a new temporary row prints `timestamp must not be 0` in the extension trigger, the subscriber and the caller, for Record and FieldRef
    [Test]
    procedure Errors_Fresh()
    begin
        Run(1, 2, 0, 1, 3);
        Check(' x-ins=[timestamp must not be 0 in Temp Row Callback Row Id=''60''.][timestamp must not be 0 in Temp Row Callback Row Id=''60''.] s-ins=[timestamp must not be 0 in Temp Row Callback Row Id=''60''.][timestamp must not be 0 in Temp Row Callback Row Id=''60''.] c-ins=[timestamp must not be 0 in Temp Row Callback Row Id=''60''.][timestamp must not be 0 in Temp Row Callback Row Id=''60''.] | x-mod=[timestamp must not be 0 in Temp Row Callback Row Id=''60''.][timestamp must not be 0 in Temp Row Callback Row Id=''60''.] s-mod=[timestamp must not be 0 in Temp Row Callback Row Id=''60''.][timestamp must not be 0 in Temp Row Callback Row Id=''60''.] c-mod=[timestamp must not be 0 in Temp Row Callback Row Id=''60''.][timestamp must not be 0 in Temp Row Callback Row Id=''60''.] | x-ren=[timestamp must not be 0 in Temp Row Callback Row Id=''61''.][timestamp must not be 0 in Temp Row Callback Row Id=''61''.] s-ren=[timestamp must not be 0 in Temp Row Callback Row Id=''61''.][timestamp must not be 0 in Temp Row Callback Row Id=''61''.] c-ren=[timestamp must not be 0 in Temp Row Callback Row Id=''61''.][timestamp must not be 0 in Temp Row Callback Row Id=''61''.] |');
    end;

    // CLAIM: the same on a transferred temporary row prints its version A
    [Test]
    procedure Errors_Transferred()
    begin
        Run(2, 2, 0, 1, 3);
        Check(' x-ins=[timestamp must not be <A> in Temp Row Callback Row Id=''60''.][timestamp must not be <A> in Temp Row Callback Row Id=''60''.] s-ins=[timestamp must not be <A> in Temp Row Callback Row Id=''60''.][timestamp must not be <A> in Temp Row Callback Row Id=''60''.] c-ins=[timestamp must not be <A> in Temp Row Callback Row Id=''60''.][timestamp must not be <A> in Temp Row Callback Row Id=''60''.] | x-mod=[timestamp must not be <A> in Temp Row Callback Row Id=''60''.][timestamp must not be <A> in Temp Row Callback Row Id=''60''.] s-mod=[timestamp must not be <A> in Temp Row Callback Row Id=''60''.][timestamp must not be <A> in Temp Row Callback Row Id=''60''.] c-mod=[timestamp must not be <A> in Temp Row Callback Row Id=''60''.][timestamp must not be <A> in Temp Row Callback Row Id=''60''.] | x-ren=[timestamp must not be <A> in Temp Row Callback Row Id=''61''.][timestamp must not be <A> in Temp Row Callback Row Id=''61''.] s-ren=[timestamp must not be <A> in Temp Row Callback Row Id=''61''.][timestamp must not be <A> in Temp Row Callback Row Id=''61''.] c-ren=[timestamp must not be <A> in Temp Row Callback Row Id=''61''.][timestamp must not be <A> in Temp Row Callback Row Id=''61''.] |');
    end;

    // CLAIM: on a database row Record.FieldError in the extension's OnAfterInsert prints the largest BigInteger, every other place prints the new version
    [Test]
    procedure Errors_Database_Insert()
    begin
        Run(3, 2, 0, 1, 1);
        Check(' x-ins=[timestamp must not be 9223372036854775807 in Temp Row Callback Row Id=''60''.][timestamp must not be <?> in Temp Row Callback Row Id=''60''.] s-ins=[timestamp must not be <?> in Temp Row Callback Row Id=''60''.][timestamp must not be <?> in Temp Row Callback Row Id=''60''.] c-ins=[timestamp must not be <?> in Temp Row Callback Row Id=''60''.][timestamp must not be <?> in Temp Row Callback Row Id=''60''.] |');
    end;

    // CLAIM: on a database row every place of OnAfterModify and OnAfterRename prints the new version
    [Test]
    procedure Errors_Database_ModifyRename()
    begin
        Run(3, 2, 0, 2, 3);
        Check(' x-mod=[timestamp must not be <?> in Temp Row Callback Row Id=''60''.][timestamp must not be <?> in Temp Row Callback Row Id=''60''.] s-mod=[timestamp must not be <?> in Temp Row Callback Row Id=''60''.][timestamp must not be <?> in Temp Row Callback Row Id=''60''.] c-mod=[timestamp must not be <?> in Temp Row Callback Row Id=''60''.][timestamp must not be <?> in Temp Row Callback Row Id=''60''.] | x-ren=[timestamp must not be <?> in Temp Row Callback Row Id=''61''.][timestamp must not be <?> in Temp Row Callback Row Id=''61''.] s-ren=[timestamp must not be <?> in Temp Row Callback Row Id=''61''.][timestamp must not be <?> in Temp Row Callback Row Id=''61''.] c-ren=[timestamp must not be <?> in Temp Row Callback Row Id=''61''.][timestamp must not be <?> in Temp Row Callback Row Id=''61''.] |');
    end;
}
