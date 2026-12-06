// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Objects of XRecOwnValidateTests.al (al-runner issue 10402): six tables whose own OnInsert and OnDelete set Note, call a table
// procedure that reads xRec and validate Aux, whose OnValidate logs Rec and xRec; their table extensions (none, one, two, four and five
// with a field only, one that declares OnBeforeInsert and OnBeforeDelete); a table extension of G/L Budget Entry with a field only and
// one whose OnBeforeInsert sets its own field; a table extension of Job whose OnBeforeInsert sets its own field; "LT XOV Log" (a
// log) and "LT XOV Subs" (OnAfterValidateEvent subscribers on the fields that the own OnInsert or OnDelete of Sales Header,
// Purchase Header, Job, G/L Budget Entry and Bank Acc. Reconciliation Line validate; they log only rows of the probe); "LT XOV ER", a
// table without own OnInsert and OnDelete whose table extension runs their code in OnBeforeInsert and OnBeforeDelete; "LT XOV Lock
// Subs", a subscriber that runs LockTable on G/L Budget Entry's Rec in its OnInsert; "LT XOV TP", whose OnDelete validates with and
// without a procedure first; "LT XOV ES", without own triggers, whose two extensions validate in their delete triggers by Mode.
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
    begin
        if Mode = 'EXTPROC' then begin
            Note := 'TRIG';
            ValidateAuxE1(9);
        end;
    end;

    trigger OnDelete()
    begin
        if Mode = 'EXTONDEL' then begin
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;

    trigger OnAfterDelete()
    begin
        if Mode = 'EXTAFTER' then begin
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
    begin
        if Mode = 'SECOND' then begin
            Note := 'TRIG';
            Validate(Aux, 9);
        end;
    end;
}
