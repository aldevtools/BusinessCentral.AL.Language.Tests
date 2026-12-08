// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Objects of XApp A in the xRec probe after a whole-record write inside a nested Validate (main app tests XRecNestedValidate*Tests.al, al-runner
//   issue 10482, following corpus PR 1949): per layout a table with the fields Entry No., Kind, No., Description, Extra and Outer (the OnValidate of
//   Outer calls Validate(Kind, Outer)), the OnValidate of Kind (a whole-record write per Kind: T Rec := temporary copy, N Rec := normal copy,
//   V Rec := Variant, F TransferFields, S RecordRef.SetTable in the trigger, SS RecordRef.SetTable in an OnAfterValidateEvent subscriber, G
//   Page.SetRecord and Page.GetRecord on a page variable, P plain field writes as control), a page for G, the log and the subscriber. Layout Other:
//   the table extension is in XApp B. Layout Same: the table extension and its reader are in XApp A.
// local object: the definition is under test (a field OnValidate that writes the whole record, called by another field's OnValidate; a table
//   extension trigger that reads xRec); the log is SingleInstance and owned by one test codeunit.

table 54060 "XA XNV Other Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Code[20])
        {
            trigger OnValidate()
            var
                TmpT: Record "XA XNV Other Line" temporary;
                TmpN: Record "XA XNV Other Line";
                Pg: Page "XA XNV Other Card";
                RecRef: RecordRef;
            begin
                case Kind of
                    'T':
                        begin
                            TmpT := Rec;
                            TmpT."No." := 'NO-' + Kind;
                            TmpT.Extra := 'EXTRA';
                            Rec := TmpT;
                        end;
                    'V':
                        AssignFromVariant();
                    'F':
                        begin
                            TmpN := Rec;
                            TmpN."No." := 'NO-' + Kind;
                            TmpN.Extra := 'EXTRA';
                            Rec.TransferFields(TmpN);
                        end;
                    'S':
                        begin
                            RecRef.GetTable(Rec);
                            RecRef.Field(FieldNo("No.")).Value := 'NO-' + Kind;
                            RecRef.Field(FieldNo(Extra)).Value := 'EXTRA';
                            RecRef.SetTable(Rec);
                        end;
                    'SS':
                        ; // codeunit "XA XNV Other Sub" writes Rec in OnAfterValidateEvent
                    'G':
                        begin
                            TmpN := Rec;
                            TmpN."No." := 'NO-' + Kind;
                            TmpN.Extra := 'EXTRA';
                            Pg.SetRecord(TmpN);
                            Pg.GetRecord(Rec);
                        end;
                    'P':
                        begin
                            "No." := 'NO-' + Kind;
                            Extra := 'EXTRA';
                        end;
                    else begin
                        TmpN := Rec;
                        TmpN."No." := 'NO-' + Kind;
                        TmpN.Extra := 'EXTRA';
                        Rec := TmpN;
                    end;
                end;
            end;
        }
        field(4; "No."; Code[20]) { }
        field(5; Description; Text[50]) { }
        field(6; Extra; Text[30]) { }
        field(7; Outer; Code[20])
        {
            trigger OnValidate()
            begin
                Validate(Kind, Outer);
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    local procedure AssignFromVariant()
    var
        TmpN: Record "XA XNV Other Line";
        V: Variant;
    begin
        TmpN := Rec;
        TmpN."No." := 'NO-V';
        TmpN.Extra := 'EXTRA';
        V := TmpN;
        Rec := V;
    end;
}

page 54072 "XA XNV Other Card"
{
    PageType = Card;
    SourceTable = "XA XNV Other Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { }
            field("No."; Rec."No.") { }
        }
    }
}

