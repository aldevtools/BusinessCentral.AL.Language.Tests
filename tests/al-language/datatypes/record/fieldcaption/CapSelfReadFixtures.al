// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects (Caption Class codeunit of the System Application)
// Facts: a CaptionClass subscriber reads the caption it is resolving (aldevtools/BusinessCentral.AL.Runner#8329). One table per reader, one expression each.
// Caption area 55218 belongs to these objects.
// BC versions: 27, 28, 29

// local object: field whose own Rec.FieldCaption is read by the subscriber; read through Rec.
table 55209 "LT CSR Rec"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Value"; Text[30])
        {
            CaptionClass = '55218,SELF1';
            Caption = 'Value';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: the same, read through FieldRef.
table 55210 "LT CSR FieldRef"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Value"; Text[30])
        {
            CaptionClass = '55218,SELF2';
            Caption = 'Value';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: the same, read through a TestPage field.
table 55211 "LT CSR TestPage"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Value"; Text[30])
        {
            CaptionClass = '55218,SELF3';
            Caption = 'Value';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: the same, read through the Field virtual table.
table 55212 "LT CSR FieldTable"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Value"; Text[30])
        {
            CaptionClass = '55218,SELF4';
            Caption = 'Value';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: control, the subscriber reads no caption.
table 55213 "LT CSR Plain"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Value"; Text[30])
        {
            CaptionClass = '55218,PLAIN';
            Caption = 'Value';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: two fields whose subscriber branches read each other.
table 55214 "LT CSR Cycle"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Value"; Text[30])
        {
            CaptionClass = '55218,CYC_A';
            Caption = 'Value';
        }
        field(3; "Other"; Text[30])
        {
            CaptionClass = '55218,CYC_B';
            Caption = 'Other';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: the page caption of the TestPage reader.
page 55215 "LT CSR Page"
{
    PageType = List;
    SourceTable = "LT CSR TestPage";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(V; Rec."Value") { ApplicationArea = All; }
            }
        }
    }
}

// local object: the entries the subscriber leaves, in the order it completes them.
codeunit 55216 "LT CSR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Depth: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Enter(): Integer
    begin
        Depth += 1;
        exit(Depth);
    end;

    procedure Leave()
    begin
        Depth -= 1;
    end;
}

// local object: the subscriber under test. The depth limit of 3 only stops a runaway recursion.
codeunit 55217 "LT CSR Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnAfterCaptionClassResolve', '', false, false)]
    local procedure OnAfterResolve(Language: Integer; CaptionExpression: Text; var Caption: Text)
    var
        Log: Codeunit "LT CSR Log";
        RecRow: Record "LT CSR Rec";
        RefRow: Record "LT CSR FieldRef";
        PageRow: Record "LT CSR TestPage";
        FieldTableRow: Record "LT CSR FieldTable";
        CycleRow: Record "LT CSR Cycle";
        Inner: Text;
    begin
        if not CaptionExpression.StartsWith('55218,') then
            exit;
        if Log.Enter() > 3 then begin
            Log.Add('[deep]');
            Caption := 'deep';
            Log.Leave();
            exit;
        end;
        case CaptionExpression of
            '55218,SELF1':
                Inner := RecRow.FieldCaption("Value");
            '55218,SELF2':
                Inner := RefRow.FieldCaption("Value");
            '55218,SELF3':
                Inner := PageRow.FieldCaption("Value");
            '55218,SELF4':
                Inner := FieldTableRow.FieldCaption("Value");
            '55218,CYC_A':
                Inner := CycleRow.FieldCaption("Other");
            '55218,CYC_B':
                Inner := CycleRow.FieldCaption("Value");
            else
                Inner := 'plain';
        end;
        Caption := 'Sub(' + Inner + ')';
        Log.Add('[sub ' + CaptionExpression + ' inner=' + Inner + ']');
        Log.Leave();
    end;
}
