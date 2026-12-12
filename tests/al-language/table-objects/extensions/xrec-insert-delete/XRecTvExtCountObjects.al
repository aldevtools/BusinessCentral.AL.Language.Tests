// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: none (the test codeunit is in XRecTvExtCountTests.al).
// Objects of XRecTvExtCountTests.al (al-runner issue 10441): "LT DRV TV2" to "LT DRV TV6" (62861-62865), each with 2, 3, 4, 5 and 6
// table extensions of this app that add one field only (62866-62885), whose own OnDelete changes Rec's view by Mode before and
// between Validates of Aux; "LT DRV TV Log" (62886, SingleInstance, used by test codeunit 62887 only).
// local object: the tables' own OnDelete, the number of their field-only extensions and the OnValidate that reads xRec and Rec's
// filters are the thing under test, so the tables and extensions are own objects; the log records them inside the OnValidate.
// Probe: measured on BC 27.5, 28.5 and 29.0 (BC on Linux, the corpus CI leg setup); the facts are in XRecTvExtCountTests.al.
// BC versions: 27, 28, 29

table 62861 "LT DRV TV2"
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
                Log: Codeunit "LT DRV TV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Entry No.", 1);
            'FILTER':
                SetFilter("Entry No.", '1..9');
            'TWICE':
                begin
                    Validate(Aux, 8);
                    SetRange("Entry No.", 1);
                end;
        end;
        Validate(Aux, 9);
    end;
}

tableextension 62866 "LT DRV TV2 E1" extends "LT DRV TV2"
{
    fields
    {
        field(62866; "LT DRV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62867 "LT DRV TV2 E2" extends "LT DRV TV2"
{
    fields
    {
        field(62867; "LT DRV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

table 62862 "LT DRV TV3"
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
                Log: Codeunit "LT DRV TV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Entry No.", 1);
            'FILTER':
                SetFilter("Entry No.", '1..9');
            'TWICE':
                begin
                    Validate(Aux, 8);
                    SetRange("Entry No.", 1);
                end;
        end;
        Validate(Aux, 9);
    end;
}

tableextension 62868 "LT DRV TV3 E1" extends "LT DRV TV3"
{
    fields
    {
        field(62868; "LT DRV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62869 "LT DRV TV3 E2" extends "LT DRV TV3"
{
    fields
    {
        field(62869; "LT DRV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62870 "LT DRV TV3 E3" extends "LT DRV TV3"
{
    fields
    {
        field(62870; "LT DRV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

table 62863 "LT DRV TV4"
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
                Log: Codeunit "LT DRV TV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Entry No.", 1);
            'FILTER':
                SetFilter("Entry No.", '1..9');
            'TWICE':
                begin
                    Validate(Aux, 8);
                    SetRange("Entry No.", 1);
                end;
        end;
        Validate(Aux, 9);
    end;
}

tableextension 62871 "LT DRV TV4 E1" extends "LT DRV TV4"
{
    fields
    {
        field(62871; "LT DRV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62872 "LT DRV TV4 E2" extends "LT DRV TV4"
{
    fields
    {
        field(62872; "LT DRV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62873 "LT DRV TV4 E3" extends "LT DRV TV4"
{
    fields
    {
        field(62873; "LT DRV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62874 "LT DRV TV4 E4" extends "LT DRV TV4"
{
    fields
    {
        field(62874; "LT DRV E4"; Text[30]) { DataClassification = CustomerContent; }
    }
}

table 62864 "LT DRV TV5"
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
                Log: Codeunit "LT DRV TV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Entry No.", 1);
            'FILTER':
                SetFilter("Entry No.", '1..9');
            'TWICE':
                begin
                    Validate(Aux, 8);
                    SetRange("Entry No.", 1);
                end;
        end;
        Validate(Aux, 9);
    end;
}

tableextension 62875 "LT DRV TV5 E1" extends "LT DRV TV5"
{
    fields
    {
        field(62875; "LT DRV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62876 "LT DRV TV5 E2" extends "LT DRV TV5"
{
    fields
    {
        field(62876; "LT DRV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62877 "LT DRV TV5 E3" extends "LT DRV TV5"
{
    fields
    {
        field(62877; "LT DRV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62878 "LT DRV TV5 E4" extends "LT DRV TV5"
{
    fields
    {
        field(62878; "LT DRV E4"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62879 "LT DRV TV5 E5" extends "LT DRV TV5"
{
    fields
    {
        field(62879; "LT DRV E5"; Text[30]) { DataClassification = CustomerContent; }
    }
}

table 62865 "LT DRV TV6"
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
                Log: Codeunit "LT DRV TV Log";
            begin
                Log.Add('V r=' + Note + '/' + Format(Aux) + ' x=' + xRec.Note + '/' + Format(xRec.Aux) + ' xf=' + xRec.GetFilters() +
                  ' rf=' + GetFilters());
            end;
        }
        field(4; Mode; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        Note := 'TRIG';
        case Mode of
            'RANGE':
                SetRange("Entry No.", 1);
            'FILTER':
                SetFilter("Entry No.", '1..9');
            'TWICE':
                begin
                    Validate(Aux, 8);
                    SetRange("Entry No.", 1);
                end;
        end;
        Validate(Aux, 9);
    end;
}

tableextension 62880 "LT DRV TV6 E1" extends "LT DRV TV6"
{
    fields
    {
        field(62880; "LT DRV E1"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62881 "LT DRV TV6 E2" extends "LT DRV TV6"
{
    fields
    {
        field(62881; "LT DRV E2"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62882 "LT DRV TV6 E3" extends "LT DRV TV6"
{
    fields
    {
        field(62882; "LT DRV E3"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62883 "LT DRV TV6 E4" extends "LT DRV TV6"
{
    fields
    {
        field(62883; "LT DRV E4"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62884 "LT DRV TV6 E5" extends "LT DRV TV6"
{
    fields
    {
        field(62884; "LT DRV E5"; Text[30]) { DataClassification = CustomerContent; }
    }
}

tableextension 62885 "LT DRV TV6 E6" extends "LT DRV TV6"
{
    fields
    {
        field(62885; "LT DRV E6"; Text[30]) { DataClassification = CustomerContent; }
    }
}

codeunit 62886 "LT DRV TV Log"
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
