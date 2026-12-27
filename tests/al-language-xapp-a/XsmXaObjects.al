// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of the xRec probe on Microsoft tables and tables with many extensions (main app test XRecMsTablesTests.al, al-runner issue 6924): XApp A holds
// - "XA XSM Many8" (54100) and "XA XSM Many10" (54101): tables that eight and ten table extensions extend (two, two, two, two and three, two, two, three from XApp B, C, D and the main app);
// - "XA XSM Own" (54102): a table whose own OnInsert and OnDelete run one record method on Rec, chosen by the mode, and log Rec and xRec before and after it;
// - "XA XSM Parent" (54103): a table whose OnInsert and OnDelete insert and delete a Location;
// - "XA XSM Log" (54104, SingleInstance): the log; used only by the main app's test codeunit "LT XSM Tests";
// - "XA XSM Mode" (54106, SingleInstance): the mode that the triggers and subscribers read. It is apart from the log, so a subscriber
//   that runs in every test shares no state with a log;
// - "XA XSM Events" (54105): an integration event the main app subscribes to.

table 54100 "XA XSM Many8"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        LogTable('T8.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T8.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

table 54101 "XA XSM Many10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        LogTable('T10.I');
    end;

    trigger OnDelete()
    begin
        LogTable('T10.D');
    end;

    local procedure LogTable(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

table 54102 "XA XSM Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Aux; Text[30]) { }
        field(4; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("XA XSM Own");
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        RunMode('OI');
    end;

    trigger OnDelete()
    begin
        RunMode('OD');
    end;

    local procedure RunMode(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
        XsmMode: Codeunit "XA XSM Mode";
    begin
        Log.Add(Tag + '.pre r=' + Format("Entry No.") + '|' + Name + '|' + Aux + ' x=' + ReadXRec());
        case XsmMode.GetMode() of
            'validate':
                Validate(Aux, 'AUXV');
            'testfield':
                TestField(Name);
            'getfilter':
                Log.Add(Tag + '.gf=' + GetFilter("Entry No."));
            'locktable':
                LockTable();
            'calcfields':
                CalcFields(Cnt);
            'getother':
                Get(900);
            'modify':
                Modify();
            'setrange':
                SetRange(Name, 'zz');
            'ownproc':
                Log.Add(Tag + '.rp=' + ReadXRec());
        end;
        Log.Add(Tag + '.post r=' + Format("Entry No.") + '|' + Name + '|' + Aux + ' x=' + ReadXRec());
    end;

    procedure ReadXRec(): Text
    begin
        exit(Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Aux);
    end;
}

table 54103 "XA XSM Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Loc: Record Location;
    begin
        Loc.Init();
        Loc.Code := 'XSMP';
        Loc.Validate(Loc.Name, 'CALLER');
        Loc.Insert(true);
    end;

    trigger OnDelete()
    var
        Loc: Record Location;
    begin
        Loc.Get('XSMP');
        Loc.Delete(true);
    end;
}

codeunit 54104 "XA XSM Log"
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

codeunit 54106 "XA XSM Mode"
{
    SingleInstance = true;

    var
        Mode: Text;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;
}

codeunit 54105 "XA XSM Events"
{
    [IntegrationEvent(false, false)]
    procedure OnXsmRaised(Kind: Text)
    begin
    end;

    procedure Raise(Kind: Text)
    begin
        OnXsmRaised(Kind);
    end;
}

// singleinstance-shared-on-purpose: the log and the mode of the xRec trigger probes, written and read by more than one test codeunit; every test resets them before it uses them.
