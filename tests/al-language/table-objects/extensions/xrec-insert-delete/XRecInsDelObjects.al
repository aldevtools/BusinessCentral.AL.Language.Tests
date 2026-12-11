// Objects of the probes XRecInsDelTests.al and XRecInsDelTwoTests.al (al-runner issues 9180, 9206 and 8986): what xRec holds in the
// insert and delete triggers of a table extension, in the table's own OnInsert and OnDelete, and in a table procedure called from them.
// local object: the triggers that read xRec are the thing under test, so the tables, extensions, subscribers and the page are own objects.
// - "LT XRE Row" (76380): table with OnInsert and OnDelete that log Rec, xRec and what the table procedure ReadXRec sees.
// - "LT XRE Row Ext" (76381): extension of it in the same app; every insert and delete trigger logs Rec, xRec, the same read in a
//   local procedure of the extension, and Rec.ReadXRec(). A mode of the log adds one more reading (SystemId, filters, Count,
//   Get, xRec := Rec) in each trigger; the mode extwrite makes OnBeforeInsert and OnBeforeDelete write Rec.Name.
// - "LT XRE Plain" (76382): a table without extension, OnInsert and OnDelete log Rec and xRec.
// - "LT XRE Row Card" (76383): card page on "LT XRE Row" for the insert through a page.
// - "LT XRE Base Line Ext" (76384): extension of "XA XRE Base Line" (XApp A, 76390): the two-app shape of issue 8986.
// - "LT XRE Two" (76385) with two extensions "LT XRE Two Ext A" (76386) and "LT XRE Two Ext B" (76389): the same readings, two
//   extensions declaring the same triggers.
// - "LT XRE Auto" (76394) with "LT XRE Auto Ext" (76395): a table whose key field is AutoIncrement; the table's OnInsert/OnDelete
//   and every insert and delete trigger of the extension log Rec and xRec, the key in angle brackets.
// - "LT XRE Log" (76387): the log of "LT XRE Row"; used only by test codeunit 76388. "LT XRE Two Log" (76392): the log of
//   "LT XRE Two"; used only by test codeunit 76399.
// - "LT XRE Subscribers" (76393): OnBefore/OnAfter InsertEvent and DeleteEvent subscribers of both tables; they log only when
//   the log of the table has its subscriber switch on.

table 76380 "LT XRE Row"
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
    var
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add('T.OnInsert r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)) + ' rp=' + ReadXRec());
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add('T.OnDelete r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)) + ' rp=' + ReadXRec());
    end;

    procedure ReadXRec(): Text
    var
        Log: Codeunit "LT XRE Log";
    begin
        exit(Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;
}

tableextension 76381 "LT XRE Row Ext" extends "LT XRE Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XRE Log";
    begin
        LogTrigger('E.OnBeforeInsert');
        if Log.GetMode() = 'extwrite' then
            Name := 'EXTW';
    end;

    trigger OnInsert()
    begin
        LogTrigger('E.OnInsert');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('E.OnAfterInsert');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XRE Log";
    begin
        LogTrigger('E.OnBeforeDelete');
        if Log.GetMode() = 'extwrite' then
            Name := 'EXTW';
    end;

    trigger OnDelete()
    begin
        LogTrigger('E.OnDelete');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('E.OnAfterDelete');
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "LT XRE Log";
    begin
        exit(Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRE Log";
        Line: Text;
        Found: Boolean;
    begin
        Line := TriggerName + ' r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid':
                Line += ' xsidnull=' + Format(IsNullGuid(xRec.SystemId)) + ' rsidnull=' + Format(IsNullGuid(SystemId)) + ' sideq=' + Format(xRec.SystemId = SystemId);
            'filters':
                Line += ' xfilters=[' + xRec.GetFilters() + '] rfilters=[' + GetFilters() + '] xmarked=' + Format(xRec.MarkedOnly()) + ' rmarked=' + Format(MarkedOnly()) +
                    ' xkey=' + xRec.CurrentKey() + ' rkey=' + CurrentKey();
            'count':
                Line += ' xcount=' + Format(xRec.Count()) + ' rcount=' + Format(Count());
            'get':
                begin
                    Found := xRec.Get("Entry No.");
                    Line += ' xget=' + Format(Found) + ' xafter=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name);
                end;
            'assign':
                begin
                    xRec := Rec;
                    Line += ' xassigned=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name);
                end;
        end;
        Log.Add(Line);
    end;
}

table 76382 "LT XRE Plain"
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
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add('P.OnInsert r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add('P.OnDelete r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)));
    end;
}

