// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Table of XApp A in the xRec probe after Init of a record that got a whole-record assignment (main app test XRecInitFromOtherTests.al,
// al-runner issue 6924): "XA XIF Line" (54104), its log "XA XIF Log" (54107, SingleInstance, used only by the main app's test codeunit
// "LT XIF Tests") and the subscriber "XA XIF SetTable Sub" (54108). The OnValidate of Kind copies Rec into a Tmp, changes No. and Extra on
// Tmp and writes the whole record back into Rec: Rec := Tmp with a temporary Tmp (Kind 'T') or a normal one (Kind 'N'), Rec := a Variant
// that holds Tmp (Kind 'V', in a local procedure), Rec.TransferFields(Tmp) (Kind 'F'). For Kind 'S' the OnAfterValidateEvent subscriber
// does RecRef.GetTable(Rec), sets the two fields through FieldRef and RecRef.SetTable(Rec). The shape of Sales Line: its Type and No.
// OnValidate do TempSalesLine := Rec (that writes TempSalesLine, not Rec); the write into Rec is Rec := Line with Line: Variant in
// GetLineWithCalculatedPrice, which the price calculation of the No. and Quantity validates calls (Kind 'V' here). The OnValidate of Plain
// sets the same two fields on Rec directly (the control without a record write). The table extension in XApp B logs.
// local object: the definition is under test (a field OnValidate with a whole-record write, extended by another app; a subscriber that
// writes Rec through RecordRef.SetTable); the log is SingleInstance and owned by one test codeunit.

table 54104 "XA XIF Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Code[20])
        {
            trigger OnValidate()
            var
                TmpT: Record "XA XIF Line" temporary;
                TmpN: Record "XA XIF Line";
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
                        ; // codeunit "XA XIF SetTable Sub" writes Rec in OnAfterValidateEvent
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
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    local procedure AssignFromVariant()
    var
        TmpN: Record "XA XIF Line";
        V: Variant;
    begin
        TmpN := Rec;
        TmpN."No." := 'NO-V';
        TmpN.Extra := 'EXTRA';
        V := TmpN;
        Rec := V;
    end;
}

codeunit 54107 "XA XIF Log"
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

codeunit 54108 "XA XIF SetTable Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XIF Line", 'OnAfterValidateEvent', 'Kind', false, false)]
    local procedure OnAfterValidateKind(var Rec: Record "XA XIF Line"; var xRec: Record "XA XIF Line"; CurrFieldNo: Integer)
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
