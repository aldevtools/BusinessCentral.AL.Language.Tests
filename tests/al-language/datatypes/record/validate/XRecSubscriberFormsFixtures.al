// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: none; own objects 85123..85141 (XRF Row and its table extension, XRF Child, XRF Log, the subscriber codeunits
//   XRF Subs *, XRF Modify Subs, XRF Card, XRF Help and the three XRF Tests * codeunits)
// local object: the field kinds, the subscriber forms and the callers of the Validate are what is under test.
// singleinstance-shared-on-purpose: XRF Log is the log of every cell; each test resets it first and reads it back before the next one starts
// Probe (al-runner issue 6924, review of runner PR 10433): the xRec that a table procedure and a table extension procedure,
//   called from a subscriber of OnAfterValidateEvent (or OnBeforeValidateEvent) of one field, read. One field per cell kind and
//   subscriber form, so every field has exactly one subscriber. Field kinds: a table extension field without OnValidate trigger
//   (X*), a table extension field with its own empty OnValidate trigger (T*), a base field without trigger (B*). Subscriber forms
//   (R: (var Rec), 2: (var Rec; var xRec), 3: (var Rec; var xRec; CurrFieldNo), each in a codeunit that is not SingleInstance;
//   SR, S2, S3: the same three in a SingleInstance codeunit). A field name ending in B is the OnBeforeValidateEvent of that kind
//   and form. Every cell logs 'A' the subscriber (x= only for forms that declare xRec), 'X' the table procedure and 'E' the
//   table extension procedure as Code:Val/Name/<the validated field> of the xRec and the Rec they see.
// Cells (rows of the tests files, one test per field and record state):
//   - after its own Insert: Validate(Field, Value) from the test codeunit, and Validate(Field) after an assignment (insert1),
//     FieldRef.Validate (fref), the write of a TestPage control (ctrl), a page action (act), a subscriber of OnAfterModifyEvent
//     (modsub) and the same after an earlier Modify() without trigger (modsub2);
//   - a record after Get, never inserted (fresh), temporary, after FindFirst;
//   - after its own Insert and one, two or three Renames of its key (rename1..3), and one Rename of a key a related row of
//     another table points to (rename_rel);
//   - after its own Insert and one or two Modify() calls (ins_modify, ins_modify2); after another variable modified (ins_other_modify)
//     or deleted (ins_other_delete) the stored row, and after an own Modify() that found no row (ins_modfail, `if R.Modify() then;`);
//   - the temporary record after Insert and one, two or three Renames (temp_rename1..3), one or two Modify() calls (temp_modify,
//     temp_modify2) and a Modify() of a row another copy of the temporary table deleted (temp_modfail);
//   - the OnBeforeValidateEvent fields (name ends in B): Validate(Field, Value) and Validate(Field) after Insert.
// Facts (measured on BC 27.5, 28.5 and 29.0, identical): in every cell, for every field kind and subscriber form, the subscriber
//   (when it declares xRec), the table procedure and the table extension procedure read the same xRec: the before-image of the
//   Validate that runs, the record variable as it was when the Validate started (its unsaved assignments, its own key after
//   Renames), not the stored row and not the Rec after the Validate. Validate(Field) after an assignment shows the assigned
//   value in xRec as well. No Insert, Modify, Rename or write of another variable changes that. A Rename to a key that exists
//   raises 'The record in table ... already exists' also in the `if R.Rename(..) then;` form (not a cell).
table 85123 "XRF Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(10; "BR"; Code[20]) { InitValue = 'F0'; }
        field(11; "B2"; Code[20]) { InitValue = 'F0'; }
        field(12; "B3"; Code[20]) { InitValue = 'F0'; }
        field(13; "BSR"; Code[20]) { InitValue = 'F0'; }
        field(14; "BS2"; Code[20]) { InitValue = 'F0'; }
        field(15; "BS3"; Code[20]) { InitValue = 'F0'; }
        field(16; "BRB"; Code[20]) { InitValue = 'F0'; }
        field(17; "B2B"; Code[20]) { InitValue = 'F0'; }
        field(18; "B3B"; Code[20]) { InitValue = 'F0'; }
        field(19; "BSRB"; Code[20]) { InitValue = 'F0'; }
        field(20; "BS2B"; Code[20]) { InitValue = 'F0'; }
        field(21; "BS3B"; Code[20]) { InitValue = 'F0'; }
    }
    keys { key(PK; "Code") { Clustered = true; } }

    procedure ReadX()
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('X', xRec, Rec);
    end;
}

