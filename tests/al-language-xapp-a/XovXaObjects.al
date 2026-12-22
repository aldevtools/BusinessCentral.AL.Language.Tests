// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Objects of the xRec probe on a Validate in a DeleteAll(true) row on tables of a dependency app (main app tests
// XRecOwnValidateTests.al, al-runner issue 10402, the shape of a table in one ISV app deleted from another app):
// - "XA XOV Log" (88845), SingleInstance: the log of these tables, read only by "LT XOV Tests".
// - "XA XOV D0", "XA XOV DX", "XA XOV DS" (88846-88848): the main app's "LT XOV T0" in this app. Their own OnDelete sets Note,
//   calls a procedure that reads xRec and validates Aux, whose OnValidate logs Rec and xRec. D0 has no table extension, DX one of
//   the main app ("LT XOV DX E1", 88851), DS one of this app ("XA XOV DS E1", 88849); each extension adds a field only.
// - "XA XOV DR" (88850): no own OnInsert or OnDelete; the main app's extension "LT XOV DR E1" (88852) runs that code in its
//   OnBeforeDelete (the main app's "LT XOV ER" in this app).

codeunit 88845 "XA XOV Log"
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

table 88846 "XA XOV D0"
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
                Log: Codeunit "XA XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "XA XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

table 88847 "XA XOV DX"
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
                Log: Codeunit "XA XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "XA XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

table 88848 "XA XOV DS"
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
                Log: Codeunit "XA XOV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters());
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        ReadX('D');
        Validate(Aux, 9);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "XA XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}

tableextension 88849 "XA XOV DS E1" extends "XA XOV DS"
{
    fields
    {
        field(88849; "XA XOV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

table 88850 "XA XOV DR"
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
                Log: Codeunit "XA XOV Log";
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
        Log: Codeunit "XA XOV Log";
    begin
        Log.Add('P.' + Tag + ' x=' + xRec.Note + '/' + Format(xRec.Aux));
    end;
}
