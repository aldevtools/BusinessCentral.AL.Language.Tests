// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: none (the test codeunit is in DeleteAllRowViewTests.al).
// Objects of DeleteAllRowViewTests.al (al-runner issue 10441): "LT DRV Row" (62851), whose OnDelete logs Rec as each DeleteAll(true)
// row's trigger sees it and then changes Rec's view or other rows by the row's Mode; "LT DRV Log" (62852, SingleInstance, used by
// test codeunit 62856 only); "LT DRV Evt" (62853) with the table extension "LT DRV Evt Ext" (62854: OnBeforeDelete, OnAfterDelete)
// and the subscribers "LT DRV Evt Subs" (62855: OnBeforeDeleteEvent, OnAfterDeleteEvent), which log and change Rec's view by Mode.
// Round 2: "LT DRV Sub" (62857), a table with no OnDelete and no extension, and its delete event subscribers "LT DRV Sub Subs"
// (62858); the table of another app is "LT DRV XApp Row" (93978) in cross-app fixture A (tests/al-language-xapp-a/DrvXaObjects.al).
// Round 3: "LT DRV TT Row" (62859), a table with TableType = Temporary whose OnDelete logs Rec and changes Rec's view by Mode; the
// Modes GRP4050 and F145 of "LT DRV Row" narrow the view in row 1 of rows 1-5.
// local object: the OnDelete trigger, the table extension's delete triggers and the delete event subscribers of the deleted table are
// the thing under test, so the tables, the extension and the subscribers are own objects; the log records Rec inside those triggers.
// Probe: measured on BC 27.5, 28.5 and 29.0 (BC on Linux, the corpus CI leg setup); the facts are in DeleteAllRowViewTests.al.
// BC versions: 27, 28, 29

table 62851 "LT DRV Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Grp; Integer) { }
        field(4; Mode; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(GrpKey; Grp) { }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT DRV Log";
        Other: Record "LT DRV Row";
        Group: Integer;
    begin
        Log.Add('D ' + Format("Entry No.") + ' n=' + Note + ' f=' + GetFilters());
        case Mode of
            '':
                exit;
            'VIEW':
                begin
                    Log.Add('V ' + Format("Entry No.") + ' ' + GetView());
                    exit;
                end;
            'FG2':
                begin
                    Group := FilterGroup();
                    FilterGroup(2);
                    Log.Add('G ' + Format("Entry No.") + ' fg=' + Format(Group) + ' g2=' + GetFilters());
                    FilterGroup(Group);
                    exit;
                end;
            'COUNT':
                begin
                    Log.Add('C ' + Format("Entry No.") + ' ' + Format(Count()));
                    exit;
                end;
            'MARK':
                begin
                    Log.Add('M ' + Format("Entry No.") + ' mo=' + YesNo(MarkedOnly()) + ' mk=' + YesNo(Mark()));
                    exit;
                end;
            'RANGE':
                SetRange("Entry No.", 1);
            'R3':
                SetRange("Entry No.", 3);
            'F19':
                SetFilter("Entry No.", '1..9');
            'RESET':
                Reset();
            'CLEAR':
                SetRange("Entry No.");
            'GRP10':
                SetRange(Grp, 10);
            'KEYGRP':
                SetCurrentKey(Grp);
            'DESC':
                Ascending(false);
            'ASC':
                Ascending(true);
            'MOD2':
                begin
                    Other.Get(2);
                    Other.Note := 'NEW2';
                    Other.Modify(false);
                end;
            'GONE2':
                begin
                    Other.Get(2);
                    Other.Note := 'GONE';
                    Other.Modify(false);
                end;
            'INS5':
                begin
                    Other.Init();
                    Other."Entry No." := 5;
                    Other.Note := 'ROW5';
                    Other.Grp := 50;
                    Other.Insert(false);
                end;
            'GET3':
                Get(3);
            'SHOWGRP':
                begin
                    Log.Add('Q ' + Format("Entry No.") + ' ld=' + YesNo(AreFieldsLoaded(Grp)) + ' grp=' + Format(Grp));
                    exit;
                end;
            'R2':
                SetRange("Entry No.", 2);
            'F29':
                SetFilter("Entry No.", '2..9');
            'FG2R1':
                begin
                    FilterGroup(2);
                    SetRange("Entry No.", 1);
                    FilterGroup(0);
                end;
            'FG2KEEP':
                begin
                    FilterGroup(2);
                    SetRange("Entry No.", 1);
                end;
            'FG2WIDE':
                begin
                    FilterGroup(2);
                    SetRange("Entry No.", 1, 3);
                end;
            'SETVIEW':
                SetView('WHERE(Entry No.=FILTER(1|3))');
            'MOFF':
                MarkedOnly(false);
            'MKOFF':
                Mark(false);
            'CLRMK':
                ClearMarks();
            'SLF':
                SetLoadFields(Note);
            'SLFM':
                SetLoadFields(Note, Mode);
            'MODREC':
                begin
                    Note := 'MOD';
                    Modify();
                end;
            'REN9':
                Rename(9);
            'DELREC':
                Delete();
            'ERR':
                Error('X');
            'GRP4050':
                SetRange(Grp, 40, 50);
            'F145':
                SetFilter("Entry No.", '1|4..5');
        end;
        Log.Add('A ' + Format("Entry No.") + ' n=' + Note + ' f=' + GetFilters() + ' v=' + GetView());
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('y');
        exit('n');
    end;
}