page 76383 "LT XRE Row Card"
{
    PageType = Card;
    SourceTable = "LT XRE Row";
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

tableextension 76384 "LT XRE Base Line Ext" extends "XA XRE Base Line"
{
    fields
    {
        field(76384; "xRec Serial In Ext OnAfterIns"; Integer) { DataClassification = SystemMetadata; }
    }

    trigger OnBeforeInsert()
    begin
        LogTrigger('B.OnBeforeInsert');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.OnInsert');
    end;

    trigger OnAfterInsert()
    begin
        "xRec Serial In Ext OnAfterIns" := xRec."Serial No.";
        LogTrigger('B.OnAfterInsert');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.OnBeforeDelete');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.OnDelete');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.OnAfterDelete');
    end;

    local procedure LocalXSerial(): Integer
    begin
        exit(xRec."Serial No.");
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add(TriggerName + ' r=' + Log.Fmt("Entry No.", "Serial No.", '') + ' x=' + Log.Fmt(xRec."Entry No.", xRec."Serial No.", '') +
            ' lp=' + Format(LocalXSerial()));
    end;
}

table 76385 "LT XRE Two"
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
        Log: Codeunit "LT XRE Two Log";
    begin
        Log.Add('T.OnInsert r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)) + ' rp=' + ReadXRec());
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        Log.Add('T.OnDelete r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)) + ' rp=' + ReadXRec());
    end;

    procedure ReadXRec(): Text
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        exit(Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;
}

tableextension 76386 "LT XRE Two Ext A" extends "LT XRE Two"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        LogTrigger('A.OnBeforeInsert');
        if Log.GetMode() = 'extwrite' then
            Name := 'EXTA';
    end;

    trigger OnInsert()
    begin
        LogTrigger('A.OnInsert');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('A.OnAfterInsert');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        LogTrigger('A.OnBeforeDelete');
        if Log.GetMode() = 'extwrite' then
            Name := 'EXTA';
    end;

    trigger OnDelete()
    begin
        LogTrigger('A.OnDelete');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('A.OnAfterDelete');
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        exit(Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        Log.Add(TriggerName + ' r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec());
    end;
}

tableextension 76389 "LT XRE Two Ext B" extends "LT XRE Two"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        LogTrigger('B.OnBeforeInsert');
        if Log.GetMode() = 'extwrite' then
            Serial := 88;
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.OnInsert');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.OnAfterInsert');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        LogTrigger('B.OnBeforeDelete');
        if Log.GetMode() = 'extwrite' then
            Serial := 88;
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.OnDelete');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.OnAfterDelete');
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        exit(Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        Log.Add(TriggerName + ' r=' + Log.Fmt("Entry No.", Serial, Name) + ' x=' + Log.Fmt(xRec."Entry No.", xRec.Serial, xRec.Name) +
            ' eq=' + Format(Format(Rec) = Format(xRec)) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec());
    end;
}

table 76394 "LT XRE Auto"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Serial; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add('T.OnInsert r=' + AFmt("Entry No.", Serial, Name) + ' x=' + AFmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add('T.OnDelete r=' + AFmt("Entry No.", Serial, Name) + ' x=' + AFmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;

    // The key in angle brackets: the test replaces the number the insert assigned by <K>, so no generated number is asserted.
    procedure AFmt(EntryNo: Integer; NewSerial: Integer; NewName: Text): Text
    begin
        exit('<' + Format(EntryNo, 0, 9) + '>/' + Format(NewSerial) + '/' + NewName);
    end;
}

tableextension 76395 "LT XRE Auto Ext" extends "LT XRE Auto"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('E.OnBeforeInsert');
    end;

    trigger OnInsert()
    begin
        LogTrigger('E.OnInsert');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('E.OnAfterInsert');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('E.OnBeforeDelete');
    end;

    trigger OnDelete()
    begin
        LogTrigger('E.OnDelete');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('E.OnAfterDelete');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRE Log";
    begin
        Log.Add(TriggerName + ' r=' + AFmt("Entry No.", Serial, Name) + ' x=' + AFmt(xRec."Entry No.", xRec.Serial, xRec.Name));
    end;
}

codeunit 76387 "LT XRE Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Mode: Text;
        SubsOn: Boolean;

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

    procedure Fmt(EntryNo: Integer; Serial: Integer; Name: Text): Text
    begin
        exit(Format(EntryNo) + '/' + Format(Serial) + '/' + Name);
    end;
}

