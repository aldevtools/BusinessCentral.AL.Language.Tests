// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
// Scope: in-scope
// Fixtures used: Assert; own tables 76856 and 76857, subscriber codeunit 76857 and log codeunit 76858.
//
// Which events and triggers run before a Modify or Delete raises because the row changed or is gone.
//   "BHE Watched": table triggers, table event subscribers and database triggers, so ModifyAll runs row by row.
//   "BHE Trigger Only": table triggers only, so ModifyAll (RunTrigger false) is one statement. That value holds only
//   without Microsoft's Tests-TestLibraries and Data Archive installed (see BulkWriteByRow.al).
// Observed on BC on Linux 28.5 with no other app installed.
// BC versions: 27, 28, 29

table 76856 "BHE Watched"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Text[20]) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "BHE Log";
    begin
        Log.Add('Trg');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "BHE Log";
    begin
        Log.Add('Trg');
    end;
}

table 76857 "BHE Trigger Only"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Text[20]) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "BHE Log";
    begin
        Log.Add('Trg');
    end;
}

codeunit 76857 "BHE Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean)
    begin
        if TableId <> Database::"BHE Watched" then
            exit;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure DatabaseModify(RecRef: RecordRef)
    var
        Log: Codeunit "BHE Log";
    begin
        if RecRef.Number = Database::"BHE Watched" then
            Log.Add('Db');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure DatabaseDelete(RecRef: RecordRef)
    var
        Log: Codeunit "BHE Log";
    begin
        if RecRef.Number = Database::"BHE Watched" then
            Log.Add('Db');
    end;

    [EventSubscriber(ObjectType::Table, Database::"BHE Watched", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify()
    var
        Log: Codeunit "BHE Log";
    begin
        Log.Add('Bef');
    end;

    [EventSubscriber(ObjectType::Table, Database::"BHE Watched", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete()
    var
        Log: Codeunit "BHE Log";
    begin
        Log.Add('Bef');
    end;

    [EventSubscriber(ObjectType::Table, Database::"BHE Watched", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify()
    var
        Log: Codeunit "BHE Log";
    begin
        Log.Add('Aft');
    end;
}

codeunit 76858 "BHE Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ',';
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

codeunit 76859 "Test Bulk Write Held Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "BHE Log";
        SorryTxt: Label 'Sorry, we just updated this page. Reopen it, and try again.', Locked = true;
        StaleTxt: Label 'The changes to the BHE Watched record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.', Locked = true;
        NotExistTxt: Label 'does not exist', Locked = true;

    local procedure Seed(var Held: Record "BHE Watched")
    var
        Rec: Record "BHE Watched";
    begin
        Rec.DeleteAll();
        Commit();
        Rec.Id := 'a';
        Rec.Qty := 5;
        Rec.Insert();
        Commit();
        Held.Get('a');
    end;

    local procedure ModifyAllOther()
    var
        Other: Record "BHE Watched";
    begin
        Other.SetRange(Id, 'a');
        Other.ModifyAll(Qty, 7);
    end;

    local procedure ModifyOtherAndCommit()
    var
        Other: Record "BHE Watched";
    begin
        Other.Get('a');
        Other.Qty := 8;
        Other.Modify();
        Commit();
    end;

    local procedure ModifyHeld(var Held: Record "BHE Watched"; RunTrigger: Boolean)
    begin
        Held.Qty := 9;
        Held.Modify(RunTrigger);
    end;

    [Test]
    procedure StaleModifyRunTrigger_EventsThenRaises()
    var
        Held: Record "BHE Watched";
    begin
        Seed(Held);
        ModifyAllOther();
        Log.Clear();
        asserterror ModifyHeld(Held, true);
        Assert.ExpectedError(StaleTxt);
        Assert.AreEqual('Bef,Trg,Db,', Log.Get(), 'events');
    end;

    [Test]
    procedure StaleDeleteRunTrigger_EventsThenRaises()
    var
        Held: Record "BHE Watched";
    begin
        Seed(Held);
        ModifyAllOther();
        Log.Clear();
        asserterror Held.Delete(true);
        Assert.ExpectedError(StaleTxt);
        Assert.AreEqual('Bef,Trg,Db,', Log.Get(), 'events');
    end;

    [Test]
    procedure OtherWriteModify_EventsThenRaises()
    var
        Held: Record "BHE Watched";
    begin
        Seed(Held);
        ModifyOtherAndCommit();
        Log.Clear();
        asserterror ModifyHeld(Held, false);
        Assert.ExpectedError(StaleTxt);
        Assert.AreEqual('Bef,Db,', Log.Get(), 'events');
    end;

    [Test]
    procedure OtherWriteDelete_EventsThenRaises()
    var
        Held: Record "BHE Watched";
    begin
        Seed(Held);
        ModifyOtherAndCommit();
        Log.Clear();
        asserterror Held.Delete();
        Assert.ExpectedError(StaleTxt);
        Assert.AreEqual('Bef,Db,', Log.Get(), 'events');
    end;

    [Test]
    procedure RowGoneModify_EventsThenRaises()
    var
        Held: Record "BHE Watched";
        Other: Record "BHE Watched";
    begin
        Seed(Held);
        Other.SetRange(Id, 'a');
        Other.DeleteAll();
        Log.Clear();
        asserterror ModifyHeld(Held, false);
        Assert.ExpectedError(NotExistTxt);
        Assert.AreEqual('Bef,Db,', Log.Get(), 'events');
    end;

    [Test]
    procedure HeldModify_EventsWithAfter()
    var
        Held: Record "BHE Watched";
    begin
        Seed(Held);
        Held.Qty := 6;
        Held.Modify();
        ModifyAllOther();
        Log.Clear();
        ModifyHeld(Held, false);
        Assert.AreEqual('Bef,Db,Aft,', Log.Get(), 'events');
    end;

    [Test]
    procedure TriggerOnlyTable_TriggerThenSorry()
    var
        Held: Record "BHE Trigger Only";
        Other: Record "BHE Trigger Only";
    begin
        Other.DeleteAll();
        Commit();
        Other.Id := 'a';
        Other.Qty := 5;
        Other.Insert();
        Commit();
        Held.Get('a');
        Other.SetRange(Id, 'a');
        Other.ModifyAll(Qty, 7);
        Log.Clear();
        Held.Qty := 9;
        asserterror Held.Modify(true);
        Assert.ExpectedError(SorryTxt);
        Assert.AreEqual('Trg,', Log.Get(), 'events');
    end;
}
