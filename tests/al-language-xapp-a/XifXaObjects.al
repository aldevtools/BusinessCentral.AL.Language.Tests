// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Table of XApp A in the xRec probe after Init of a record that got a whole-record assignment (main app test XRecInitFromOtherTests.al,
// al-runner issue 6924): "XA XIF Line" (54106) and its log "XA XIF Log" (54107, SingleInstance, used only by the main app's test codeunit
// "LT XIF Tests"). The OnValidate of Kind does Tmp := Rec, changes No. and Extra on Tmp and then Rec := Tmp, with a
// temporary Tmp when Kind is 'T' and a normal one otherwise (the shape of the Type and No. OnValidate of Sales Line with TempSalesLine). The
// OnValidate of Plain sets the same two fields on Rec directly (the control without a record assignment). The table extension in XApp B logs.
// local object: the definition is under test (a field OnValidate with a whole-record assignment, extended by another app); the log is
// SingleInstance and owned by one test codeunit.

table 54106 "XA XIF Line"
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
                if Kind = 'T' then begin
                    TmpT := Rec;
                    TmpT."No." := 'NO-' + Kind;
                    TmpT.Extra := 'EXTRA';
                    Rec := TmpT;
                end else begin
                    TmpN := Rec;
                    TmpN."No." := 'NO-' + Kind;
                    TmpN.Extra := 'EXTRA';
                    Rec := TmpN;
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
