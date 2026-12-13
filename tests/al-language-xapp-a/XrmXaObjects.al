// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of the xRec probe on three and four table extensions from different apps (main app test XRecMsMultiAppsTests.al,
// al-runner issues 6924, 9180, 9206): two tables here in XApp A, extended by XApp B, C, D and the main test app.
// - "XA XRM Multi3" (81780): extended by B, D and the main app. "XA XRM Multi4" (81781): extended by B, C, D and the main app.
//   OnInsert and OnDelete log Rec, xRec and ReadXRec (a table procedure).
// - "XA XRM Log" (81782, SingleInstance): the log of these tables, their extensions and the extensions of Standard Text in B, C,
//   D and the main app; used only by the main app's test codeunit "LT XRM Apps Tests".

table 81780 "XA XRM Multi3"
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
        LogTable('T3.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T3.D');
    end;

    local procedure LogTable(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
        Line: Text;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                    ' xa=' + Format(xRec.Ascending()) + ' xg=' + Format(xRec.FilterGroup());
        end;
        Log.Add(Line);
    end;

    // The xRec a table procedure sees when a trigger calls it on Rec. Mode pview adds xRec's filters, key and count read here.
    procedure ReadXRec(): Text
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetMode() = 'pview' then
            exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + '[' + xRec.GetFilters() + '|' + xRec.CurrentKey() + '|' + Format(xRec.Count()) + ']');
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;
}

table 81781 "XA XRM Multi4"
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
        LogTable('T4.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T4.D');
    end;

    local procedure LogTable(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
        Line: Text;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                    ' xa=' + Format(xRec.Ascending()) + ' xg=' + Format(xRec.FilterGroup());
        end;
        Log.Add(Line);
    end;

    // The xRec a table procedure sees when a trigger calls it on Rec. Mode pview adds xRec's filters, key and count read here.
    procedure ReadXRec(): Text
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetMode() = 'pview' then
            exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + '[' + xRec.GetFilters() + '|' + xRec.CurrentKey() + '|' + Format(xRec.Count()) + ']');
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;
}

codeunit 81782 "XA XRM Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Mode: Text;
        SubsOn: Boolean;
        Ref: Guid;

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
        SubsOn := false;
        Clear(Ref);
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure SetSubs(On: Boolean)
    begin
        SubsOn := On;
    end;

    procedure GetSubs(): Boolean
    begin
        exit(SubsOn);
    end;

    procedure SetRef(NewRef: Guid)
    begin
        Ref := NewRef;
    end;

    procedure GetRef(): Guid
    begin
        exit(Ref);
    end;

    procedure Fmt(A: Text; B: Text; C: Text): Text
    begin
        exit(A + '/' + B + '/' + C);
    end;
}

// "XA XRM Order" (81804): the table of the cross-app order cells. Extended by B (81805), D (81806), M (81807), F (81808), C (81809)
// and the main app (81810). B, D, M and F depend on A only, not on each other; C depends on A, B and D; the main app on A, B and C.
// Every trigger logs '<app letter>.<trigger>' into "XA XRM Log". Candidate rules for the apps without a dependency path (B, D, M, F),
// app ids and publishers in their app.json files:
//   app id as text: M B D F    app name: B D F M    publisher ascending: M D F B    publish order of CI: D B M F
table 81804 "XA XRM Order"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "XA XRM Log";
    begin
        Log.Add('T.I x=' + xRec.Name);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "XA XRM Log";
    begin
        Log.Add('T.D x=' + xRec.Name);
    end;
}
