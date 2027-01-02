// Which MediaSet a DeleteAll over several rows lets go of, by the order and selection of the rows, and what
// Media.FindOrphans answers after a ModifyAll cleared the only holder of a media.
// "LT MRO ByRow" has a database delete trigger switched on, so its DeleteAll runs row by row.
table 50620 "LT MRO Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Rank; Integer) { }
        field(4; Pics; MediaSet) { }
        field(5; Tag; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByRank; Rank) { }
        key(ByTag; Tag) { }
        key(ByTwo; Grp, Rank) { }
    }
}

table 50621 "LT MRO ByRow"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Rank; Integer) { }
        field(4; Pics; MediaSet) { }
        field(5; Tag; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByRank; Rank) { }
        key(ByTag; Tag) { }
        key(ByTwo; Grp, Rank) { }
    }
}

table 50622 "LT MRO Blob"
{
    TableType = Temporary;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
}

table 50623 "LT MRO One"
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

codeunit 50624 "LT MRO Setup"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseDelete: Boolean)
    begin
        if TableId = Database::"LT MRO ByRow" then
            OnDatabaseDelete := true;
    end;
}

codeunit 50625 "LT MRO Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure PlainAll()
    begin
        Assert.AreEqual('rows=0 media=011', Plain('all'), 'no key set, no filter');
    end;

    [Test]
    procedure PlainMarked()
    begin
        Assert.AreEqual('rows=1 media=101', Plain('marked'), 'MarkedOnly');
    end;

    [Test]
    procedure PlainFilter()
    begin
        Assert.AreEqual('rows=1 media=101', Plain('filter'), 'filter on another field');
    end;

    [Test]
    procedure PlainKey()
    begin
        Assert.AreEqual('rows=0 media=110', Plain('key'), 'Integer key');
    end;

    [Test]
    procedure PlainDesc()
    begin
        Assert.AreEqual('rows=0 media=110', Plain('desc'), 'primary key descending');
    end;

    [Test]
    procedure PlainKeyDesc()
    begin
        Assert.AreEqual('rows=0 media=011', Plain('keydesc'), 'Integer key descending');
    end;

    [Test]
    procedure PlainMarkedKey()
    begin
        Assert.AreEqual('rows=1 media=110', Plain('markedkey'), 'MarkedOnly with an Integer key');
    end;

    [Test]
    procedure PlainCode()
    begin
        Assert.AreEqual('rows=0 media=110', Plain('code'), 'Code key');
    end;

    [Test]
    procedure PlainCodeDesc()
    begin
        Assert.AreEqual('rows=0 media=101', Plain('codedesc'), 'Code key descending');
    end;

    [Test]
    procedure PlainTwo()
    begin
        Assert.AreEqual('rows=0 media=011', Plain('two'), 'key of two fields');
    end;

    [Test]
    procedure PlainTwoDesc()
    begin
        Assert.AreEqual('rows=0 media=101', Plain('twodesc'), 'key of two fields descending');
    end;

    [Test]
    procedure ByRowAll()
    begin
        Assert.AreEqual('rows=0 media=011', ByRow('all'), 'no key set, no filter');
    end;

    [Test]
    procedure ByRowMarked()
    begin
        Assert.AreEqual('rows=1 media=101', ByRow('marked'), 'MarkedOnly');
    end;

    [Test]
    procedure ByRowFilter()
    begin
        Assert.AreEqual('rows=1 media=101', ByRow('filter'), 'filter on another field');
    end;

    [Test]
    procedure ByRowKey()
    begin
        Assert.AreEqual('rows=0 media=110', ByRow('key'), 'Integer key');
    end;

    [Test]
    procedure ByRowDesc()
    begin
        Assert.AreEqual('rows=0 media=110', ByRow('desc'), 'primary key descending');
    end;

    [Test]
    procedure ByRowKeyDesc()
    begin
        Assert.AreEqual('rows=0 media=011', ByRow('keydesc'), 'Integer key descending');
    end;

    [Test]
    procedure ByRowMarkedKey()
    begin
        Assert.AreEqual('rows=1 media=110', ByRow('markedkey'), 'MarkedOnly with an Integer key');
    end;

    [Test]
    procedure ByRowCode()
    begin
        Assert.AreEqual('rows=0 media=110', ByRow('code'), 'Code key');
    end;

    [Test]
    procedure ByRowCodeDesc()
    begin
        Assert.AreEqual('rows=0 media=101', ByRow('codedesc'), 'Code key descending');
    end;

    [Test]
    procedure ByRowTwo()
    begin
        Assert.AreEqual('rows=0 media=011', ByRow('two'), 'key of two fields');
    end;

    [Test]
    procedure ByRowTwoDesc()
    begin
        Assert.AreEqual('rows=0 media=101', ByRow('twodesc'), 'key of two fields descending');
    end;

    [Test]
    procedure FindOrphansAfterModifyAllClearedTheOnlyHolder()
    var
        One: Record "LT MRO One";
        Donor: Record "LT MRO One";
        Temp: Record "LT MRO Blob";
        TenantMedia: Record "Tenant Media";
        InS: InStream;
        Orphans: List of [Guid];
        Id: Guid;
    begin
        One.DeleteAll();
        One."No." := 1;
        One.Insert();
        Stream(InS, Temp, 'orphan');
        One.Content.ImportStream(InS, 'a.txt');
        One.Modify();
        Id := One.Content.MediaId();
        Commit();

        One.SetRange("No.", 1);
        One.ModifyAll(Content, Donor.Content, true);

        Orphans := Media.FindOrphans();
        Assert.IsFalse(Orphans.Contains(Id), 'the released media is no orphan');
        Assert.IsFalse(TenantMedia.Get(Id), 'the media left Tenant Media');
    end;

    local procedure Stream(var InS: InStream; var Temp: Record "LT MRO Blob"; Value: Text)
    var
        OutS: OutStream;
    begin
        Clear(Temp);
        Temp.Data.CreateOutStream(OutS);
        OutS.WriteText(Value);
        Temp.Data.CreateInStream(InS);
    end;

    // Three rows, each with a MediaSet of one item. Rank counts down, Tag is B, C, A. Row 1 has Grp 0, rows 2 and 3 Grp 1.
    local procedure Plain(Variant: Text): Text
    var
        Row: Record "LT MRO Row";
        Temp: Record "LT MRO Blob";
        TenantMedia: Record "Tenant Media";
        InS: InStream;
        Ids: array[3] of Guid;
        I: Integer;
        Result: Text;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Init();
            Row."No." := I;
            if I = 1 then
                Row.Grp := 0
            else
                Row.Grp := 1;
            Row.Rank := 4 - I;
            Row.Tag := CopyStr('BCA', I, 1);
            Stream(InS, Temp, Variant + Format(I));
            Row.Pics.ImportStream(InS, 'p');
            Row.Insert();
            Ids[I] := Row.Pics.Item(1);
        end;
        Commit();
        Row.Reset();
        case Variant of
            'marked':
                Mark(Row);
            'filter':
                Row.SetRange(Grp, 1);
            'key':
                Row.SetCurrentKey(Rank);
            'desc':
                Row.Ascending(false);
            'keydesc':
                begin
                    Row.SetCurrentKey(Rank);
                    Row.Ascending(false);
                end;
            'markedkey':
                begin
                    Mark(Row);
                    Row.SetCurrentKey(Rank);
                end;
            'code':
                Row.SetCurrentKey(Tag);
            'codedesc':
                begin
                    Row.SetCurrentKey(Tag);
                    Row.Ascending(false);
                end;
            'two':
                Row.SetCurrentKey(Grp, Rank);
            'twodesc':
                begin
                    Row.SetCurrentKey(Grp, Rank);
                    Row.Ascending(false);
                end;
        end;
        Row.DeleteAll();
        Row.Reset();
        Result := 'rows=' + Format(Row.Count()) + ' media=';
        for I := 1 to 3 do
            Result += Format(TenantMedia.Get(Ids[I]), 0, 2);
        exit(Result);
    end;

    local procedure Mark(var Row: Record "LT MRO Row")
    begin
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
    end;

    local procedure ByRow(Variant: Text): Text
    var
        Row: Record "LT MRO ByRow";
        Temp: Record "LT MRO Blob";
        TenantMedia: Record "Tenant Media";
        InS: InStream;
        Ids: array[3] of Guid;
        I: Integer;
        Result: Text;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Init();
            Row."No." := I;
            if I = 1 then
                Row.Grp := 0
            else
                Row.Grp := 1;
            Row.Rank := 4 - I;
            Row.Tag := CopyStr('BCA', I, 1);
            Stream(InS, Temp, 'b' + Variant + Format(I));
            Row.Pics.ImportStream(InS, 'p');
            Row.Insert();
            Ids[I] := Row.Pics.Item(1);
        end;
        Commit();
        Row.Reset();
        case Variant of
            'marked':
                MarkByRow(Row);
            'filter':
                Row.SetRange(Grp, 1);
            'key':
                Row.SetCurrentKey(Rank);
            'desc':
                Row.Ascending(false);
            'keydesc':
                begin
                    Row.SetCurrentKey(Rank);
                    Row.Ascending(false);
                end;
            'markedkey':
                begin
                    MarkByRow(Row);
                    Row.SetCurrentKey(Rank);
                end;
            'code':
                Row.SetCurrentKey(Tag);
            'codedesc':
                begin
                    Row.SetCurrentKey(Tag);
                    Row.Ascending(false);
                end;
            'two':
                Row.SetCurrentKey(Grp, Rank);
            'twodesc':
                begin
                    Row.SetCurrentKey(Grp, Rank);
                    Row.Ascending(false);
                end;
        end;
        Row.DeleteAll();
        Row.Reset();
        Result := 'rows=' + Format(Row.Count()) + ' media=';
        for I := 1 to 3 do
            Result += Format(TenantMedia.Get(Ids[I]), 0, 2);
        exit(Result);
    end;

    local procedure MarkByRow(var Row: Record "LT MRO ByRow")
    begin
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
    end;
}
