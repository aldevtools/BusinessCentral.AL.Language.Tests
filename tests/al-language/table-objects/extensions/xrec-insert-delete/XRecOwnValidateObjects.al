// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Objects of XRecOwnValidateTests.al (al-runner issue 10402): six tables whose own OnInsert and OnDelete set Note, call a procedure
// that reads xRec and validate Aux, whose OnValidate logs Rec and xRec; their table extensions (none, one, two, four and five with a
// field only, one that declares OnBeforeInsert and OnBeforeDelete); extensions of G/L Budget Entry (a field only; an OnBeforeInsert
// that sets its own field) and of Job (the latter); "LT XOV Log" and "LT XOV Subs" (OnAfterValidateEvent subscribers on the fields
// that the own OnInsert or OnDelete of Sales Header, Purchase Header, Job, G/L Budget Entry and Bank Acc. Reconciliation Line
// validate, the probe's rows only); "LT XOV ER", without own triggers, whose extension runs that code in OnBeforeInsert and
// OnBeforeDelete; "LT XOV Lock Subs" (LockTable on Rec in G/L Budget Entry's OnInsert); "LT XOV TP", whose OnDelete validates with
// and without a procedure first; "LT XOV EO", "ES", "E3"-"E5", without own triggers, whose one to five extensions validate in delete
// triggers (E3-E5: in any place); "LT XOV EW", whose OnDelete validates nothing and its extension in OnBeforeDelete or OnDelete;
// each delete trigger of ES, EO, EW and E3-E5 that runs logs a tag (<extension>.BD, .OD, .AD; EW's own OnDelete OWN.OD) with Rec's
// Note/Aux as it enters; "LT XOV T3" and "LT XOV T6" (T0's code, three and six field-only extensions); "LT XOV TV" and "LT XOV TV1"
// (no extension, one field-only), whose OnDelete changes Rec's view by Mode before the Validate; "LT XOV TK" (a two-field key; its
// OnDelete filters the second field by Mode before the Validate, for the caller-filter cells); extensions of XApp A's "XA XOV DX"
// (a field only) and "XA XOV DR" (OnBeforeDelete runs ER's code); "LT XOV S0" and "LT XOV S1" (T0's code with a field Sub that
// the own trigger does not write; no extension, one field-only) and "LT XOV Del Subs" (OnBeforeDeleteEvent subscribers of T0, T1,
// TV, TV1, S0, S1 and Sales Header that assign, validate or only read a field of Rec while a test switches them on).
// local object: the tables' own OnInsert and OnDelete, the number of their extensions and the OnValidate that reads xRec are the
// thing under test, so the tables and extensions are own objects; the log and the subscribers record xRec inside those triggers.

table 88794 "LT XOV T0"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

table 88795 "LT XOV T1"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

table 88796 "LT XOV T2"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

table 88797 "LT XOV T4"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

table 88798 "LT XOV T5"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

table 88799 "LT XOV T1D"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

