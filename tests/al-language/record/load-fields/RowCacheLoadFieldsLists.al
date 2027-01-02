// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-arefieldsloaded-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96488..96492 (RCL Item, RCL Entry, RCL Item Ext, RCL StdText Ext,
//   RCL Row Cache Tests); Base Application table "Standard Text" (extended by 96491).
// Probe (al-runner issue 10301, review round 3 of al-runner pull request 10289): ByValueOwnTableViewFacts.al
//   LoadFields_GetAfterEarlierFullGet measures one list: a full Get of a row through one variable, then SetLoadFields(Amount)
//   and Get of the same row through a fresh variable, AreFieldsLoaded(Kind) and (Amount) Yes. This file measures the other
//   SetLoadFields lists of that shape, one per test: the primary key field, a Blob, a Media, a MediaSet, a field of a table
//   extension of the same app, a FlowField, a FlowFilter, two fields of the table, a field with SystemId, system fields
//   alone, and lists that mix them. Each test reads AreFieldsLoaded of every field class: the key field, a Normal field, a
//   Blob, a Media, a MediaSet, a FlowField, a FlowFilter and the table extension field. The "Other_" tests do the same on a
//   table of another app (Base Application "Standard Text") extended by this app: its key field, a Normal field and the
//   extension field.
//   Measured on local BC 27.5, 28.5 and 29.0 service tiers (Linux, W1) on 2026-12-04 with a standalone app holding these
//   objects: every field reads loaded in every test, on every version.
//   SetTable_* (review round 5 of al-runner pull request 10289): whose SetLoadFields list a Record has after
//   RecordRef.GetTable, a change of the RecordRef's list (untouched, SetLoadFields(0), SetLoadFields(2)) and
//   RecordRef.SetTable, read by a later Get with and without an earlier full Get of the row through another variable; and
//   a RecordRef opened on the table (no list, or SetLoadFields(7)) set into a Record with its own list. Measured the same
//   way on 2026-12-04 on 27.5, 28.5 and 29.0, the same readings on each: the Record takes the RecordRef's list (none
//   included); after the earlier full Get every field reads loaded.
// BC versions: 27.5, 28.5, 29.0

table 96488 "RCL Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Kind; Integer) { }
        field(3; Amount; Decimal) { }
        field(4; Pic; Blob) { }
        field(5; Img; Media) { }
        field(6; Imgs; MediaSet) { }
        field(7; Net; Decimal) { FieldClass = FlowField; CalcFormula = sum("RCL Entry".Amount where("Item No." = field("No."))); }
        field(8; DF; Date) { FieldClass = FlowFilter; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 96489 "RCL Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Item No."; Code[10]) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

tableextension 96490 "RCL Item Ext" extends "RCL Item"
{
    fields { field(96490; ExtF; Text[30]) { DataClassification = SystemMetadata; } }
}

tableextension 96491 "RCL StdText Ext" extends "Standard Text"
{
    fields { field(96491; StdExt; Text[30]) { DataClassification = SystemMetadata; } }
}

