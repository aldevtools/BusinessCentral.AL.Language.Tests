// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of XRecMsMultiThreeTests.al (al-runner issues 6924, 9180, 9206): an own table with three table extensions of this app.
// local object: the triggers that read xRec are the thing under test, so the table, its extensions, the log and the page are own objects.
// - "LT XRM Three" (81750): OnInsert and OnDelete log Rec, xRec and ReadXRec (a table procedure: the xRec it sees).
// - "LT XRM Three Ext 1" to "Ext 3" (81751-81753): every insert and delete trigger logs Rec, xRec, the same read in a local
//   procedure (lp) and Rec.ReadXRec() (rp). Ext 1 writes in its OnBeforeInsert and OnBeforeDelete in the modes extwrite (Rec.Name),
//   assign (xRec := Rec) and xwrite (xRec.Name).
// - "LT XRM Three Card" (81756): card page for TestPage.OpenNew. "LT XRM Three Driver" (81757): a table whose OnInsert and
//   OnDelete insert and delete a row of "LT XRM Three" with Insert(true) and Delete(true).
// - "LT XRM Three Log" (81754, SingleInstance): used only by test codeunit "LT XRM Three Tests".
// - "LT XRM Three Subs" (81755): OnBefore/OnAfter InsertEvent and DeleteEvent subscribers (log when the log's subscriber switch
//   is on), an integration event whose subscriber inserts or deletes a row, and a plain procedure that inserts a row.

table 81750 "LT XRM Three"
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
        LogTable('T.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    local procedure LogTable(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Three Log";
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
            'marks':
                Line += ' xmo=' + Format(xRec.MarkedOnly()) + ' rmo=' + Format(MarkedOnly()) + ' xmk=' + Format(xRec.Mark()) + ' rmk=' + Format(Mark()) +
                    ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;

    // The xRec a table procedure sees when a trigger calls it on Rec. Mode pview adds xRec's filters, key and count read here.
    procedure ReadXRec(): Text
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        if Log.GetMode() = 'pview' then
            exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + '[' + xRec.GetFilters() + '|' + xRec.CurrentKey() + '|' + Format(xRec.Count()) + ']');
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;
}

tableextension 81751 "LT XRM Three Ext 1" extends "LT XRM Three"
{
    trigger OnBeforeInsert()
    begin
        WriteStep();
        LogTrigger('E1.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('E1.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('E1.AI');
    end;

    trigger OnBeforeDelete()
    begin
        WriteStep();
        LogTrigger('E1.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('E1.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('E1.AD');
    end;

    local procedure WriteStep()
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        case Log.GetMode() of
            'extwrite':
                Name := 'EXTW';
            'assign':
                xRec := Rec;
            'xwrite':
                xRec.Name := 'XW';
        end;
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Three Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
            'marks':
                Line += ' xmo=' + Format(xRec.MarkedOnly()) + ' rmo=' + Format(MarkedOnly()) + ' xmk=' + Format(xRec.Mark()) + ' rmk=' + Format(Mark()) +
                    ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

tableextension 81752 "LT XRM Three Ext 2" extends "LT XRM Three"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('E2.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('E2.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('E2.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('E2.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('E2.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('E2.AD');
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Three Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
            'marks':
                Line += ' xmo=' + Format(xRec.MarkedOnly()) + ' rmo=' + Format(MarkedOnly()) + ' xmk=' + Format(xRec.Mark()) + ' rmk=' + Format(Mark()) +
                    ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

tableextension 81753 "LT XRM Three Ext 3" extends "LT XRM Three"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('E3.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('E3.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('E3.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('E3.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('E3.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('E3.AD');
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Three Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
            'marks':
                Line += ' xmo=' + Format(xRec.MarkedOnly()) + ' rmo=' + Format(MarkedOnly()) + ' xmk=' + Format(xRec.Mark()) + ' rmk=' + Format(Mark()) +
                    ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

page 81756 "LT XRM Three Card"
{
    PageType = Card;
    SourceTable = "LT XRM Three";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            field(Serial; Rec.Serial) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

table 81757 "LT XRM Three Driver"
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
    }

    trigger OnInsert()
    var
        Row: Record "LT XRM Three";
    begin
        Row.Init();
        Row."Entry No." := "Entry No.";
        Row.Serial := Serial;
        Row.Name := Name;
        Row.Insert(true);
    end;

    trigger OnDelete()
    var
        Row: Record "LT XRM Three";
    begin
        Row.Get("Entry No.");
        Row.Name := Name;
        Row.Delete(true);
    end;
}

codeunit 81754 "LT XRM Three Log"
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

codeunit 81755 "LT XRM Three Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XRM Three", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SBI(var Rec: Record "LT XRM Three"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.BI r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Three", 'OnAfterInsertEvent', '', false, false)]
    local procedure SAI(var Rec: Record "LT XRM Three"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.AI r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Three", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SBD(var Rec: Record "LT XRM Three"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.BD r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Three", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SAD(var Rec: Record "LT XRM Three"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.AD r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [IntegrationEvent(false, false)]
    procedure OnRowRequest(EntryNo: Integer; Serial: Integer; Name: Text[30]; DoDelete: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XRM Three Subs", 'OnRowRequest', '', false, false)]
    local procedure HandleRowRequest(EntryNo: Integer; Serial: Integer; Name: Text[30]; DoDelete: Boolean)
    var
        Row: Record "LT XRM Three";
    begin
        if DoDelete then begin
            Row.Get(EntryNo);
            Row.Name := Name;
            Row.Delete(true);
            exit;
        end;
        Row.Init();
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
        Row.Insert(true);
    end;

    procedure InsertRow(EntryNo: Integer; Serial: Integer; Name: Text[30])
    var
        Row: Record "LT XRM Three";
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
        Row.Insert(true);
    end;
}
