table 93857 "LT Y72 Mask Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Secret; Text[50]) { ExtendedDatatype = Masked; }
        field(3; SecretCode; Code[20]) { ExtendedDatatype = Masked; }
        field(4; Plain; Text[50]) { }
        field(5; TableOnly; Text[50]) { ExtendedDatatype = Masked; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 93853 "LT Y72 Mask Value"
{
    SingleInstance = true;

    var
        Stored: Text;

    procedure Set(Value: Text)
    begin
        Stored := Value;
    end;

    procedure Get(): Text
    begin
        exit(Stored);
    end;
}

page 93858 "LT Y72 Mask Card"
{
    PageType = Card;
    SourceTable = "LT Y72 Mask Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(SecretF; Rec.Secret)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                }
                field(VarF; PwVar)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                }
                field(CodeF; Rec.SecretCode)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                }
                field(PlainF; Rec.Plain)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                }
            }
        }
    }

    var
        PwVar: Text;

    trigger OnAfterGetRecord()
    var
        Holder: Codeunit "LT Y72 Mask Value";
    begin
        PwVar := Holder.Get();
    end;
}