codeunit 96492 "RCL Row Cache Tests"
{
    Subtype = Test;

    local procedure Seed(No: Code[10])
    var
        Item: Record "RCL Item";
    begin
        Item.Init();
        Item."No." := No;
        Item.Kind := 1;
        Item.Amount := 5;
        Item.ExtF := 'E';
        Item.Insert();
    end;

    local procedure Loaded(var Item: Record "RCL Item"): Text
    begin
        exit(StrSubstNo('No=%1 Kind=%2 Amount=%3 Pic=%4 Img=%5 Imgs=%6 Net=%7 DF=%8 ExtF=%9',
            Item.AreFieldsLoaded("No."), Item.AreFieldsLoaded(Kind), Item.AreFieldsLoaded(Amount), Item.AreFieldsLoaded(Pic),
            Item.AreFieldsLoaded(Img), Item.AreFieldsLoaded(Imgs), Item.AreFieldsLoaded(Net), Item.AreFieldsLoaded(DF),
            Item.AreFieldsLoaded(ExtF)));
    end;

    local procedure SeedStd(No: Code[20])
    var
        Std: Record "Standard Text";
    begin
        Std.Init();
        Std.Code := No;
        Std.Description := 'D';
        Std.StdExt := 'E';
        Std.Insert();
    end;

    local procedure LoadedStd(var Std: Record "Standard Text"): Text
    begin
        exit(StrSubstNo('Code=%1 Description=%2 StdExt=%3', Std.AreFieldsLoaded(Code), Std.AreFieldsLoaded(Description), Std.AreFieldsLoaded(StdExt)));
    end;

    [Test]
    procedure List_Amount()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL0');
        Full.Get('RCL0');
        Item.SetLoadFields(Amount);
        Item.Get('RCL0');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyFieldOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL1');
        Full.Get('RCL1');
        Item.SetLoadFields("No.");
        Item.Get('RCL1');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_BlobOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL2');
        Full.Get('RCL2');
        Item.SetLoadFields(Pic);
        Item.Get('RCL2');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_MediaOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL3');
        Full.Get('RCL3');
        Item.SetLoadFields(Img);
        Item.Get('RCL3');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_MediaSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL4');
        Full.Get('RCL4');
        Item.SetLoadFields(Imgs);
        Item.Get('RCL4');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_ExtFieldOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL5');
        Full.Get('RCL5');
        Item.SetLoadFields(ExtF);
        Item.Get('RCL5');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_FlowFieldOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL6');
        Full.Get('RCL6');
        Item.SetLoadFields(Net);
        Item.Get('RCL6');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_FlowFilterOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL7');
        Full.Get('RCL7');
        Item.SetLoadFields(DF);
        Item.Get('RCL7');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_AmountAndExtField()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL8');
        Full.Get('RCL8');
        Item.SetLoadFields(Amount, ExtF);
        Item.Get('RCL8');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_TwoOwnFields()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL9');
        Full.Get('RCL9');
        Item.SetLoadFields(Amount, Kind);
        Item.Get('RCL9');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_OwnFieldAndSystemId()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL10');
        Full.Get('RCL10');
        Item.SetLoadFields(Amount, SystemId);
        Item.Get('RCL10');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_SystemIdAndCreatedAt()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL11');
        Full.Get('RCL11');
        Item.SetLoadFields(SystemId, SystemCreatedAt);
        Item.Get('RCL11');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_SystemCreatedAtOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL12');
        Full.Get('RCL12');
        Item.SetLoadFields(SystemCreatedAt);
        Item.Get('RCL12');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_SystemModifiedByOnly()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL13');
        Full.Get('RCL13');
        Item.SetLoadFields(SystemModifiedBy);
        Item.Get('RCL13');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyFieldAndBlob()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL14');
        Full.Get('RCL14');
        Item.SetLoadFields("No.", Pic);
        Item.Get('RCL14');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure List_FlowFieldAndExtField()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
    begin
        Seed('RCL15');
        Full.Get('RCL15');
        Item.SetLoadFields(Net, ExtF);
        Item.Get('RCL15');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Other_Description()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "Standard Text";
        Std: Record "Standard Text";
    begin
        SeedStd('RCLS0');
        Full.Get('RCLS0');
        Std.SetLoadFields(Description);
        Std.Get('RCLS0');
        Observer.Observe('loaded', LoadedStd(Std));
        Observer.Expect('loaded', 'Code=Yes Description=Yes StdExt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Other_ExtField()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "Standard Text";
        Std: Record "Standard Text";
    begin
        SeedStd('RCLS1');
        Full.Get('RCLS1');
        Std.SetLoadFields(StdExt);
        Std.Get('RCLS1');
        Observer.Observe('loaded', LoadedStd(Std));
        Observer.Expect('loaded', 'Code=Yes Description=Yes StdExt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Other_KeyField()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "Standard Text";
        Std: Record "Standard Text";
    begin
        SeedStd('RCLS2');
        Full.Get('RCLS2');
        Std.SetLoadFields(Code);
        Std.Get('RCLS2');
        Observer.Observe('loaded', LoadedStd(Std));
        Observer.Expect('loaded', 'Code=Yes Description=Yes StdExt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_AfterFullGet_ItemNet_RecRefUntouched()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS1');
        Full.Get('RCS1');
        Item.SetLoadFields(Net);
        RecRef.GetTable(Item);
        RecRef.SetTable(Item);
        Item.Get('RCS1');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_AfterFullGet_ItemNet_RecRefClear()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS2');
        Full.Get('RCS2');
        Item.SetLoadFields(Net);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(0);
        RecRef.SetTable(Item);
        Item.Get('RCS2');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_AfterFullGet_ItemNet_RecRefKind()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS3');
        Full.Get('RCS3');
        Item.SetLoadFields(Net);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(2);
        RecRef.SetTable(Item);
        Item.Get('RCS3');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_AfterFullGet_ItemAmount_RecRefUntouched()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS4');
        Full.Get('RCS4');
        Item.SetLoadFields(Amount);
        RecRef.GetTable(Item);
        RecRef.SetTable(Item);
        Item.Get('RCS4');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_AfterFullGet_ItemAmount_RecRefClear()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS5');
        Full.Get('RCS5');
        Item.SetLoadFields(Amount);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(0);
        RecRef.SetTable(Item);
        Item.Get('RCS5');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_AfterFullGet_ItemAmount_RecRefKind()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS6');
        Full.Get('RCS6');
        Item.SetLoadFields(Amount);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(2);
        RecRef.SetTable(Item);
        Item.Get('RCS6');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_AfterFullGet_ItemNone_RecRefKind()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS7');
        Full.Get('RCS7');
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(2);
        RecRef.SetTable(Item);
        Item.Get('RCS7');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemNet_RecRefUntouched()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS8');
        Item.SetLoadFields(Net);
        RecRef.GetTable(Item);
        RecRef.SetTable(Item);
        Item.Get('RCS8');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=No Amount=No Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemNet_RecRefClear()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS9');
        Item.SetLoadFields(Net);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(0);
        RecRef.SetTable(Item);
        Item.Get('RCS9');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=No Amount=No Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemNet_RecRefKind()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS10');
        Item.SetLoadFields(Net);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(2);
        RecRef.SetTable(Item);
        Item.Get('RCS10');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=No Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemAmount_RecRefUntouched()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS11');
        Item.SetLoadFields(Amount);
        RecRef.GetTable(Item);
        RecRef.SetTable(Item);
        Item.Get('RCS11');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=No Amount=Yes Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemAmount_RecRefClear()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS12');
        Item.SetLoadFields(Amount);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(0);
        RecRef.SetTable(Item);
        Item.Get('RCS12');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=No Amount=No Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemAmount_RecRefKind()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS13');
        Item.SetLoadFields(Amount);
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(2);
        RecRef.SetTable(Item);
        Item.Get('RCS13');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=No Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemNone_RecRefKind()
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "RCL Item";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS14');
        RecRef.GetTable(Item);
        RecRef.SetLoadFields(2);
        RecRef.SetTable(Item);
        Item.Get('RCS14');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=No Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemAmount_RecRefOpenedNoList()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS15');
        Item.SetLoadFields(Amount);
        RecRef.Open(Database::"RCL Item");
        RecRef.SetTable(Item);
        Item.Get('RCS15');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=Yes Amount=Yes Pic=Yes Img=Yes Imgs=Yes Net=Yes DF=Yes ExtF=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_NoFullGet_ItemAmount_RecRefOpenedNet()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "RCL Item";
        RecRef: RecordRef;
    begin
        Seed('RCS16');
        Item.SetLoadFields(Amount);
        RecRef.Open(Database::"RCL Item");
        RecRef.SetLoadFields(7);
        RecRef.SetTable(Item);
        Item.Get('RCS16');
        Observer.Observe('loaded', Loaded(Item));
        Observer.Expect('loaded', 'No=Yes Kind=No Amount=No Pic=Yes Img=No Imgs=No Net=Yes DF=Yes ExtF=No');
        Observer.Verify();
    end;
}
