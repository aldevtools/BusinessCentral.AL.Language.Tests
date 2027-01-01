// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-data-type
// Scope: in-scope
// When Media and MediaSet items leave Tenant Media during Delete, DeleteAll and Modify.
// Every literal asserted below was measured on a BC 28.5 service tier; other BC versions are checked by the corpus CI matrix.
//
// Notation of the logged strings:
//   be / ae     table event subscriber OnBeforeDeleteEvent / OnAfterDeleteEvent
//   xb / xo / xa table extension OnBeforeDelete / OnDelete / OnAfterDelete
//   od          table OnDelete
//   gd / gae    database trigger OnDatabaseDelete / OnAfterDeleteEvent
//   bm / am     OnBeforeModifyEvent / OnAfterModifyEvent
//   [MS.. state] one digit per noted media and per noted set item: does the Tenant Media row exist; then
//               HasValue, ExportStream, MediaId not null, set Count, set MediaId not null, Tenant Media row of set item 1

table 94353 "LT MDD Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.At('od', Rec);
    end;
}

tableextension 94341 "LT MDD Row Ext" extends "LT MDD Row"
{
    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.At('xb', Rec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.At('xo', Rec);
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.At('xa', Rec);
    end;
}

table 94354 "LT MDD Blob"
{
    TableType = Temporary;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 94358 "LT MDD Card"
{
    PageType = Card;
    SourceTable = "LT MDD Row";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
        }
    }
}

codeunit 94356 "LT MDD Log"
{
    SingleInstance = true;

    var
        Media: array[4] of Guid;
        Items: array[4] of Guid;
        N: Integer;
        Text: TextBuilder;
        Mode: Code[20];

    procedure Reset(NewMode: Code[20])
    begin
        Clear(Media);
        Clear(Items);
        N := 0;
        Text.Clear();
        Mode := NewMode;
    end;

    procedure Note(MediaId: Guid; ItemId: Guid)
    begin
        N += 1;
        Media[N] := MediaId;
        Items[N] := ItemId;
    end;

    procedure Get(): Text
    begin
        exit(Text.ToText().TrimEnd());
    end;

    procedure Add(Value: Text)
    begin
        Text.Append(Value);
    end;

    procedure Rows(): Text
    var
        TenantMedia: Record "Tenant Media";
        Result: Text;
        I: Integer;
    begin
        for I := 1 to N do begin
            if TenantMedia.Get(Media[I]) then Result += '1' else Result += '0';
            if TenantMedia.Get(Items[I]) then Result += '1' else Result += '0';
        end;
        exit(Result);
    end;

    procedure State(var Row: Record "LT MDD Row"): Text
    var
        TenantMedia: Record "Tenant Media";
        Temp: Record "LT MDD Blob";
        OutS: OutStream;
        Result: Text;
        Has: Boolean;
    begin
        Has := Row.Content.HasValue();
        Result := B(Has);
        Temp.Data.CreateOutStream(OutS);
        if Has then
            Result += B(Row.Content.ExportStream(OutS))
        else
            Result += '-';
        Result += B(not IsNullGuid(Row.Content.MediaId()));
        Result += ',' + Format(Row.Pics.Count()) + B(not IsNullGuid(Row.Pics.MediaId()));
        if Row.Pics.Count() > 0 then
            Result += B(TenantMedia.Get(Row.Pics.Item(1)))
        else
            Result += '-';
        exit(Result);
    end;

    local procedure B(Value: Boolean): Text
    begin
        if Value then
            exit('1');
        exit('0');
    end;

    procedure At(Point: Text; var Row: Record "LT MDD Row")
    begin
        Add(Point + Format(Row."No.") + '[' + Rows() + ' ' + State(Row) + '] ');
    end;

    local procedure AfterDeleteEvent(var Row: Record "LT MDD Row")
    var
        Other: Record "LT MDD Row";
        Copy: Record "LT MDD Row";
    begin
        At('ae', Row);
        case Mode of
            'ERR':
                Error('stop');
            'ERR2':
                if Row."No." = 2 then
                    Error('stop');
            'COMMITERR':
                begin
                    Commit();
                    Error('stop');
                end;
            'DELOTHER':
                if Row."No." = 1 then begin
                    Mode := '';
                    Other.Get(2);
                    Other.Delete(true);
                    At('back', Row);
                end;
            'COPY':
                begin
                    Copy := Row;
                    Copy."No." := 3;
                    Copy.Insert();
                    At('copied', Row);
                end;
            'REINSERT':
                begin
                    Copy := Row;
                    Copy.Insert();
                    At('reins', Row);
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MDD Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "LT MDD Row")
    begin
        At('be', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MDD Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "LT MDD Row")
    begin
        AfterDeleteEvent(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MDD Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "LT MDD Row"; var xRec: Record "LT MDD Row")
    begin
        if Mode = 'MODIFY' then
            Add('bm[' + Rows() + ' x' + State(xRec) + '] ');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MDD Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "LT MDD Row"; var xRec: Record "LT MDD Row")
    begin
        if Mode = 'MODIFY' then
            Add('am[' + Rows() + ' x' + State(xRec) + '] ');
    end;
}

