// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table of XApp A in the probe of the readers of xRec after a whole-record write (main app test XRecWholeWriteReadersTests.al, al-runner issue 6924, runner PR 10478 review round 1): "XA XWR Line"
// (94450), its log "XA XWR Log" (94451, SingleInstance, used only by the test codeunit "LT XWR Tests" and its helper) and the subscriber
// "XA XWR SetTable Sub" (94452). The writers are the ones of "XA XIF Line" (XifXaObjects.al): the OnValidate of Kind copies Rec into
// a Tmp, changes No. and Extra on Tmp and writes the whole record back into Rec: Rec := Tmp with a temporary Tmp (Kind 'T') or a
// normal one (Kind 'N'), Rec := a Variant that holds Tmp (Kind 'V', in a local procedure), Rec.TransferFields(Tmp) (Kind 'F'). For
// Kind 'S' the OnAfterValidateEvent subscriber does RecRef.GetTable(Rec), sets the two fields through FieldRef and
// RecRef.SetTable(Rec). The OnValidate of Plain sets the same two fields on Rec directly (the control without a record write).
// New here: the table procedure ReadX returns the fields of the xRec it sees, and the OnValidate of Aux logs Rec and the xRec it
// sees. The table declares no trigger of its own. The table extension in XApp B logs in all six insert and delete triggers.
// local object: the definition is under test (a field OnValidate with a whole-record write, a table procedure and a field
// OnValidate that read xRec, extended by another app); the log is SingleInstance and owned by one test codeunit.

table 94450 "XA XWR Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Code[20])
        {
            trigger OnValidate()
            var
                TmpT: Record "XA XWR Line" temporary;
                TmpN: Record "XA XWR Line";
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
                        ; // codeunit "XA XWR SetTable Sub" writes Rec in OnAfterValidateEvent
                    else begin
                        TmpN := Rec;
                        TmpN."No." := 'NO-' + Kind;
                        TmpN.Extra := 'EXTRA';
                        Rec := TmpN;
                    end;
                end;
            end;
        }
        field(3; Plain; Code[20])
        {
            trigger OnValidate()
            begin
                "No." := 'NO-' + Plain;
                Extra := 'EXTRA';
            end;
        }
        field(4; "No."; Code[20]) { }
        field(5; Description; Text[50]) { }
        field(6; Extra; Text[30]) { }
        field(7; Aux; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "XA XWR Log";
            begin
                Log.Add('A.V r=' + Format("Entry No.") + '|' + Kind + '|' + Plain + '|' + "No." + '|' + Description + '|' + Extra + '|' + Aux +
                    ' x=' + Format(xRec."Entry No.") + '|' + xRec.Kind + '|' + xRec.Plain + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra + '|' + xRec.Aux);
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    procedure ReadX(): Text
    begin
        exit(Format(xRec."Entry No.") + '|' + xRec.Kind + '|' + xRec.Plain + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra + '|' + xRec.Aux);
    end;

    local procedure AssignFromVariant()
    var
        TmpN: Record "XA XWR Line";
        V: Variant;
    begin
        TmpN := Rec;
        TmpN."No." := 'NO-V';
        TmpN.Extra := 'EXTRA';
        V := TmpN;
        Rec := V;
    end;
}

codeunit 94451 "XA XWR Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        CurrentMode: Text;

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

    procedure SetMode(NewMode: Text)
    begin
        CurrentMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurrentMode);
    end;
}

codeunit 94452 "XA XWR SetTable Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XWR Line", 'OnAfterValidateEvent', 'Kind', false, false)]
    local procedure OnAfterValidateKind(var Rec: Record "XA XWR Line"; var xRec: Record "XA XWR Line"; CurrFieldNo: Integer)
    var
        RecRef: RecordRef;
    begin
        if Rec.Kind <> 'S' then
            exit;
        RecRef.GetTable(Rec);
        RecRef.Field(Rec.FieldNo("No.")).Value := 'NO-S';
        RecRef.Field(Rec.FieldNo(Extra)).Value := 'EXTRA';
        RecRef.SetTable(Rec);
    end;
}