codeunit 76392 "LT XRE Two Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Mode: Text;
        SubsOn: Boolean;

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

    procedure Fmt(EntryNo: Integer; Serial: Integer; Name: Text): Text
    begin
        exit(Format(EntryNo) + '/' + Format(Serial) + '/' + Name);
    end;
}

codeunit 76393 "LT XRE Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XRE Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBeforeInsert(var Rec: Record "LT XRE Row"; RunTrigger: Boolean)
    begin
        RowLog('S.OnBeforeInsertEvent', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRE Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfterInsert(var Rec: Record "LT XRE Row"; RunTrigger: Boolean)
    begin
        RowLog('S.OnAfterInsertEvent', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRE Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure RowBeforeDelete(var Rec: Record "LT XRE Row"; RunTrigger: Boolean)
    begin
        RowLog('S.OnBeforeDeleteEvent', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRE Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure RowAfterDelete(var Rec: Record "LT XRE Row"; RunTrigger: Boolean)
    begin
        RowLog('S.OnAfterDeleteEvent', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRE Two", 'OnBeforeInsertEvent', '', false, false)]
    local procedure TwoBeforeInsert(var Rec: Record "LT XRE Two"; RunTrigger: Boolean)
    begin
        TwoLog('S.OnBeforeInsertEvent', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRE Two", 'OnAfterInsertEvent', '', false, false)]
    local procedure TwoAfterInsert(var Rec: Record "LT XRE Two"; RunTrigger: Boolean)
    begin
        TwoLog('S.OnAfterInsertEvent', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRE Two", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure TwoBeforeDelete(var Rec: Record "LT XRE Two"; RunTrigger: Boolean)
    begin
        TwoLog('S.OnBeforeDeleteEvent', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRE Two", 'OnAfterDeleteEvent', '', false, false)]
    local procedure TwoAfterDelete(var Rec: Record "LT XRE Two"; RunTrigger: Boolean)
    begin
        TwoLog('S.OnAfterDeleteEvent', Rec, RunTrigger);
    end;

    local procedure RowLog(EventName: Text; var Rec: Record "LT XRE Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRE Log";
    begin
        if not Log.GetSubs() then
            exit;
        Log.Add(EventName + ' rt=' + Format(RunTrigger) + ' r=' + Log.Fmt(Rec."Entry No.", Rec.Serial, Rec.Name) + ' rp=' + Rec.ReadXRec());
        if Log.GetMode() = 'subwrite' then
            if EventName.StartsWith('S.OnBefore') then
                Rec.Name := 'SUBW';
    end;

    local procedure TwoLog(EventName: Text; var Rec: Record "LT XRE Two"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRE Two Log";
    begin
        if not Log.GetSubs() then
            exit;
        Log.Add(EventName + ' rt=' + Format(RunTrigger) + ' r=' + Log.Fmt(Rec."Entry No.", Rec.Serial, Rec.Name) + ' rp=' + Rec.ReadXRec());
        if Log.GetMode() = 'subwrite' then
            if EventName.StartsWith('S.OnBefore') then
                Rec.Name := 'SUBW';
    end;
}