tableextension 85124 "XRF Row Ext" extends "XRF Row"
{
    fields
    {
        field(85400; "XR"; Code[20]) { InitValue = 'F0'; }
        field(85401; "X2"; Code[20]) { InitValue = 'F0'; }
        field(85402; "X3"; Code[20]) { InitValue = 'F0'; }
        field(85403; "XSR"; Code[20]) { InitValue = 'F0'; }
        field(85404; "XS2"; Code[20]) { InitValue = 'F0'; }
        field(85405; "XS3"; Code[20]) { InitValue = 'F0'; }
        field(85406; "XRB"; Code[20]) { InitValue = 'F0'; }
        field(85407; "X2B"; Code[20]) { InitValue = 'F0'; }
        field(85408; "X3B"; Code[20]) { InitValue = 'F0'; }
        field(85409; "XSRB"; Code[20]) { InitValue = 'F0'; }
        field(85410; "XS2B"; Code[20]) { InitValue = 'F0'; }
        field(85411; "XS3B"; Code[20]) { InitValue = 'F0'; }
        field(85412; "TR"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85413; "T2"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85414; "T3"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85415; "TSR"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85416; "TS2"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85417; "TS3"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85418; "TRB"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85419; "T2B"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85420; "T3B"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85421; "TSRB"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85422; "TS2B"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
        field(85423; "TS3B"; Code[20])
        {
            InitValue = 'F0';

            trigger OnValidate()
            begin
            end;
        }
    }

    procedure ReadE()
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('E', xRec, Rec);
    end;
}

table 85125 "XRF Child"
{
    fields { field(1; Parent; Code[20]) { TableRelation = "XRF Row"."Code"; } }
    keys { key(PK; Parent) { Clustered = true; } }
}

codeunit 85126 "XRF Log"
{
    SingleInstance = true;

    var
        Got: Text;
        CurField: Text;
        CurFieldNo: Integer;
        ModifyOn: Boolean;

    procedure Reset(NewField: Text; NewFieldNo: Integer)
    begin
        ModifyOn := false;
        Got := '';
        CurField := NewField;
        CurFieldNo := NewFieldNo;
    end;

    procedure Field(): Text
    begin
        exit(CurField);
    end;

    procedure SetModifyValidates()
    begin
        ModifyOn := true;
    end;

    procedure ModifyValidates(): Boolean
    begin
        exit(ModifyOn);
    end;

    procedure Value(): Text
    begin
        exit(Got);
    end;

    procedure Put(Tag: Text; var XRow: Record "XRF Row"; var Row: Record "XRF Row")
    begin
        Got += Tag + ' x=' + Fmt(XRow) + ' r=' + Fmt(Row) + ';';
    end;

    procedure PutRec(Tag: Text; var Row: Record "XRF Row")
    begin
        Got += Tag + ' r=' + Fmt(Row) + ';';
    end;

    procedure Fmt(Row: Record "XRF Row"): Text
    var
        RR: RecordRef;
    begin
        RR.GetTable(Row);
        exit(Row."Code" + ':' + Row.Val + '/' + Row.Name + '/' + Format(RR.Field(CurFieldNo).Value));
    end;
}

codeunit 85127 "XRF Subs R"
{
    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'XR', false, false)]
    local procedure SubXR(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'XRB', false, false)]
    local procedure SubXRB(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'TR', false, false)]
    local procedure SubTR(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'TRB', false, false)]
    local procedure SubTRB(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'BR', false, false)]
    local procedure SubBR(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'BRB', false, false)]
    local procedure SubBRB(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;
}

codeunit 85128 "XRF Subs 2"
{
    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'X2', false, false)]
    local procedure SubX2(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'X2B', false, false)]
    local procedure SubX2B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'T2', false, false)]
    local procedure SubT2(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'T2B', false, false)]
    local procedure SubT2B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'B2', false, false)]
    local procedure SubB2(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'B2B', false, false)]
    local procedure SubB2B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;
}

codeunit 85129 "XRF Subs 3"
{
    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'X3', false, false)]
    local procedure SubX3(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'X3B', false, false)]
    local procedure SubX3B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'T3', false, false)]
    local procedure SubT3(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'T3B', false, false)]
    local procedure SubT3B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'B3', false, false)]
    local procedure SubB3(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'B3B', false, false)]
    local procedure SubB3B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;
}

codeunit 85130 "XRF Subs SR"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'XSR', false, false)]
    local procedure SubXSR(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'XSRB', false, false)]
    local procedure SubXSRB(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'TSR', false, false)]
    local procedure SubTSR(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'TSRB', false, false)]
    local procedure SubTSRB(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'BSR', false, false)]
    local procedure SubBSR(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'BSRB', false, false)]
    local procedure SubBSRB(var Rec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.PutRec('A', Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;
}

codeunit 85131 "XRF Subs S2"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'XS2', false, false)]
    local procedure SubXS2(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'XS2B', false, false)]
    local procedure SubXS2B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'TS2', false, false)]
    local procedure SubTS2(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'TS2B', false, false)]
    local procedure SubTS2B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'BS2', false, false)]
    local procedure SubBS2(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'BS2B', false, false)]
    local procedure SubBS2B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row")
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;
}

