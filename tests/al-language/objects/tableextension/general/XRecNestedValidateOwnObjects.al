// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Objects of the main app in the xRec probe after a whole-record write inside a nested Validate (test codeunit "LT XNV Own Tests", al-runner issue 10482):
//   the same table, page, table extension, reader, log and subscriber as in XApp A, here all in the app of the test codeunit (layout Own).
// local object: the definition is under test (a field OnValidate that writes the whole record, called by another field's OnValidate; a table
//   extension trigger that reads xRec); the log is SingleInstance and owned by one test codeunit.

table 54180 "LT XNV Own Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Code[20])
        {
            trigger OnValidate()
            var
                TmpT: Record "LT XNV Own Line" temporary;
                TmpN: Record "LT XNV Own Line";
                Pg: Page "LT XNV Own Card";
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
                        ; // codeunit "LT XNV Own Sub" writes Rec in OnAfterValidateEvent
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
        TmpN: Record "LT XNV Own Line";
        V: Variant;
    begin
        TmpN := Rec;
        TmpN."No." := 'NO-V';
        TmpN.Extra := 'EXTRA';
        V := TmpN;
        Rec := V;
    end;
}

page 54183 "LT XNV Own Card"
{
    PageType = Card;
    SourceTable = "LT XNV Own Line";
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

tableextension 54184 "LT XNV Own Ext" extends "LT XNV Own Line"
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
        Log: Codeunit "LT XNV Own Log";
        Reader: Codeunit "LT XNV Own Reader";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Outer + '|' + Kind + '|' + "No." + '|' + Description + '|' + Extra +
            ' x=' + Format(xRec."Entry No.") + '|' + xRec.Outer + '|' + xRec.Kind + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra +
            ' v=' + Reader.ReadByValue(xRec));
    end;
}

codeunit 54185 "LT XNV Own Reader"
{
    procedure ReadByValue(XRecByValue: Record "LT XNV Own Line"): Text
    begin
        exit(Format(XRecByValue."Entry No.") + '|' + XRecByValue.Outer + '|' + XRecByValue.Kind + '|' + XRecByValue."No." + '|' +
            XRecByValue.Description + '|' + XRecByValue.Extra);
    end;
}

codeunit 54181 "LT XNV Own Log"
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

codeunit 54182 "LT XNV Own Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XNV Own Line", 'OnAfterValidateEvent', 'Kind', false, false)]
    local procedure OnAfterValidateKind(var Rec: Record "LT XNV Own Line"; var xRec: Record "LT XNV Own Line"; CurrFieldNo: Integer)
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
