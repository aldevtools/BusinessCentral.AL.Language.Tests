// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Main-app objects of the xRec probe on table extensions that declare only some insert and delete triggers
// (XRecPartialMainTests.al and XRecPartialDepTests.al, al-runner issue 6924): tables "LT XRW M BI" to "LT XRW M Six" (78270-78277)
// with one extension each in this app (one trigger, no trigger, all six), their OnBeforeInsertEvent and OnBeforeDeleteEvent
// subscribers (Serial + 1000 in mode subw), this app's extension of XApp A's "XA XRW MixDM" (OnBeforeInsert, OnAfterDelete) and
// the log "LT XRW Log" (used only by "LT XRW Main Tests"). OnBeforeInsert and OnBeforeDelete write Rec after they log (Serial +
// 400). Nothing logs or writes while the log's mode is empty.

table 78270 "LT XRW M BI"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78271 "LT XRW M I"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78272 "LT XRW M AI"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78273 "LT XRW M BD"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78274 "LT XRW M D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78275 "LT XRW M AD"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78276 "LT XRW M None"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78277 "LT XRW M Six"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnInsert()
    begin
        LogTrigger('T.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('T.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

tableextension 78278 "LT XRW M BI Ext" extends "LT XRW M BI"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.BI');
        WriteStep();
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;

    // Writes Rec after the trigger logged it (only while a test of the probe runs).
    local procedure WriteStep()
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Serial += 400;
    end;
}

tableextension 78279 "LT XRW M I Ext" extends "LT XRW M I"
{
    trigger OnInsert()
    begin
        LogTrigger('M.I');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

tableextension 78280 "LT XRW M AI Ext" extends "LT XRW M AI"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('M.AI');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

tableextension 78281 "LT XRW M BD Ext" extends "LT XRW M BD"
{
    trigger OnBeforeDelete()
    begin
        LogTrigger('M.BD');
        WriteStep();
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;

    // Writes Rec after the trigger logged it (only while a test of the probe runs).
    local procedure WriteStep()
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Serial += 400;
    end;
}

tableextension 78282 "LT XRW M D Ext" extends "LT XRW M D"
{
    trigger OnDelete()
    begin
        LogTrigger('M.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

tableextension 78283 "LT XRW M AD Ext" extends "LT XRW M AD"
{
    trigger OnAfterDelete()
    begin
        LogTrigger('M.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

tableextension 78284 "LT XRW M None Ext" extends "LT XRW M None"
{
    fields
    {
        field(78284; "LT Note"; Text[30]) { DataClassification = SystemMetadata; }
    }
}

tableextension 78285 "LT XRW M Six Ext" extends "LT XRW M Six"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.BI');
        WriteStep();
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.BD');
        WriteStep();
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;

    // Writes Rec after the trigger logged it (only while a test of the probe runs).
    local procedure WriteStep()
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Serial += 400;
    end;
}

tableextension 78286 "LT XRW MixDM Ext" extends "XA XRW MixDM"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.BI');
        WriteStep();
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;

    // Writes Rec after the trigger logged it (only while a test of the probe runs).
    local procedure WriteStep()
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Serial += 400;
    end;
}

codeunit 78287 "LT XRW Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XRW M BI", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BIOnBeforeInsertEvent(var Rec: Record "LT XRW M BI"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M BI", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BIOnBeforeDeleteEvent(var Rec: Record "LT XRW M BI"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M I", 'OnBeforeInsertEvent', '', false, false)]
    local procedure IOnBeforeInsertEvent(var Rec: Record "LT XRW M I"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M I", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure IOnBeforeDeleteEvent(var Rec: Record "LT XRW M I"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M AI", 'OnBeforeInsertEvent', '', false, false)]
    local procedure AIOnBeforeInsertEvent(var Rec: Record "LT XRW M AI"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M AI", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure AIOnBeforeDeleteEvent(var Rec: Record "LT XRW M AI"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M BD", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BDOnBeforeInsertEvent(var Rec: Record "LT XRW M BD"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M BD", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BDOnBeforeDeleteEvent(var Rec: Record "LT XRW M BD"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M D", 'OnBeforeInsertEvent', '', false, false)]
    local procedure DOnBeforeInsertEvent(var Rec: Record "LT XRW M D"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M D", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure DOnBeforeDeleteEvent(var Rec: Record "LT XRW M D"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M AD", 'OnBeforeInsertEvent', '', false, false)]
    local procedure ADOnBeforeInsertEvent(var Rec: Record "LT XRW M AD"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M AD", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure ADOnBeforeDeleteEvent(var Rec: Record "LT XRW M AD"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M None", 'OnBeforeInsertEvent', '', false, false)]
    local procedure NoneOnBeforeInsertEvent(var Rec: Record "LT XRW M None"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M None", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure NoneOnBeforeDeleteEvent(var Rec: Record "LT XRW M None"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M Six", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SixOnBeforeInsertEvent(var Rec: Record "LT XRW M Six"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRW M Six", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SixOnBeforeDeleteEvent(var Rec: Record "LT XRW M Six"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;
}

codeunit 78288 "LT XRW Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Mode: Text;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        if Index > Lines.Count() then
            exit('<none>');
        exit(Lines.Get(Index));
    end;

    procedure Reset()
    begin
        Clear(Lines);
        Mode := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure Fmt(A: Text; B: Text; C: Text): Text
    begin
        exit(A + '/' + B + '/' + C);
    end;
}