table 62853 "LT DRV Evt"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Grp; Integer) { }
        field(4; Mode; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(GrpKey; Grp) { }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('D ' + Format("Entry No.") + ' f=' + GetFilters());
        if Mode = 'OWN' then
            SetRange("Entry No.", 1);
    end;
}

tableextension 62854 "LT DRV Evt Ext" extends "LT DRV Evt"
{
    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('EB ' + Format("Entry No.") + ' f=' + GetFilters());
        if Mode = 'EXTB' then
            SetRange("Entry No.", 1);
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('EA ' + Format("Entry No.") + ' f=' + GetFilters());
        if Mode = 'EXTA' then
            SetRange("Entry No.", 1);
    end;
}

codeunit 62852 "LT DRV Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(i: Integer): Text
    begin
        exit(Lines.Get(i));
    end;
}

codeunit 62855 "LT DRV Evt Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT DRV Evt", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteEvt(var Rec: Record "LT DRV Evt"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('SB ' + Format(Rec."Entry No.") + ' t=' + YesNo(RunTrigger) + ' f=' + Rec.GetFilters());
        if Rec.Mode = 'SUBB' then
            Rec.SetRange("Entry No.", 1);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT DRV Evt", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvt(var Rec: Record "LT DRV Evt"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('SA ' + Format(Rec."Entry No.") + ' t=' + YesNo(RunTrigger) + ' f=' + Rec.GetFilters());
        if Rec.Mode = 'SUBA' then
            Rec.SetRange("Entry No.", 1);
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('y');
        exit('n');
    end;
}

// A table with no OnDelete trigger and no table extension; only the delete event subscribers of "LT DRV Sub Subs" (62858) run.
table 62857 "LT DRV Sub"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Grp; Integer) { }
        field(4; Mode; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 62858 "LT DRV Sub Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT DRV Sub", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteSub(var Rec: Record "LT DRV Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('SB ' + Format(Rec."Entry No.") + ' t=' + YesNo(RunTrigger) + ' f=' + Rec.GetFilters());
        if Rec.Mode = 'SUBB' then
            Rec.SetRange("Entry No.", Rec."Entry No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT DRV Sub", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteSub(var Rec: Record "LT DRV Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('SA ' + Format(Rec."Entry No.") + ' t=' + YesNo(RunTrigger) + ' f=' + Rec.GetFilters());
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('y');
        exit('n');
    end;
}

// Round 3: a table with TableType = Temporary (every record variable of it is temporary by declaration); its OnDelete logs Rec as
// each DeleteAll(true) row sees it (t: IsTemporary) and changes Rec's view by the row's Mode.
table 62859 "LT DRV TT Row"
{
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Grp; Integer) { }
        field(4; Mode; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT DRV Log";
    begin
        Log.Add('D ' + Format("Entry No.") + ' n=' + Note + ' t=' + Format(IsTemporary()) + ' f=' + GetFilters());
        case Mode of
            'RANGE':
                SetRange("Entry No.", "Entry No.");
            'F19':
                SetFilter("Entry No.", '1..9');
            'CLEAR':
                SetRange("Entry No.");
            else
                exit;
        end;
        Log.Add('A ' + Format("Entry No.") + ' f=' + GetFilters() + ' v=' + GetView());
    end;
}