table 94345 "LT MDD Global"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 94346 "LT MDD Global Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT MDD Global" then
            OnDatabaseDelete := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure Deleted(RecRef: RecordRef)
    var
        Row: Record "LT MDD Global";
        Log: Codeunit "LT MDD Log";
    begin
        if RecRef.Number() <> Database::"LT MDD Global" then
            exit;
        RecRef.SetTable(Row);
        Log.Add('gd[' + Log.Rows() + ' ' + Format(Row.Content.HasValue()) + '] ');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MDD Global", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "LT MDD Global")
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.Add('gae[' + Log.Rows() + ' ' + Format(Rec.Content.HasValue()) + '] ');
    end;
}

table 94347 "LT MDD Only"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94348 "LT MDD Set Only"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Pics; MediaSet) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94349 "LT MDD Ext Only"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pics; MediaSet) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

tableextension 94350 "LT MDD Ext Only Ext" extends "LT MDD Ext Only"
{
    trigger OnAfterDelete()
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.Add('xa' + Format(Rec."No.") + '[' + Log.Rows() + '] ');
    end;
}

codeunit 94351 "LT MDD Sub 2"
{
    [EventSubscriber(ObjectType::Table, Database::"LT MDD Only", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterOnly(var Rec: Record "LT MDD Only")
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.Add('ae' + Format(Rec."No.") + '[' + Log.Rows() + ' ' + Format(Rec.Content.HasValue()) + '] ');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MDD Set Only", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterSet(var Rec: Record "LT MDD Set Only")
    var
        Log: Codeunit "LT MDD Log";
    begin
        Log.Add('ae' + Format(Rec."No.") + '[' + Log.Rows() + ' ' + Format(Rec.Pics.Count()) + '] ');
    end;
}

codeunit 94352 "LT MDD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT MDD Log";

    local procedure Stream(var InS: InStream; var Temp: Record "LT MDD Blob" temporary; Value: Text)
    var
        OutS: OutStream;
    begin
        Temp.Data.CreateOutStream(OutS);
        OutS.WriteText(Value);
        Temp.Data.CreateInStream(InS);
    end;

    local procedure Import(var Row: Record "LT MDD Row"; No: Integer)
    var
        Temp: Record "LT MDD Blob";
        InS: InStream;
    begin
        Row.Init();
        Row."No." := No;
        Stream(InS, Temp, 'hello' + Format(No));
        Row.Content.ImportStream(InS, 'a.txt');
        Temp.Data.CreateInStream(InS);
        Row.Pics.ImportStream(InS, 'p');
        Row.Insert();
        Log.Note(Row.Content.MediaId(), Row.Pics.Item(1));
    end;

    local procedure Init(var Row: Record "LT MDD Row"; Rows: Integer; Mode: Code[20])
    var
        New: Record "LT MDD Row";
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset(Mode);
        for I := 1 to Rows do begin
            Clear(New);
            Import(New, I);
        end;
        Row.Get(1);
    end;

    local procedure Finish(var Row: Record "LT MDD Row")
    var
        Again: Record "LT MDD Row";
        I: Integer;
    begin
        Log.Add('end[' + Log.Rows() + '] var[' + Log.State(Row) + '] ');
        for I := 1 to 3 do
            if Again.Get(I) then
                Log.Add('row' + Format(I) + '[' + Log.State(Again) + '] ');
    end;

    [Test]
    procedure C01_DeleteTrue()
    var
        Row: Record "LT MDD Row";
        Other: Record "LT MDD Row";
    begin
        Init(Row, 1, '');
        Other.Get(1);
        Row.Delete(true);
        Log.Add('copy[' + Log.State(Other) + '] ');
        Finish(Row);
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] copy[0-1,01-] end[00] var[0-1,01-]', Log.Get(), 'C01_DeleteTrue');
    end;

    [Test]
    procedure C02_DeleteFalse()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 1, '');
        Row.Delete(false);
        Finish(Row);
        Assert.AreEqual('be1[11 111,111] ae1[11 111,111] end[00] var[0-1,01-]', Log.Get(), 'C02_DeleteFalse');
    end;

    [Test]
    procedure C03_DeleteAllTrue()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 2, '');
        Row.DeleteAll(true);
        Finish(Row);
        Assert.AreEqual('be1[1111 111,111] xb1[1111 111,111] od1[1111 111,111] xo1[1111 111,111] xa1[1111 111,111] ae1[1111 111,111] be2[1111 111,111] xb2[1111 111,111] od2[1111 111,111] xo2[1111 111,111] xa2[1111 111,111] ae2[1111 111,111] end[0001] var[0-1,01-]', Log.Get(), 'C03_DeleteAllTrue');
    end;

    [Test]
    procedure C04_DeleteAllFalse()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 2, '');
        Row.DeleteAll(false);
        Finish(Row);
        Assert.AreEqual('be1[1111 111,111] ae1[1111 111,111] be2[1111 111,111] ae2[1111 111,111] end[0001] var[0-1,01-]', Log.Get(), 'C04_DeleteAllFalse');
    end;

    [Test]
    procedure C05_RecordRef()
    var
        Row: Record "LT MDD Row";
        Ref: RecordRef;
    begin
        Init(Row, 1, '');
        Ref.GetTable(Row);
        Ref.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] end[00] var[0-1,01-]', Log.Get(), 'C05_RecordRef');
    end;

    [Test]
    procedure C06_PageAction()
    var
        Row: Record "LT MDD Row";
        Temp: Record "LT MDD Blob";
        Card: TestPage "LT MDD Card";
        InS: InStream;
    begin
        Log.Reset('');
        Row.DeleteAll();
        Log.Reset('');
        Row."No." := 1;
        Stream(InS, Temp, 'page');
        Row.Content.ImportStream(InS, 'a.txt');
        Stream(InS, Temp, 'pageset');
        Row.Pics.ImportStream(InS, 'p');
        Row.Insert();
        Log.Note(Row.Content.MediaId(), Row.Pics.Item(1));
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Del.Invoke();
        Log.Add('end[' + Log.Rows() + '] var[' + Log.State(Row) + ']');
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] end[00] var[0-1,01-]', Log.Get(), 'C06_PageAction');
    end;

    [Test]
    procedure C07_SharedMedia()
    var
        Row: Record "LT MDD Row";
        Second: Record "LT MDD Row";
    begin
        Init(Row, 2, '');
        Second.Get(2);
        Second.Content := Row.Content;
        Second.Modify();
        Row.Delete(true);
        Log.Add('first[' + Log.Rows() + '] ');
        Second.Get(2);
        Second.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[1101 111,111] xb1[1101 111,111] od1[1101 111,111] xo1[1101 111,111] xa1[1101 111,111] ae1[1101 111,111] first[1001] be2[1001 111,111] xb2[1001 111,111] od2[1001 111,111] xo2[1001 111,111] xa2[1001 111,111] ae2[1001 111,111] end[0000] var[0-1,01-]', Log.Get(), 'C07_SharedMedia');
    end;

    [Test]
    procedure C08_SharedSet()
    var
        Row: Record "LT MDD Row";
        Second: Record "LT MDD Row";
    begin
        Init(Row, 2, '');
        Second.Get(2);
        Second.Pics := Row.Pics;
        Second.Modify();
        Row.Delete(true);
        Log.Add('first[' + Log.Rows() + '] ');
        Second.Get(2);
        Second.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[1110 111,111] xb1[1110 111,111] od1[1110 111,111] xo1[1110 111,111] xa1[1110 111,111] ae1[1110 111,111] first[0110] be2[0110 111,111] xb2[0110 111,111] od2[0110 111,111] xo2[0110 111,111] xa2[0110 111,111] ae2[0110 111,111] end[0000] var[0-1,01-]', Log.Get(), 'C08_SharedSet');
    end;

    [Test]
    procedure C09_AfterDeletesOther()
    var
        Row: Record "LT MDD Row";
        Second: Record "LT MDD Row";
    begin
        Init(Row, 2, 'DELOTHER');
        Second.Get(2);
        Second.Content := Row.Content;
        Second.Modify();
        Row.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[1101 111,111] xb1[1101 111,111] od1[1101 111,111] xo1[1101 111,111] xa1[1101 111,111] ae1[1101 111,111] be2[1101 111,111] xb2[1101 111,111] od2[1101 111,111] xo2[1101 111,111] xa2[1101 111,111] ae2[1101 111,111] back1[0100 0-1,111] end[0000] var[0-1,01-]', Log.Get(), 'C09_AfterDeletesOther');
    end;

    [Test]
    procedure C10_AfterInsertsCopy()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 1, 'COPY');
        Row.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] copied1[11 111,111] end[11] var[111,111] row3[111,111]', Log.Get(), 'C10_AfterInsertsCopy');
    end;

    [Test]
    procedure C11_AfterReinserts()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 1, 'REINSERT');
        Row.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] reins1[11 111,111] end[11] var[111,111] row1[111,111]', Log.Get(), 'C11_AfterReinserts');
    end;

    [Test]
    procedure C12_ErrorAfter()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 1, 'ERR');
        Commit();
        asserterror Row.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] end[11] var[111,111] row1[111,111]', Log.Get(), 'C12_ErrorAfter');
    end;

    [Test]
    procedure C13_ErrorAfterDeleteAll()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 2, 'ERR2');
        Commit();
        asserterror Row.DeleteAll(true);
        Finish(Row);
        Assert.AreEqual('be1[1111 111,111] xb1[1111 111,111] od1[1111 111,111] xo1[1111 111,111] xa1[1111 111,111] ae1[1111 111,111] be2[1111 111,111] xb2[1111 111,111] od2[1111 111,111] xo2[1111 111,111] xa2[1111 111,111] ae2[1111 111,111] end[1111] var[111,111] row1[111,111] row2[111,111]', Log.Get(), 'C13_ErrorAfterDeleteAll');
    end;

    [Test]
    procedure C14_CommitThenError()
    var
        Row: Record "LT MDD Row";
    begin
        Init(Row, 1, 'COMMITERR');
        Commit();
        asserterror Row.Delete(true);
        Finish(Row);
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] end[11] var[111,111]', Log.Get(), 'C14_CommitThenError');
    end;

    [Test]
    procedure C15_Temporary()
    var
        Real: Record "LT MDD Row";
        Row: Record "LT MDD Row" temporary;
    begin
        Init(Real, 1, '');
        Row := Real;
        Row.Insert();
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Log.State(Row) + '] ');
        Assert.AreEqual('be1[11 111,111] xb1[11 111,111] od1[11 111,111] xo1[11 111,111] xa1[11 111,111] ae1[11 111,111] end[11] var[111,111]', Log.Get(), 'C15_Temporary');
    end;

    [Test]
    procedure C16_DatabaseTrigger()
    var
        Row: Record "LT MDD Global";
        Temp: Record "LT MDD Blob";
        InS: InStream;
        None: Guid;
    begin
        Row.DeleteAll();
        Log.Reset('');
        Row."No." := 1;
        Stream(InS, Temp, 'hello');
        Row.Content.ImportStream(InS, 'a.txt');
        Row.Insert();
        Log.Note(Row.Content.MediaId(), None);
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] ' + Format(Row.Content.HasValue()));
        Assert.AreEqual('gd[10 Yes] gae[10 Yes] end[00] No', Log.Get(), 'C16_DatabaseTrigger');
    end;

    [Test]
    procedure C17_ModifyReplaces()
    var
        Row: Record "LT MDD Row";
        Temp: Record "LT MDD Blob";
        InS: InStream;
    begin
        Init(Row, 1, '');
        Stream(InS, Temp, 'other');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.Reset('MODIFY');
        NoteStored();
        Row.Modify(true);
        Finish(Row);
        Assert.AreEqual('bm[11 x111,111] am[11 x111,111] end[01] var[111,111] row1[111,111]', Log.Get(), 'C17_ModifyReplaces');
    end;

    [Test]
    procedure C18_ModifyReplacesNoTrigger()
    var
        Row: Record "LT MDD Row";
        Temp: Record "LT MDD Blob";
        InS: InStream;
    begin
        Init(Row, 1, '');
        Stream(InS, Temp, 'other');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.Reset('MODIFY');
        NoteStored();
        Row.Modify(false);
        Finish(Row);
        Assert.AreEqual('bm[11 x111,111] am[11 x111,111] end[01] var[111,111] row1[111,111]', Log.Get(), 'C18_ModifyReplacesNoTrigger');
    end;

    local procedure NoteStored()
    var
        Stored: Record "LT MDD Row";
    begin
        Stored.Get(1);
        Log.Note(Stored.Content.MediaId(), Stored.Pics.Item(1));
    end;

    [Test]
    procedure C19_AfterErrorNoCommitRecordRef()
    var
        Row: Record "LT MDD Row";
        Ref: RecordRef;
    begin
        Init(Row, 2, 'ERR');
        Commit();
        Ref.GetTable(Row);
        asserterror Ref.Delete(false);
        Finish(Row);
        Assert.AreEqual('be1[1111 111,111] ae1[1111 111,111] end[1111] var[111,111] row1[111,111] row2[111,111]', Log.Get(), 'C19_AfterErrorNoCommitRecordRef');
    end;

    local procedure OnlyRows(DeleteTriggers: Boolean; Cell: Text)
    var
        Row: Record "LT MDD Only";
        Temp: Record "LT MDD Blob";
        InS: InStream;
        None: Guid;
        I: Integer;
    begin
        Log.Reset('');
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Stream(InS, Temp, 'only' + Format(I));
            Row.Content.ImportStream(InS, 'a.txt');
            Row.Insert();
            Log.Note(Row.Content.MediaId(), None);
        end;
        Row.DeleteAll(DeleteTriggers);
        Log.Add('end[' + Log.Rows() + ']');
        Assert.AreEqual('ae1[1010 Yes] ae2[1010 Yes] end[0000]', Log.Get(), Cell);
    end;

    [Test]
    procedure R1_MediaOnlyTrue()
    begin
        OnlyRows(true, 'R1_MediaOnlyTrue');
    end;

    [Test]
    procedure R1_MediaOnlyFalse()
    begin
        OnlyRows(false, 'R1_MediaOnlyFalse');
    end;

    [Test]
    procedure R2_SetOnly()
    var
        Row: Record "LT MDD Set Only";
        Temp: Record "LT MDD Blob";
        InS: InStream;
        None: Guid;
        I: Integer;
    begin
        Log.Reset('');
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Stream(InS, Temp, 'set' + Format(I));
            Row.Pics.ImportStream(InS, 'p');
            Row.Insert();
            Log.Note(None, Row.Pics.Item(1));
        end;
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + ']');
        Assert.AreEqual('ae1[0101 1] ae2[0101 1] end[0001]', Log.Get(), 'R2_SetOnly');
    end;

    [Test]
    procedure R3_ExtOnlyNoEvents()
    var
        Row: Record "LT MDD Ext Only";
        Temp: Record "LT MDD Blob";
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Stream(InS, Temp, 'ext' + Format(I));
            Row.Content.ImportStream(InS, 'a.txt');
            Stream(InS, Temp, 'extset' + Format(I));
            Row.Pics.ImportStream(InS, 'p');
            Row.Insert();
            Log.Note(Row.Content.MediaId(), Row.Pics.Item(1));
        end;
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] ' + Format(Row.Pics.Count()));
        Assert.AreEqual('xa1[1111] xa2[1111] end[0001] 1', Log.Get(), 'R3_ExtOnlyNoEvents');
    end;
}
