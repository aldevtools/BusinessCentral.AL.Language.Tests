// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures of NewHeaderControlSetValueTests.al (al-runner issue 11887).
// local object: the page shape (page type, DelayedInsert, header controls on a page variable and on a global record field, their
// OnValidate and Editable, the row triggers and an OnNewRecord that changes both values) is what is under test.

table 71002 "TP HdrSet Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 71003 "TP HdrSet Total"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 71061 "TP HdrSet List"
{
    PageType = List;
    SourceTable = "TP HdrSet Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(VarCtl; Total)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('VV:' + Format(Total));
                    end;
                }
                field(RecCtl; Tot.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('VR:' + Format(Tot.Qty));
                    end;
                }
                field(RoCtl; Tot.Qty)
                {
                    ApplicationArea = All;
                    Editable = false;

                    trigger OnValidate()
                    begin
                        Log.Add('VO:' + Format(Tot.Qty));
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        Total := 10;
        Tot.Qty := 10;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W');
        if Log.GetMoveOnNewRecord() then begin
            Total += 1;
            Tot.Qty += 1;
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Rec."No.");
    end;

    var
        Tot: Record "TP HdrSet Total";
        Log: Codeunit "TP HdrSet Log";
        Total: Decimal;
}

page 71063 "TP HdrSet Worksheet"
{
    PageType = Worksheet;
    SourceTable = "TP HdrSet Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(VarCtl; Total)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('VV:' + Format(Total));
                    end;
                }
                field(RecCtl; Tot.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('VR:' + Format(Tot.Qty));
                    end;
                }
                field(RoCtl; Tot.Qty)
                {
                    ApplicationArea = All;
                    Editable = false;

                    trigger OnValidate()
                    begin
                        Log.Add('VO:' + Format(Tot.Qty));
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        Total := 10;
        Tot.Qty := 10;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W');
        if Log.GetMoveOnNewRecord() then begin
            Total += 1;
            Tot.Qty += 1;
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Rec."No.");
    end;

    var
        Tot: Record "TP HdrSet Total";
        Log: Codeunit "TP HdrSet Log";
        Total: Decimal;
}

codeunit 71039 "TP HdrSet Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        MoveOnNewRecord: Boolean;

    procedure Start(NewMoveOnNewRecord: Boolean)
    begin
        Entries := '';
        MoveOnNewRecord := NewMoveOnNewRecord;
    end;

    procedure GetMoveOnNewRecord(): Boolean
    begin
        exit(MoveOnNewRecord);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}
