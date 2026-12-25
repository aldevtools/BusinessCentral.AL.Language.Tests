// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-discoverability
// Scope: in-scope
//
// Tables, log and "Global Triggers" subscribers of the page save probes: one table per combination of table trigger mask and
// database trigger setup. Used by the card and list tests in this folder and by reports/request-page.
// local object: the trigger, subscriber and page shapes are under test, and the tests commit

codeunit 84308 "REP GT Log"
{
    SingleInstance = true;
    // singleinstance-shared-on-purpose: the request, card and list page tests read the same subscribers; each test empties the log before it acts
    var
        T: Text;

    procedure Add(Line: Text) begin T += Line + '; '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
}

table 84356 "REP GT Row A"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tI ' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tM ' + Name + ' was ' + xRec.Name);
    end;
}

table 84357 "REP GT Row B"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tI ' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tM ' + Name + ' was ' + xRec.Name);
    end;
}

table 84358 "REP GT Row C"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tI ' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tM ' + Name + ' was ' + xRec.Name);
    end;
}

table 84359 "REP GT Row D"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tI ' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tM ' + Name + ' was ' + xRec.Name);
    end;
}

table 84360 "REP GT Row E"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tI ' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tM ' + Name + ' was ' + xRec.Name);
    end;
}

table 84361 "REP GT Row F"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tI ' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tM ' + Name + ' was ' + xRec.Name);
    end;
}

table 84362 "REP GT Row G"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tI ' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "REP GT Log";
    begin
        Log.Add('tM ' + Name + ' was ' + xRec.Name);
    end;
}

codeunit 84309 "REP GT Subs"
{
    var
        Log: Codeunit "REP GT Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetGlobalTableTriggerMask', '', false, false)]
    local procedure Mask(TableId: Integer; var TableTriggerMask: Integer)
    begin
        case TableId of
            Database::"REP GT Row A": TableTriggerMask := 15;
            Database::"REP GT Row B": TableTriggerMask := 15;
            Database::"REP GT Row D": TableTriggerMask := 2;
            Database::"REP GT Row E": TableTriggerMask := 1;
            Database::"REP GT Row F": TableTriggerMask := 15;
            Database::"REP GT Row G": TableTriggerMask := 15;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Db(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId in [Database::"REP GT Row A", Database::"REP GT Row C", Database::"REP GT Row F", Database::"REP GT Row G"] then begin
            OnDatabaseInsert := true;
            OnDatabaseModify := true;
            OnDatabaseDelete := true;
            OnDatabaseRename := true;
        end;
    end;

    local procedure Mine(N: Integer): Boolean begin exit((N >= 84356) and (N <= 84362)); end;

    local procedure Show(R: RecordRef): Text begin exit(Format(R.Field(1).Value()) + '/' + Format(R.Field(2).Value()) + '/' + Format(R.Field(3).Value())); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalInsert', '', false, false)]
    local procedure GI(RecRef: RecordRef) begin if Mine(RecRef.Number()) then Log.Add('GI ' + Show(RecRef)); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalModify', '', false, false)]
    local procedure GM(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        if not Mine(RecRef.Number()) then
            exit;
        Log.Add('GM ' + Show(RecRef) + ' was ' + Show(xRecRef));
        if RecRef.Number() = Database::"REP GT Row F" then
            RecRef.Field(3).Value := 7;
        if RecRef.Number() = Database::"REP GT Row G" then
            Error('gm stops');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure DI(RecRef: RecordRef) begin if Mine(RecRef.Number()) then Log.Add('DI ' + Show(RecRef)); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure DM(RecRef: RecordRef) begin if Mine(RecRef.Number()) then Log.Add('DM ' + Show(RecRef)); end;
}