table 54064 "XA XNV Same Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Code[20])
        {
            trigger OnValidate()
            var
                TmpT: Record "XA XNV Same Line" temporary;
                TmpN: Record "XA XNV Same Line";
                Pg: Page "XA XNV Same Card";
                RecRef: RecordRef;
            begin
                case Kind of
                    'T':
                        begin
                            TmpT := Rec;
                            TmpT."No." := 'NO-' + Kind;
                            TmpT.Extra := 'EXTRA';
                            Rec := TmpT;
                        end;
                    'V':
                        AssignFromVariant();
                    'F':
                        begin
                            TmpN := Rec;
                            TmpN."No." := 'NO-' + Kind;
                            TmpN.Extra := 'EXTRA';
                            Rec.TransferFields(TmpN);
                        end;
                    'S':
                        begin
                            RecRef.GetTable(Rec);
                            RecRef.Field(FieldNo("No.")).Value := 'NO-' + Kind;
                            RecRef.Field(FieldNo(Extra)).Value := 'EXTRA';
                            RecRef.SetTable(Rec);
                        end;
                    'SS':
                        ; // codeunit "XA XNV Same Sub" writes Rec in OnAfterValidateEvent
                    'G':
                        begin
                            TmpN := Rec;
                            TmpN."No." := 'NO-' + Kind;
                            TmpN.Extra := 'EXTRA';
                            Pg.SetRecord(TmpN);
                            Pg.GetRecord(Rec);
                        end;
                    'P':
                        begin
                            "No." := 'NO-' + Kind;
                            Extra := 'EXTRA';
                        end;
                    else begin
                        TmpN := Rec;
                        TmpN."No." := 'NO-' + Kind;
                        TmpN.Extra := 'EXTRA';
                        Rec := TmpN;
                    end;
                end;
            end;
        }
        field(4; "No."; Code[20]) { }
        field(5; Description; Text[50]) { }
        field(6; Extra; Text[30]) { }
        field(7; Outer; Code[20])
        {
            trigger OnValidate()
            begin
                Validate(Kind, Outer);
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    local procedure AssignFromVariant()
    var
        TmpN: Record "XA XNV Same Line";
        V: Variant;
    begin
        TmpN := Rec;
        TmpN."No." := 'NO-V';
        TmpN.Extra := 'EXTRA';
        V := TmpN;
        Rec := V;
    end;
}

page 54073 "XA XNV Same Card"
{
    PageType = Card;
    SourceTable = "XA XNV Same Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { }
            field("No."; Rec."No.") { }
        }
    }
}

tableextension 54068 "XA XNV Same Ext" extends "XA XNV Same Line"
{
    trigger OnInsert()
    begin
        LogTrigger('B.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.D');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XNV Same Log";
        Reader: Codeunit "XA XNV Same Reader";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Outer + '|' + Kind + '|' + "No." + '|' + Description + '|' + Extra +
            ' x=' + Format(xRec."Entry No.") + '|' + xRec.Outer + '|' + xRec.Kind + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra +
            ' v=' + Reader.ReadByValue(xRec));
    end;
}

codeunit 54061 "XA XNV Other Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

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
        exit(Lines.Get(Index));
    end;

    procedure Reset()
    begin
        Clear(Lines);
    end;
}

codeunit 54062 "XA XNV Other Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XNV Other Line", 'OnAfterValidateEvent', 'Kind', false, false)]
    local procedure OnAfterValidateKind(var Rec: Record "XA XNV Other Line"; var xRec: Record "XA XNV Other Line"; CurrFieldNo: Integer)
    var
        RecRef: RecordRef;
    begin
        if Rec.Kind <> 'SS' then
            exit;
        RecRef.GetTable(Rec);
        RecRef.Field(Rec.FieldNo("No.")).Value := 'NO-SS';
        RecRef.Field(Rec.FieldNo(Extra)).Value := 'EXTRA';
        RecRef.SetTable(Rec);
    end;
}

codeunit 54069 "XA XNV Same Reader"
{
    procedure ReadByValue(XRecByValue: Record "XA XNV Same Line"): Text
    begin
        exit(Format(XRecByValue."Entry No.") + '|' + XRecByValue.Outer + '|' + XRecByValue.Kind + '|' + XRecByValue."No." + '|' +
            XRecByValue.Description + '|' + XRecByValue.Extra);
    end;
}

codeunit 54065 "XA XNV Same Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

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
        exit(Lines.Get(Index));
    end;

    procedure Reset()
    begin
        Clear(Lines);
    end;
}

codeunit 54066 "XA XNV Same Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XNV Same Line", 'OnAfterValidateEvent', 'Kind', false, false)]
    local procedure OnAfterValidateKind(var Rec: Record "XA XNV Same Line"; var xRec: Record "XA XNV Same Line"; CurrFieldNo: Integer)
    var
        RecRef: RecordRef;
    begin
        if Rec.Kind <> 'SS' then
            exit;
        RecRef.GetTable(Rec);
        RecRef.Field(Rec.FieldNo("No.")).Value := 'NO-SS';
        RecRef.Field(Rec.FieldNo(Extra)).Value := 'EXTRA';
        RecRef.SetTable(Rec);
    end;
}
