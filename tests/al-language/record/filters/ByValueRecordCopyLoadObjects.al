// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// BC versions: 27, 28, 29
// local object: each object is under test (the record is passed by value by and to these objects and events)
// Fixtures used: none; objects 79701 (report, page), 79707..79708 (tables), 79728..79734 (codeunits)
// The objects of ByValueRecordCopyLoad.al.

table 79707 "BVRL Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Cat; Integer) { }
        field(5; Total; Integer) { FieldClass = FlowField; CalcFormula = count("BVRL Row"); }
    }
    keys { key(PK; Id) { Clustered = true; } key(Q; Qty, Cat) { } }

    /// A caller of this kind of object hands the record on by value to a procedure of each kind of object.
    procedure Hand(var Row: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Take := Taker;
        if Log.AsksLoad() then begin
            Log.At('cu');
            Taker.TakeLoad(Row);
            Log.At('ifc');
            Take.TakeLoad(Row);
            Log.At('tab');
            Other.TakeLoad(Row);
            Log.At('rep');
            Rep.TakeLoad(Row);
            Log.At('pag');
            Pag.TakeLoad(Row);
        end else begin
            Log.At('cu');
            Taker.TakeLook(Row);
            Log.At('ifc');
            Take.TakeLook(Row);
            Log.At('tab');
            Other.TakeLook(Row);
            Log.At('rep');
            Rep.TakeLook(Row);
            Log.At('pag');
            Pag.TakeLook(Row);
        end;
    end;

    procedure TakeLoad(R: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
    begin
        Log.Load(R);
    end;

    procedure TakeLook(R: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
    begin
        Log.Look(R);
    end;
}

table 79708 "BVRL Other"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }

    /// A caller of this kind of object hands the record on by value to a procedure of each kind of object.
    procedure Hand(var Row: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Take := Taker;
        if Log.AsksLoad() then begin
            Log.At('cu');
            Taker.TakeLoad(Row);
            Log.At('ifc');
            Take.TakeLoad(Row);
            Log.At('tab');
            Other.TakeLoad(Row);
            Log.At('rep');
            Rep.TakeLoad(Row);
            Log.At('pag');
            Pag.TakeLoad(Row);
        end else begin
            Log.At('cu');
            Taker.TakeLook(Row);
            Log.At('ifc');
            Take.TakeLook(Row);
            Log.At('tab');
            Other.TakeLook(Row);
            Log.At('rep');
            Rep.TakeLook(Row);
            Log.At('pag');
            Pag.TakeLook(Row);
        end;
    end;
}

codeunit 79728 "BVRL Log"
{
    SingleInstance = true;

    var
        Slot: Text;
        Last: Text;
        Lines: Text;
        Mode: Integer;
        LoadAsked: Boolean;

    procedure Start(NewMode: Integer; NewLoadAsked: Boolean)
    begin
        Slot := '';
        Last := '';
        Lines := '';
        Mode := NewMode;
        LoadAsked := NewLoadAsked;
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure SetMode(NewMode: Integer)
    begin
        Mode := NewMode;
    end;

    procedure AsksLoad(): Boolean
    begin
        exit(LoadAsked);
    end;

    procedure At(NewSlot: Text)
    begin
        Slot := NewSlot;
    end;

    /// One entry per callee; `=` says that it saw what the callee before it saw.
    procedure Add(Value: Text)
    begin
        if Value = Last then
            Lines += ' ' + Slot + '='
        else
            Lines += ' ' + Slot + ':' + Value;
        Last := Value;
    end;

    procedure Part()
    begin
        Lines += ' |';
        Last := '';
    end;

    procedure All(): Text
    begin
        exit(DelChr(Lines, '<', ' '));
    end;

    /// Whether Txt is loaded: as handed (h), after a Get of another row (g), after FindSet (f) and Next (n). Mode 1 gets last.
    procedure Load(var R: Record "BVRL Row")
    var
        T: Text;
    begin
        T := 'h' + YesNo(R);
        if Mode = 0 then begin
            R.Get(2);
            T += ' g' + YesNo(R);
        end;
        if R.FindSet() then;
        T += ' f' + YesNo(R);
        if R.Next() <> 0 then;
        T += ' n' + YesNo(R);
        if Mode = 1 then begin
            R.Get(2);
            T += ' g' + YesNo(R);
        end;
        Add('[' + T + ' ' + R.Txt + ']');
    end;

    local procedure YesNo(var R: Record "BVRL Row"): Text
    begin
        if R.AreFieldsLoaded(R.Txt) then
            exit('+');
        exit('-');
    end;

    /// The view of the copy, and the rows it reads in their order.
    procedure Look(var R: Record "BVRL Row")
    var
        T: Text;
    begin
        T := StrSubstNo('id=%1 tmp=%2 grp=%3 key=%4', R.Id, R.IsTemporary(), R.FilterGroup(), R.CurrentKey());
        T += StrSubstNo(' asc=%1 mo=%2 mk=%3 iso=%4', R.Ascending(), R.MarkedOnly(), R.Mark(), R.ReadIsolation());
        R.FilterGroup(0);
        T += StrSubstNo(' f0={%1}', R.GetFilters());
        R.FilterGroup(2);
        T += StrSubstNo(' f2={%1}', R.GetFilters());
        R.FilterGroup(4);
        T += StrSubstNo(' f4={%1}', R.GetFilters());
        R.FilterGroup(0);
        T += ' ld' + YesNo(R) + ' rows=';
        if R.FindSet() then
            repeat
                T += Format(R.Id);
            until R.Next() = 0;
        Add('[' + T + YesNo(R) + ']');
    end;
}

interface "BVRL Take"
{
    procedure TakeLoad(R: Record "BVRL Row");
    procedure TakeLook(R: Record "BVRL Row");
}

codeunit 79729 "BVRL Taker" implements "BVRL Take"
{
    var
        Log: Codeunit "BVRL Log";

    procedure TakeLoad(R: Record "BVRL Row")
    begin
        Log.Load(R);
    end;

    procedure TakeLook(R: Record "BVRL Row")
    begin
        Log.Look(R);
    end;
}

codeunit 79730 "BVRL Hander"
{
    /// A caller of this kind of object hands the record on by value to a procedure of each kind of object.
    procedure Hand(var Row: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Take := Taker;
        if Log.AsksLoad() then begin
            Log.At('cu');
            Taker.TakeLoad(Row);
            Log.At('ifc');
            Take.TakeLoad(Row);
            Log.At('tab');
            Other.TakeLoad(Row);
            Log.At('rep');
            Rep.TakeLoad(Row);
            Log.At('pag');
            Pag.TakeLoad(Row);
        end else begin
            Log.At('cu');
            Taker.TakeLook(Row);
            Log.At('ifc');
            Take.TakeLook(Row);
            Log.At('tab');
            Other.TakeLook(Row);
            Log.At('rep');
            Rep.TakeLook(Row);
            Log.At('pag');
            Pag.TakeLook(Row);
        end;
    end;
}

report 79701 "BVRL Report"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    /// A caller of this kind of object hands the record on by value to a procedure of each kind of object.
    procedure Hand(var Row: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
    begin
        if Log.AsksLoad() then begin
            Log.At('cu');
            Taker.TakeLoad(Row);
            Log.At('tab');
            Other.TakeLoad(Row);
            Log.At('rep');
            Rep.TakeLoad(Row);
            Log.At('pag');
            Pag.TakeLoad(Row);
        end else begin
            Log.At('cu');
            Taker.TakeLook(Row);
            Log.At('tab');
            Other.TakeLook(Row);
            Log.At('rep');
            Rep.TakeLook(Row);
            Log.At('pag');
            Pag.TakeLook(Row);
        end;
    end;

    procedure TakeLoad(R: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
    begin
        Log.Load(R);
    end;

    procedure TakeLook(R: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
    begin
        Log.Look(R);
    end;
}

page 79701 "BVRL Page"
{
    SourceTable = "BVRL Row";

    /// A caller of this kind of object hands the record on by value to a procedure of each kind of object.
    procedure Hand(var Row: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Take := Taker;
        if Log.AsksLoad() then begin
            Log.At('cu');
            Taker.TakeLoad(Row);
            Log.At('ifc');
            Take.TakeLoad(Row);
            Log.At('tab');
            Other.TakeLoad(Row);
            Log.At('rep');
            Rep.TakeLoad(Row);
            Log.At('pag');
            Pag.TakeLoad(Row);
        end else begin
            Log.At('cu');
            Taker.TakeLook(Row);
            Log.At('ifc');
            Take.TakeLook(Row);
            Log.At('tab');
            Other.TakeLook(Row);
            Log.At('rep');
            Rep.TakeLook(Row);
            Log.At('pag');
            Pag.TakeLook(Row);
        end;
    end;

    procedure TakeLoad(R: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
    begin
        Log.Load(R);
    end;

    procedure TakeLook(R: Record "BVRL Row")
    var
        Log: Codeunit "BVRL Log";
    begin
        Log.Look(R);
    end;
}

codeunit 79731 "BVRL Events"
{
    procedure Raise(var Row: Record "BVRL Row")
    begin
        OnRow(Row, Row);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRow(var Given: Record "BVRL Row"; Got: Record "BVRL Row")
    begin
    end;
}

codeunit 79732 "BVRL Sub A"
{
    var
        Log: Codeunit "BVRL Log";

    /// Changes which fields of the caller's record are loaded, not their values.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRL Events", 'OnRow', '', false, false)]
    local procedure Row(var Given: Record "BVRL Row"; Got: Record "BVRL Row")
    begin
        Log.At('A');
        Report(Got);
        case Log.GetMode() of
            1:
                begin
                    Given.SetLoadFields(Qty);
                    Given.Get(1);
                end;
            2:
                begin
                    Given.SetLoadFields();
                    Given.Get(1);
                end;
            3:
                Given.LoadFields(Txt);
            4:
                Given.SetLoadFields(Qty);
        end;
    end;

    local procedure Report(var Got: Record "BVRL Row")
    begin
        if Got.AreFieldsLoaded(Got.Txt) then
            Log.Add('+')
        else
            Log.Add('-');
    end;
}

codeunit 79733 "BVRL Sub B"
{
    var
        Log: Codeunit "BVRL Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRL Events", 'OnRow', '', false, false)]
    local procedure Row(var Given: Record "BVRL Row"; Got: Record "BVRL Row")
    begin
        Log.At('B');
        Log.Load(Got);
    end;
}
