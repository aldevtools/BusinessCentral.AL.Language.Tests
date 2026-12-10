// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of the extension trigger order and xRec layout probe (main app test XRecExtOrderTests.al, al-runner PR 10249 round 1, issue 9785):
// one table per cell (52360-52371; fields Entry No., Name, Stamp; the table's own OnInsert sets Stamp := 'T' and logs, OnDelete logs)
// that table extensions in XApp B, D, C and the main app extend, and the log "XA XTO Log" (52373, SingleInstance; used only by the
// main app's test codeunit "LT XTO Tests"). The cell MsTable extends the Microsoft table Territory instead of a table of this app.

table 52360 "XA XTO TwoApps"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52361 "XA XTO ThreeApps"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52362 "XA XTO ThreeAppsMain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52363 "XA XTO Mixed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52364 "XA XTO OneInMain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52365 "XA XTO Interleaved"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52366 "XA XTO ManyPerApp"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52367 "XA XTO NameRev"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52368 "XA XTO XOneEach"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52369 "XA XTO XMixed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52370 "XA XTO XOneDeclares"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

table 52371 "XA XTO XOnePerAppOnInsert"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := 'T';
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

codeunit 52373 "XA XTO Log"
{
    SingleInstance = true;

    var
        Tags: List of [Text];
        Recs: List of [Text];
        XRecs: List of [Text];

    procedure Add(Tag: Text; RecText: Text; XRecText: Text)
    begin
        Tags.Add(Tag);
        Recs.Add(RecText);
        XRecs.Add(XRecText);
    end;

    procedure Count(): Integer
    begin
        exit(Tags.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Tags.Get(Index) + ' r=' + Recs.Get(Index) + ' x=' + XRecs.Get(Index));
    end;

    procedure Order(): Text
    begin
        exit(Join(Tags, ' '));
    end;

    procedure RecTexts(): Text
    begin
        exit(Join(Recs, ','));
    end;

    procedure XRecTexts(): Text
    begin
        exit(Join(XRecs, ','));
    end;

    procedure Reset()
    begin
        Clear(Tags);
        Clear(Recs);
        Clear(XRecs);
    end;

    local procedure Join(Items: List of [Text]; Sep: Text): Text
    var
        Item: Text;
        Result: Text;
    begin
        foreach Item in Items do begin
            if Result <> '' then
                Result += Sep;
            Result += Item;
        end;
        exit(Result);
    end;
}
