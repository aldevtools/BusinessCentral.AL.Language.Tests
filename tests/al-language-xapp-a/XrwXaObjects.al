// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of the xRec probe on table extensions that declare only some insert and delete triggers (main app tests
// XRecPartialDepTests.al and XRecPartialMsTests.al, al-runner issue 6924): own tables extended only by XApp B, C, D (and, for
// "XA XRW MixDM", the main app), and the logs.
// - "XA XRW BI", "XA XRW I", "XA XRW AI", "XA XRW BD", "XA XRW D", "XA XRW AD" (78230-78235): one extension in XApp B that
//   declares only that one trigger. "XA XRW None" (78236): one extension in XApp B with a field and no trigger. "XA XRW Six"
//   (78237): one extension in XApp B with all six triggers (the contrast). "XA XRW Mix2" (78238): B (OnAfterInsert,
//   OnAfterDelete) and C (OnBeforeInsert, OnBeforeDelete). "XA XRW Mix3" (78239): B (OnAfterInsert, OnBeforeDelete), C
//   (OnBeforeInsert, OnAfterDelete), D (OnInsert, OnDelete). "XA XRW MixDM" (78240): B (OnAfterInsert, OnBeforeDelete) and the
//   main app (OnBeforeInsert, OnAfterDelete). "XA XRW Same3" (78243): B (OnBeforeInsert, OnAfterInsert, OnBeforeDelete), C
//   (OnBeforeInsert, OnAfterInsert, OnAfterDelete), D (OnAfterInsert, OnBeforeDelete, OnAfterDelete).
//   Each table's OnInsert and OnDelete log Rec and xRec (fields, filters, key, Count) while a test of the probe runs.
// - "XA XRW Log" (78241) and "XA XRW Ms Log" (78242), SingleInstance: the logs of these tables, their extensions and the
//   subscribers ("XA XRW Log", used only by "LT XRW Dep Tests"), and of the extensions of Customer, Payment Terms and Payment
//   Method in XApp B, C and D ("XA XRW Ms Log", used only by "LT XRW Ms Tests"). Nothing logs or writes while the mode is empty.

table 78230 "XA XRW BI"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78231 "XA XRW I"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78232 "XA XRW AI"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78233 "XA XRW BD"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78234 "XA XRW D"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78235 "XA XRW AD"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78236 "XA XRW None"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78237 "XA XRW Six"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78238 "XA XRW Mix2"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78239 "XA XRW Mix3"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78240 "XA XRW MixDM"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

table 78243 "XA XRW Same3"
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
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

codeunit 78241 "XA XRW Log"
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

codeunit 78242 "XA XRW Ms Log"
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