codeunit 85132 "XRF Subs S3"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'XS3', false, false)]
    local procedure SubXS3(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'XS3B', false, false)]
    local procedure SubXS3B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'TS3', false, false)]
    local procedure SubTS3(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'TS3B', false, false)]
    local procedure SubTS3B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterValidateEvent', 'BS3', false, false)]
    local procedure SubBS3(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnBeforeValidateEvent', 'BS3B', false, false)]
    local procedure SubBS3B(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRF Log";
    begin
        Log.Put('A', xRec, Rec);
        Rec.ReadX();
        Rec.ReadE();
    end;
}

// Validates the field the test names in the OnAfterModifyEvent of the table.
codeunit 85133 "XRF Modify Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XRF Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "XRF Row"; var xRec: Record "XRF Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XRF Log";
    begin
        if not Log.ModifyValidates() then
            exit;
        case Log.Field() of
            'XR':
                Rec.Validate("XR", 'f1');
            'X2':
                Rec.Validate("X2", 'f1');
            'X3':
                Rec.Validate("X3", 'f1');
            'XSR':
                Rec.Validate("XSR", 'f1');
            'XS2':
                Rec.Validate("XS2", 'f1');
            'XS3':
                Rec.Validate("XS3", 'f1');
            'TR':
                Rec.Validate("TR", 'f1');
            'T2':
                Rec.Validate("T2", 'f1');
            'T3':
                Rec.Validate("T3", 'f1');
            'TSR':
                Rec.Validate("TSR", 'f1');
            'TS2':
                Rec.Validate("TS2", 'f1');
            'TS3':
                Rec.Validate("TS3", 'f1');
            'BR':
                Rec.Validate("BR", 'f1');
            'B2':
                Rec.Validate("B2", 'f1');
            'B3':
                Rec.Validate("B3", 'f1');
            'BSR':
                Rec.Validate("BSR", 'f1');
            'BS2':
                Rec.Validate("BS2", 'f1');
            'BS3':
                Rec.Validate("BS3", 'f1');
        end;
    end;
}

page 85134 "XRF Card"
{
    PageType = Card;
    SourceTable = "XRF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field("XR"; Rec."XR") { ApplicationArea = All; }
            field("X2"; Rec."X2") { ApplicationArea = All; }
            field("X3"; Rec."X3") { ApplicationArea = All; }
            field("XSR"; Rec."XSR") { ApplicationArea = All; }
            field("XS2"; Rec."XS2") { ApplicationArea = All; }
            field("XS3"; Rec."XS3") { ApplicationArea = All; }
            field("TR"; Rec."TR") { ApplicationArea = All; }
            field("T2"; Rec."T2") { ApplicationArea = All; }
            field("T3"; Rec."T3") { ApplicationArea = All; }
            field("TSR"; Rec."TSR") { ApplicationArea = All; }
            field("TS2"; Rec."TS2") { ApplicationArea = All; }
            field("TS3"; Rec."TS3") { ApplicationArea = All; }
            field("BR"; Rec."BR") { ApplicationArea = All; }
            field("B2"; Rec."B2") { ApplicationArea = All; }
            field("B3"; Rec."B3") { ApplicationArea = All; }
            field("BSR"; Rec."BSR") { ApplicationArea = All; }
            field("BS2"; Rec."BS2") { ApplicationArea = All; }
            field("BS3"; Rec."BS3") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "XRF Log";
                begin
                    case Log.Field() of
                        'XR':
                            Rec.Validate("XR", 'f1');
                        'X2':
                            Rec.Validate("X2", 'f1');
                        'X3':
                            Rec.Validate("X3", 'f1');
                        'XSR':
                            Rec.Validate("XSR", 'f1');
                        'XS2':
                            Rec.Validate("XS2", 'f1');
                        'XS3':
                            Rec.Validate("XS3", 'f1');
                        'TR':
                            Rec.Validate("TR", 'f1');
                        'T2':
                            Rec.Validate("T2", 'f1');
                        'T3':
                            Rec.Validate("T3", 'f1');
                        'TSR':
                            Rec.Validate("TSR", 'f1');
                        'TS2':
                            Rec.Validate("TS2", 'f1');
                        'TS3':
                            Rec.Validate("TS3", 'f1');
                        'BR':
                            Rec.Validate("BR", 'f1');
                        'B2':
                            Rec.Validate("B2", 'f1');
                        'B3':
                            Rec.Validate("B3", 'f1');
                        'BSR':
                            Rec.Validate("BSR", 'f1');
                        'BS2':
                            Rec.Validate("BS2", 'f1');
                        'BS3':
                            Rec.Validate("BS3", 'f1');
                    end;
                end;
            }
        }
    }
}

codeunit 85135 "XRF Help"
{
    var
        Log: Codeunit "XRF Log";

    // The stored row: Val v0, Name n0, the validated fields F0.
    procedure Stored(var R: Record "XRF Row")
    begin
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v0';
        R.Name := 'n0';
        R.Insert();
    end;

    // A record that was never inserted.
    procedure Fresh(var R: Record "XRF Row")
    begin
        R.DeleteAll();
        R.Init();
        R."Code" := 'B';
        R.Val := 'v0';
        R.Name := 'n0';
    end;

    procedure Reset(F: Text; FieldNo: Integer)
    begin
        Log.Reset(F, FieldNo);
    end;

    procedure ModifyValidates()
    begin
        Log.SetModifyValidates();
    end;

    procedure Expect(Want: Text)
    begin
        if Log.Value() <> Want then
            Error('xRec read %1, expected %2', Log.Value(), Want);
    end;
}
