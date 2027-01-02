// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table, subscriber codeunit and test codeunit in this file.
// Probe (al-runner issue 7408): what xRec is in OnBeforeModifyEvent after Modify() from code on a record read with SetLoadFields, where
//   the changed field is outside the load list, and what a later subscriber sees after an earlier one called xRec.Get (the data cache is emptied first).
// Neighbours: AfModifyLoadFields.al (AreFieldsLoaded on xRec in the modify events), Y7408XRecInModifyEvent.al (filters on xRec).
// Format(Record) is read with its tab characters replaced by '|'.
// BC versions: 27, 28, 29

// local object: the subscribers of this table read xRec and one reads it again with Get, which no shared table may do
table 68977 "REC XRec Partial Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Company; Code[20]) { }
        field(3; Member; Code[20]) { }
        field(4; Other; Text[30]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

// local object: the two subscribers and what they log are what is under test
codeunit 68979 "REC XRec Partial Subs"
{
    SingleInstance = true;

    var
        Log: Text;
        FirstGets: Boolean;

    procedure Reset(NewFirstGets: Boolean)
    begin
        FirstGets := NewFirstGets;
        Log := '';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;

    procedure Text(var Row: Record "REC XRec Partial Row"): Text
    var
        Tab: Text[1];
    begin
        Tab[1] := 9;
        exit(Format(Row).Replace(Tab, '|'));
    end;

    // Declared first, so it runs before the reader below.
    [EventSubscriber(ObjectType::Table, Database::"REC XRec Partial Row", OnBeforeModifyEvent, '', false, false)]
    local procedure GetXRec(var Rec: Record "REC XRec Partial Row"; var xRec: Record "REC XRec Partial Row")
    begin
        if FirstGets then
            xRec.Get(xRec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC XRec Partial Row", OnBeforeModifyEvent, '', false, false)]
    local procedure ReadXRec(var Rec: Record "REC XRec Partial Row"; var xRec: Record "REC XRec Partial Row")
    var
        Copied: Record "REC XRec Partial Row";
        Same: Boolean;
        Loaded: Boolean;
    begin
        Loaded := xRec.AreFieldsLoaded(Member);
        Same := Format(xRec) = Format(Rec);
        Copied.Copy(xRec);
        Log := 'loaded=' + Format(Loaded, 0, 9) + ' same=' + Format(Same, 0, 9) + ' xrec=' + Text(xRec) +
            ' filters=' + xRec.GetFilters() + ' copyfind=' + Format(Copied.Find(), 0, 9);
    end;
}

codeunit 68980 "REC XRec Partial Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Subs: Codeunit "REC XRec Partial Subs";

    local procedure Initialize()
    var
        Row: Record "REC XRec Partial Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'P1';
        Row.Company := '0002';
        Row.Member := 'OLD';
        Row.Other := 'other';
        Row.Insert();
        Subs.Reset(false);
        SelectLatestVersion();
    end;

    [Test]
    procedure RecordFormat_PartialRecord_LeavesUnloadedFieldsBlank()
    // CLAIM: after SetLoadFields(Company) and Get, Format(Record) shows the key and the loaded field and blanks for the fields not loaded.
    var
        Observer: Codeunit "Probe Observer";
        Full: Record "REC XRec Partial Row";
        Partial: Record "REC XRec Partial Row";
    begin
        Initialize();
        Full.Get('P1');
        Observer.Observe('full', Subs.Text(Full));
        SelectLatestVersion();
        Partial.SetLoadFields(Company);
        Partial.Get('P1');
        Observer.Observe('partial loaded', Format(Partial.AreFieldsLoaded(Member), 0, 9));
        Observer.Observe('partial', Subs.Text(Partial));
        Observer.Expect('full', 'P1|0002|OLD|other');
        Observer.Expect('partial loaded', 'false');
        Observer.Expect('partial', 'P1|0002||');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeModifyEvent_ChangedFieldNotLoaded_XRecStaysPartial()
    // CLAIM: Modify() after SetLoadFields(Company), a filter the row does not match and an assignment to Member: xRec reads Member as not
    // loaded, Format(xRec) = Format(Rec), Other is blank in it, xRec carries the filter and a copy of it does not find the row.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC XRec Partial Row";
    begin
        Initialize();
        Row.SetLoadFields(Company);
        Row.SetRange(Company, '0001');
        Row.Get('P1');
        Row.Member := 'NEW';
        Row.Modify();
        Observer.Observe('seen', Subs.Take());
        Observer.Expect('seen', 'loaded=false same=true xrec=P1|0002|NEW| filters=Company: 0001 copyfind=false');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeModifyEvent_ChangedFieldLoaded_XRecHoldsNewValue()
    // CLAIM: the control of the test above without SetLoadFields: Member reads as loaded and Format(xRec) shows Other as well.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC XRec Partial Row";
    begin
        Initialize();
        Row.SetRange(Company, '0001');
        Row.Get('P1');
        Row.Member := 'NEW';
        Row.Modify();
        Observer.Observe('seen', Subs.Take());
        Observer.Expect('seen', 'loaded=true same=true xrec=P1|0002|NEW|other filters=Company: 0001 copyfind=false');
        Observer.Verify();
    end;

    [Test]
    procedure OnBeforeModifyEvent_EarlierSubscriberGetsXRec_LaterSeesAReadAgainXRec()
    // CLAIM: as ChangedFieldNotLoaded, with an earlier subscriber calling xRec.Get: the later subscriber sees Member not loaded and
    // blank in xRec instead of the new value, Format(xRec) differs from Format(Rec), and the filter is still on xRec.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC XRec Partial Row";
    begin
        Initialize();
        Subs.Reset(true);
        Row.SetLoadFields(Company);
        Row.SetRange(Company, '0001');
        Row.Get('P1');
        Row.Member := 'NEW';
        Row.Modify();
        Observer.Observe('seen', Subs.Take());
        Observer.Expect('seen', 'loaded=false same=false xrec=P1|0002|| filters=Company: 0001 copyfind=false');
        Observer.Verify();
    end;
}
