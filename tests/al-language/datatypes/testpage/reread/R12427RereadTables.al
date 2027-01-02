// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: none
// Probe: al-runner issues 12426-12429. Tables, the row-writing helper and the trigger log of the TestPage reread tests
//   (R12427Reread.al, R12429AssistEdit.al). No tests here.
// BC versions: 27, 28, 29

table 87770 "RR Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Txt; Text[30]) { }
        field(3; Other; Text[30]) { }
        field(4; Done; Boolean) { }
        field(5; Members; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("RR Member" where(Owner = field("No.")));
            Editable = false;
        }
    }
    keys { key(PK; "No.") { } }

    procedure UpTxt(): Text
    begin
        exit('f:' + Txt);
    end;

    procedure SetAss()
    var
        Change: Codeunit "RR Change";
    begin
        Txt := 'ass';
        Done := true;
        Modify();
        Change.AddMember("No.");
    end;

    procedure MemCount(): Integer
    var
        Member: Record "RR Member";
    begin
        Member.SetRange(Owner, "No.");
        exit(Member.Count());
    end;
}

table 87771 "RR Member"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Owner; Code[10]) { }
    }
    keys { key(PK; "Entry No.") { } }
}

table 93922 "RR Line"
{
    fields
    {
        field(1; Owner; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Txt; Text[30]) { }
    }
    keys { key(PK; Owner, "Line No.") { } }
}

codeunit 87772 "RR Log"
{
    SingleInstance = true;

    var
        Buf: Text;
        Inst: Integer;
        Mode: Integer;
        Upd: Integer;

    procedure Reset()
    begin
        Buf := '';
        Inst := 0;
        Mode := 0;
        Upd := 0;
    end;

    procedure NextInst(): Integer
    begin
        Inst += 1;
        exit(Inst);
    end;

    procedure Add(T: Text)
    begin
        if StrLen(Buf) < 500 then
            Buf += T + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Buf;
        Buf := '';
    end;

    procedure SetAssist(NewMode: Integer; NewUpd: Integer)
    begin
        Mode := NewMode;
        Upd := NewUpd;
    end;

    procedure AssistMode(): Integer
    begin
        exit(Mode);
    end;

    procedure AssistUpd(): Integer
    begin
        exit(Upd);
    end;
}

codeunit 87771 "RR Change"
{
    // writes the stored row, and adds one member
    procedure Change(No: Code[10]; NewTxt: Text[30])
    var
        Row: Record "RR Row";
    begin
        Row.Get(No);
        Row.Txt := NewTxt;
        Row.Done := true;
        Row.Modify();
        AddMember(No);
    end;

    procedure AddMember(No: Code[10])
    var
        Member: Record "RR Member";
    begin
        Member.Owner := No;
        Member.Insert();
    end;
}