tableextension 88803 "LT XOV T1 E1" extends "LT XOV T1"
{
    fields
    {
        field(88803; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88804 "LT XOV T2 E1" extends "LT XOV T2"
{
    fields
    {
        field(88804; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88805 "LT XOV T2 E2" extends "LT XOV T2"
{
    fields
    {
        field(88805; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88806 "LT XOV T4 E1" extends "LT XOV T4"
{
    fields
    {
        field(88806; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88807 "LT XOV T4 E2" extends "LT XOV T4"
{
    fields
    {
        field(88807; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88808 "LT XOV T4 E3" extends "LT XOV T4"
{
    fields
    {
        field(88808; "LT XOV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88809 "LT XOV T4 E4" extends "LT XOV T4"
{
    fields
    {
        field(88809; "LT XOV E4"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88810 "LT XOV T5 E1" extends "LT XOV T5"
{
    fields
    {
        field(88810; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88811 "LT XOV T5 E2" extends "LT XOV T5"
{
    fields
    {
        field(88811; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88812 "LT XOV T5 E3" extends "LT XOV T5"
{
    fields
    {
        field(88812; "LT XOV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88813 "LT XOV T5 E4" extends "LT XOV T5"
{
    fields
    {
        field(88813; "LT XOV E4"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88814 "LT XOV T5 E5" extends "LT XOV T5"
{
    fields
    {
        field(88814; "LT XOV E5"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88815 "LT XOV T1D E1" extends "LT XOV T1D"
{
    fields
    {
        field(88815; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('E.BI x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('E.BD x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

tableextension 88816 "LT XOV GLBE Field" extends "G/L Budget Entry"
{
    fields
    {
        field(88816; "LT XOV Extra"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88817 "LT XOV GLBE Trig" extends "G/L Budget Entry"
{
    fields
    {
        field(88817; "LT XOV Mark"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeInsert()
    begin
        if "Budget Name" = 'LTXOV' then
            "LT XOV Mark" := 'BEFORE';
    end;
}

tableextension 88818 "LT XOV Job Trig" extends Job
{
    fields
    {
        field(88818; "LT XOV Job Mark"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeInsert()
    begin
        if Description = 'LTXOVJOB' then
            "LT XOV Job Mark" := 'BEFORE';
    end;
}

codeunit 88800 "LT XOV Log"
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

codeunit 88801 "LT XOV Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Location Code', false, false)]
    local procedure SHLocationCode(var Rec: Record "Sales Header"; var xRec: Record "Sales Header")
    var
        Log: Codeunit "LT XOV Log";
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XOV' then
            exit;
        Log.Add('SH.LOC r=' + Rec."No." + '|' + Format(Rec."Order Date" = 0D) + ' x=' + xRec."No." + '|' + xRec."Your Reference" + '|' +
          Format(xRec."Order Date" = 0D) + ' xf=' + xRec.GetFilters());
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Incoming Document Entry No.', false, false)]
    local procedure SHIncomingDoc(var Rec: Record "Sales Header"; var xRec: Record "Sales Header")
    var
        Log: Codeunit "LT XOV Log";
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XOV' then
            exit;
        Log.Add('SH.INC r=' + Rec."No." + '|' + Rec."Applies-to ID" + ' x=' + xRec."No." + '|' + xRec."Applies-to ID" + '|' +
          xRec."Your Reference" + ' xf=' + xRec.GetFilters());
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnAfterValidateEvent', 'Sell-to Customer No.', false, false)]
    local procedure PHSellTo(var Rec: Record "Purchase Header"; var xRec: Record "Purchase Header")
    var
        Log: Codeunit "LT XOV Log";
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XOV' then
            exit;
        Log.Add('PH.SELL r=' + Rec."No." + '|' + Format(Rec."Order Date" = 0D) + ' x=' + xRec."No." + '|' + xRec."Your Reference" + '|' +
          Format(xRec."Order Date" = 0D) + ' xf=' + xRec.GetFilters());
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnAfterValidateEvent', 'Incoming Document Entry No.', false, false)]
    local procedure PHIncomingDoc(var Rec: Record "Purchase Header"; var xRec: Record "Purchase Header")
    var
        Log: Codeunit "LT XOV Log";
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XOV' then
            exit;
        Log.Add('PH.INC r=' + Rec."No." + '|' + Rec."Applies-to ID" + ' x=' + xRec."No." + '|' + xRec."Applies-to ID" + '|' +
          xRec."Your Reference" + ' xf=' + xRec.GetFilters());
    end;

    [EventSubscriber(ObjectType::Table, Database::Job, 'OnAfterValidateEvent', 'WIP Posting Method', false, false)]
    local procedure JobWipPostingMethod(var Rec: Record Job; var xRec: Record Job)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Rec.Description <> 'LTXOVJOB' then
            exit;
        Log.Add('JOB.WPM r=' + Format(Rec."No." <> '') + '|' + Format(Rec."WIP Method" = '') + '|' + Rec."LT XOV Job Mark" +
          ' x=' + xRec."No." + '|' + xRec.Description + '|' + Format(xRec."WIP Method" = '') + '|' +
          Format(xRec."WIP Method" = Rec."WIP Method") + '|' + xRec."LT XOV Job Mark" + ' xf=' + xRec.GetFilters());
    end;

    [EventSubscriber(ObjectType::Table, Database::"G/L Budget Entry", 'OnAfterValidateEvent', 'Dimension Set ID', false, false)]
    local procedure GLBEDimSetId(var Rec: Record "G/L Budget Entry"; var xRec: Record "G/L Budget Entry")
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Rec."Budget Name" <> 'LTXOV' then
            exit;
        Log.Add('GLBE.DIM r=' + Format(Rec."User ID" = '') + '|' + Format(Rec."Last Date Modified" = 0D) + '|' + Rec."LT XOV Mark" +
          ' x=' + Format(xRec."Entry No." = 0) + '|' + xRec.Description + '|' + Format(xRec."User ID" = '') + '|' +
          Format(xRec."Last Date Modified" = 0D) + '|' + xRec."LT XOV Mark" + ' xf=' + xRec.GetFilters());
    end;

    [EventSubscriber(ObjectType::Table, Database::"Bank Acc. Reconciliation Line", 'OnAfterValidateEvent', 'Applied Amount', false, false)]
    local procedure BARLAppliedAmount(var Rec: Record "Bank Acc. Reconciliation Line"; var xRec: Record "Bank Acc. Reconciliation Line")
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Rec."Bank Account No." <> 'LTXOV' then
            exit;
        Log.Add('BARL.AA r=' + Format(Rec."Applied Entries") + ' x=' + Format(xRec."Statement Line No.") + '|' +
          Format(xRec."Statement Amount") + '|' + Format(xRec."Applied Entries") + ' xf=' + xRec.GetFilters());
    end;
}

// No own OnInsert or OnDelete: its table extension's OnBeforeInsert and OnBeforeDelete set Note, call the table procedure and
// validate Aux.
table 88819 "LT XOV ER"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

tableextension 88820 "LT XOV ER E1" extends "LT XOV ER"
{
    fields
    {
        field(88820; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnBeforeDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;
}

// Runs LockTable on the G/L Budget Entry that OnInsert passes to OnInsertOnAfterUpdateDimSets, before OnInsert validates
// Dimension Set ID; only for the probe's row with Description LOCKER.
codeunit 88821 "LT XOV Lock Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"G/L Budget Entry", 'OnInsertOnAfterUpdateDimSets', '', false, false)]
    local procedure GLBELockTable(var TempDimensionSetEntry: Record "Dimension Set Entry" temporary; var GLBudgetEntry: Record "G/L Budget Entry")
    begin
        if (GLBudgetEntry."Budget Name" = 'LTXOV') and (GLBudgetEntry.Description = 'LOCKER') then
            GLBudgetEntry.LockTable();
    end;
}

// No table extension: its own OnDelete sets Note and validates Aux in a procedure it calls (Mode PROC) or directly, with no
// procedure call before (Mode DIRECT).
table 88822 "LT XOV TP"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        if Mode = 'PROC' then
            ValidateAux(9)
        else
            Validate(Aux, 9);
    end;

    procedure ValidateAux(Value: Integer)
    begin
        Validate(Aux, Value);
    end;
}

// No own OnInsert or OnDelete, two table extensions of this app: by the row's Mode, E1 validates Aux in its OnDelete (EXTONDEL),
// in its OnAfterDelete (EXTAFTER) or in a procedure its OnBeforeDelete calls (EXTPROC); E2 in its OnBeforeDelete (SECOND).
table 88823 "LT XOV ES"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 88824 "LT XOV ES E1" extends "LT XOV ES"
{
    fields
    {
        field(88824; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTPROC' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            ValidateAuxE1(9);
        end;
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTONDEL' then begin
            Log.Add('E1.OD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTAFTER' then begin
            Log.Add('E1.AD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    procedure ValidateAuxE1(Value: Integer)
    begin
        Validate(Aux, Value);
    end;
}

tableextension 88825 "LT XOV ES E2" extends "LT XOV ES"
{
    fields
    {
        field(88825; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'SECOND' then begin
            Log.Add('E2.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

// No own OnInsert or OnDelete, one table extension of this app: by the row's Mode, E1 validates Aux in its OnDelete (EXTONDEL),
// in its OnAfterDelete (EXTAFTER) or in a procedure its OnBeforeDelete calls (EXTPROC).
table 88826 "LT XOV EO"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 88827 "LT XOV EO E1" extends "LT XOV EO"
{
    fields
    {
        field(88827; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTPROC' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            ValidateAuxE1(9);
        end;
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTONDEL' then begin
            Log.Add('E1.OD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTAFTER' then begin
            Log.Add('E1.AD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    procedure ValidateAuxE1(Value: Integer)
    begin
        Validate(Aux, Value);
    end;
}

// Its own OnDelete sets Note to OWN and validates nothing; its table extension of this app validates Aux, by the row's Mode, in
// its OnBeforeDelete (EXTBEFORE) or its OnDelete (EXTONDEL).
table 88828 "LT XOV EW"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('OWN.OD r=' + Note + '/' + Format(Aux));
        Note := 'OWN';
    end;
}

tableextension 88829 "LT XOV EW E1" extends "LT XOV EW"
{
    fields
    {
        field(88829; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTBEFORE' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTONDEL' then begin
            Log.Add('E1.OD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

// No own OnInsert or OnDelete, three table extensions of this app, each with a field and an OnBeforeDelete: E1 validates Aux in
// it (and, by Mode, in OnDelete, OnAfterDelete or a procedure), E2 and E3 only under Mode MIDDLE and LAST.
table 88830 "LT XOV E3"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 88831 "LT XOV E3 E1" extends "LT XOV E3"
{
    fields
    {
        field(88831; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = '' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
        if Mode = 'EXTPROC' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            ValidateAuxE1(9);
        end;
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTONDEL' then begin
            Log.Add('E1.OD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTAFTER' then begin
            Log.Add('E1.AD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    procedure ValidateAuxE1(Value: Integer)
    begin
        Validate(Aux, Value);
    end;
}

tableextension 88832 "LT XOV E3 E2" extends "LT XOV E3"
{
    fields
    {
        field(88832; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'MIDDLE' then begin
            Log.Add('E2.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

tableextension 88833 "LT XOV E3 E3" extends "LT XOV E3"
{
    fields
    {
        field(88833; "LT XOV E3"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'LAST' then begin
            Log.Add('E3.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

// No own OnInsert or OnDelete, four table extensions of this app: E1, E2 (Mode MIDDLE) and E4 (Mode LAST) validate Aux in their
// OnBeforeDelete as in "LT XOV E3"; E3 adds a field only.
table 88834 "LT XOV E4"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 88835 "LT XOV E4 E1" extends "LT XOV E4"
{
    fields
    {
        field(88835; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = '' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
        if Mode = 'EXTPROC' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            ValidateAuxE1(9);
        end;
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTONDEL' then begin
            Log.Add('E1.OD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTAFTER' then begin
            Log.Add('E1.AD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    procedure ValidateAuxE1(Value: Integer)
    begin
        Validate(Aux, Value);
    end;
}

tableextension 88836 "LT XOV E4 E2" extends "LT XOV E4"
{
    fields
    {
        field(88836; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'MIDDLE' then begin
            Log.Add('E2.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

tableextension 88837 "LT XOV E4 E3" extends "LT XOV E4"
{
    fields
    {
        field(88837; "LT XOV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88838 "LT XOV E4 E4" extends "LT XOV E4"
{
    fields
    {
        field(88838; "LT XOV E4"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'LAST' then begin
            Log.Add('E4.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

// No own OnInsert or OnDelete, five table extensions of this app: E1, E3 (Mode MIDDLE) and E5 (Mode LAST) validate Aux in their
// OnBeforeDelete as in "LT XOV E3"; E2 and E4 add a field only.
table 88839 "LT XOV E5"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 88840 "LT XOV E5 E1" extends "LT XOV E5"
{
    fields
    {
        field(88840; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = '' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
        if Mode = 'EXTPROC' then begin
            Log.Add('E1.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            ValidateAuxE1(9);
        end;
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTONDEL' then begin
            Log.Add('E1.OD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'EXTAFTER' then begin
            Log.Add('E1.AD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    procedure ValidateAuxE1(Value: Integer)
    begin
        Validate(Aux, Value);
    end;
}

tableextension 88841 "LT XOV E5 E2" extends "LT XOV E5"
{
    fields
    {
        field(88841; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88842 "LT XOV E5 E3" extends "LT XOV E5"
{
    fields
    {
        field(88842; "LT XOV E3"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'MIDDLE' then begin
            Log.Add('E3.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

tableextension 88843 "LT XOV E5 E4" extends "LT XOV E5"
{
    fields
    {
        field(88843; "LT XOV E4"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88844 "LT XOV E5 E5" extends "LT XOV E5"
{
    fields
    {
        field(88844; "LT XOV E5"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Mode = 'LAST' then begin
            Log.Add('E5.BD r=' + Note + '/' + Format(Aux));
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}

// No own OnInsert, no table extension: its own OnDelete changes Rec's filters before it validates Aux, by the row's Mode:
// SetRange("Entry No.", 1) (RANGE), SetFilter("Entry No.", '1..9') (FILTER), or a Validate first and then that SetRange
// (TWICE). The OnValidate also logs Rec's filters (rf=).
table 88853 "LT XOV TV"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Entry No.", 1);
            'FILTER':
                SetFilter("Entry No.", '1..9');
            'TWICE':
                begin
                    Validate(Aux, 8);
                    SetRange("Entry No.", 1);
                end;
        end;
        Validate(Aux, 9);
    end;
}

// "LT XOV TV" with one table extension that adds a field only.
table 88854 "LT XOV TV1"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Entry No.", 1);
            'FILTER':
                SetFilter("Entry No.", '1..9');
            'TWICE':
                begin
                    Validate(Aux, 8);
                    SetRange("Entry No.", 1);
                end;
        end;
        Validate(Aux, 9);
    end;
}

tableextension 88855 "LT XOV TV1 E1" extends "LT XOV TV1"
{
    fields
    {
        field(88855; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

// "LT XOV T0" with three table extensions that add a field only.
table 88856 "LT XOV T3"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

tableextension 88857 "LT XOV T3 E1" extends "LT XOV T3"
{
    fields
    {
        field(88857; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88858 "LT XOV T3 E2" extends "LT XOV T3"
{
    fields
    {
        field(88858; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88859 "LT XOV T3 E3" extends "LT XOV T3"
{
    fields
    {
        field(88859; "LT XOV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

// "LT XOV T0" with six table extensions that add a field only.
table 88860 "LT XOV T6"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'TRIG';
        ReadX('I');
        Validate(Aux, 7);
    end;

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

tableextension 88861 "LT XOV T6 E1" extends "LT XOV T6"
{
    fields
    {
        field(88861; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88862 "LT XOV T6 E2" extends "LT XOV T6"
{
    fields
    {
        field(88862; "LT XOV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88863 "LT XOV T6 E3" extends "LT XOV T6"
{
    fields
    {
        field(88863; "LT XOV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88864 "LT XOV T6 E4" extends "LT XOV T6"
{
    fields
    {
        field(88864; "LT XOV E4"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88865 "LT XOV T6 E5" extends "LT XOV T6"
{
    fields
    {
        field(88865; "LT XOV E5"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 88866 "LT XOV T6 E6" extends "LT XOV T6"
{
    fields
    {
        field(88866; "LT XOV E6"; Text[30]) { DataClassification = CustomerContent; }
    }
}

// This app's extension of XApp A's "XA XOV DX" (XovXaObjects.al): a field only.
tableextension 88851 "LT XOV DX E1" extends "XA XOV DX"
{
    fields
    {
        field(88851; "LT XOV DX E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

// This app's extension of XApp A's "XA XOV DR", which has no own OnInsert or OnDelete: its OnBeforeDelete sets Note, calls
// the table procedure and validates Aux (as "LT XOV ER E1").
tableextension 88852 "LT XOV DR E1" extends "XA XOV DR"
{
    fields
    {
        field(88852; "LT XOV DR E1"; Text[30]) { DataClassification = CustomerContent; }
    }

    trigger OnBeforeDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;
}

// A primary key of two fields, so the caller can filter the field the own OnDelete's SetRange or SetFilter does not write
// (TK_DeleteAll_* in XRecOwnValidateTests.al): RANGE SetRange("Line No.", <this row>), FILTER SetFilter("Line No.", '1..9'),
// then the Validate of Aux, whose OnValidate logs as "LT XOV TV" does.
table 88867 "LT XOV TK"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Doc No."; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(5; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Line No.", "Line No.");
            'FILTER':
                SetFilter("Line No.", '1..9');
        end;
        Validate(Aux, 9);
    end;
}

// T0's OnDelete with a field Sub that the own trigger does not write, for the SB cells: the subscriber of "LT XOV Del Subs"
// assigns or validates Sub, so r= shows whether its write is in Rec at the own trigger's Validate and x= whether xRec has it.
// Sub's OnValidate logs SV; ReadX logs Rec's Sub (r=) beside xRec. No table extension.
table 88869 "LT XOV S0"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + '/' + Sub + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + '/' + xRec.Sub +
                  ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Sub; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('SV r=' + Note + '/' + Format(Aux) + '/' + Sub + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + '/' + xRec.Sub +
                  ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' r=' + Sub + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + '/' + xRec.Sub);
    end;
}

// "LT XOV S0" with one table extension that adds a field only.
table 88872 "LT XOV S1"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Aux; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + '/' + Sub + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + '/' + xRec.Sub +
                  ' xf=' + xRec.GetFilters());
            end;
        }
        field(4; Sub; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XOV Log";
            begin
                Log.Add('SV r=' + Note + '/' + Format(Aux) + '/' + Sub + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + '/' + xRec.Sub +
                  ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XOV Log";
    begin
        Log.Add('P.' + Tag + ' r=' + Sub + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + '/' + xRec.Sub);
    end;
}

tableextension 88873 "LT XOV S1 E1" extends "LT XOV S1"
{
    fields
    {
        field(88873; "LT XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

// OnBeforeDeleteEvent subscribers of "LT XOV T0", "LT XOV T1", "LT XOV TV", "LT XOV TV1", "LT XOV S0", "LT XOV S1" and Sales Header
// (rows XOV.. only) for the SB cells of XRecOwnValidateTests.al. They act only while a test has set Act (SetAct; the test sets it
// back to '' after its DeleteAll): each logs Rec as it gets it (S r=, rf= Rec's filters), then by Act assigns Aux := 5 (S0, S1: Sub
// := SUBS; Sales Header: Your Reference := SUBS) (ASSIGN), validates the same (VALIDATE) or does nothing more (READ). While Act is
// set, SH.YR logs xRec in Your Reference's OnAfterValidateEvent and SH.AD Rec in Sales Header's OnAfterDeleteEvent.
codeunit 88868 "LT XOV Del Subs"
{
    SingleInstance = true;

    var
        Act: Code[10];

    procedure SetAct(NewAct: Code[10])
    begin
        Act := NewAct;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XOV T0", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure T0OnBeforeDeleteEvent(var Rec: Record "LT XOV T0"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Act = '' then
            exit;
        Log.Add('S r=' + Rec.Note + '/' + Format(Rec.Aux) + ' rf=' + Rec.GetFilters());
        case Act of
            'ASSIGN':
                Rec.Aux := 5;
            'VALIDATE':
                Rec.Validate(Aux, 5);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XOV T1", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure T1OnBeforeDeleteEvent(var Rec: Record "LT XOV T1"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Act = '' then
            exit;
        Log.Add('S r=' + Rec.Note + '/' + Format(Rec.Aux) + ' rf=' + Rec.GetFilters());
        case Act of
            'ASSIGN':
                Rec.Aux := 5;
            'VALIDATE':
                Rec.Validate(Aux, 5);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XOV TV", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure TVOnBeforeDeleteEvent(var Rec: Record "LT XOV TV"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Act = '' then
            exit;
        Log.Add('S r=' + Rec.Note + '/' + Format(Rec.Aux) + ' rf=' + Rec.GetFilters());
        case Act of
            'ASSIGN':
                Rec.Aux := 5;
            'VALIDATE':
                Rec.Validate(Aux, 5);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XOV TV1", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure TV1OnBeforeDeleteEvent(var Rec: Record "LT XOV TV1"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Act = '' then
            exit;
        Log.Add('S r=' + Rec.Note + '/' + Format(Rec.Aux) + ' rf=' + Rec.GetFilters());
        case Act of
            'ASSIGN':
                Rec.Aux := 5;
            'VALIDATE':
                Rec.Validate(Aux, 5);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XOV S0", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure S0OnBeforeDeleteEvent(var Rec: Record "LT XOV S0"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Act = '' then
            exit;
        Log.Add('S r=' + Rec.Note + '/' + Format(Rec.Aux) + '/' + Rec.Sub + ' rf=' + Rec.GetFilters());
        case Act of
            'ASSIGN':
                Rec.Sub := 'SUBS';
            'VALIDATE':
                Rec.Validate(Sub, 'SUBS');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XOV S1", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure S1OnBeforeDeleteEvent(var Rec: Record "LT XOV S1"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if Act = '' then
            exit;
        Log.Add('S r=' + Rec.Note + '/' + Format(Rec.Aux) + '/' + Rec.Sub + ' rf=' + Rec.GetFilters());
        case Act of
            'ASSIGN':
                Rec.Sub := 'SUBS';
            'VALIDATE':
                Rec.Validate(Sub, 'SUBS');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SHOnBeforeDeleteEvent(var Rec: Record "Sales Header"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if (Act = '') or (CopyStr(Rec."No.", 1, 3) <> 'XOV') then
            exit;
        Log.Add('SH.S r=' + Rec."No." + '|' + Rec."Your Reference" + ' rf=' + Rec.GetFilters());
        case Act of
            'ASSIGN':
                Rec."Your Reference" := 'SUBS';
            'VALIDATE':
                Rec.Validate("Your Reference", 'SUBS');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Your Reference', false, false)]
    local procedure SHYourReference(var Rec: Record "Sales Header"; var xRec: Record "Sales Header")
    var
        Log: Codeunit "LT XOV Log";
    begin
        if (Act = '') or (CopyStr(Rec."No.", 1, 3) <> 'XOV') then
            exit;
        Log.Add('SH.YR r=' + Rec."No." + '|' + Rec."Your Reference" + ' x=' + xRec."No." + '|' + xRec."Applies-to ID" + '|' +
          xRec."Your Reference" + ' xf=' + xRec.GetFilters());
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SHOnAfterDeleteEvent(var Rec: Record "Sales Header"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XOV Log";
    begin
        if (Act = '') or (CopyStr(Rec."No.", 1, 3) <> 'XOV') then
            exit;
        Log.Add('SH.AD r=' + Rec."No." + '|' + Rec."Your Reference");
    end;
}
