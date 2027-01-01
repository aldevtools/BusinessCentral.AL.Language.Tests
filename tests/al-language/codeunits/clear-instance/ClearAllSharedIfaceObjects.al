// Objects of ClearAllSharedIfaceTests.al (ClearAll and Clear on a codeunit instance that another variable shares).

interface "CAS IFace"
{
    procedure Name(): Text;
    procedure SetValue(V: Text);
    procedure State(): Text;
}

table 99871 "CAS Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
    }
}

// The shared instance: a Text, a call counter, a record with a filter and temporary rows.
codeunit 99860 "CAS Handler" implements "CAS IFace"
{
    var
        Value: Text;
        Cnt: Integer;
        Row: Record "CAS Row";
        Tmp: Record "CAS Row" temporary;

    procedure Name(): Text
    begin
        Cnt += 1;
        exit('h' + Value + Format(Cnt));
    end;

    procedure SetValue(V: Text)
    begin
        Value := V;
        Row."No." := CopyStr(V, 1, 10);
        Row.SetRange("No.", Row."No.");
        Tmp."No." := CopyStr(V, 1, 10);
        if Tmp.Insert() then;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('v=%1 c=%2 r=%3 f=%4 t=%5', Value, Cnt, Row."No.", Row.GetFilters(), Tmp.Count()));
    end;
}

// Plain codeunit holder.
codeunit 99861 "CAS Plain"
{
    var
        Def: Codeunit "CAS Handler";
        Cur: Interface "CAS IFace";
        Calls: Integer;
        L: List of [Interface "CAS IFace"];
        D: Dictionary of [Integer, Interface "CAS IFace"];

    procedure InitDefault()
    begin
        Initialize(Def);
    end;

    procedure Initialize(H: Interface "CAS IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure SetDef(V: Text)
    begin
        Def.SetValue(V);
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;

    [TryFunction]
    procedure TryCurState(var T: Text)
    begin
        T := Cur.State();
    end;

    procedure Use(H: Interface "CAS IFace")
    begin
        Cur := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure ClearDef()
    begin
        Clear(Def);
    end;

    procedure ClearCur()
    begin
        Clear(Cur);
    end;

    procedure ListDefault()
    begin
        L.Add(Def);
        D.Add(1, Def);
    end;

    procedure ListCount(): Text
    begin
        exit(StrSubstNo('%1,%2', L.Count(), D.Count()));
    end;
}

// SingleInstance holder. Only one test uses it: its state stays for the whole session.
codeunit 99862 "CAS Single"
{
    SingleInstance = true;

    var
        Def: Codeunit "CAS Handler";
        Cur: Interface "CAS IFace";
        Calls: Integer;

    procedure InitDefault()
    begin
        Initialize(Def);
    end;

    procedure Initialize(H: Interface "CAS IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure SetDef(V: Text)
    begin
        Def.SetValue(V);
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;
}

page 99892 "CAS Page"
{
    var
        Def: Codeunit "CAS Handler";
        Cur: Interface "CAS IFace";
        Calls: Integer;

    procedure InitDefault()
    begin
        Initialize(Def);
    end;

    procedure Initialize(H: Interface "CAS IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure SetDef(V: Text)
    begin
        Def.SetValue(V);
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;
}

report 99600 "CAS Report"
{
    ProcessingOnly = true;

    var
        Def: Codeunit "CAS Handler";
        Cur: Interface "CAS IFace";
        Calls: Integer;

    procedure InitDefault()
    begin
        Initialize(Def);
    end;

    procedure Initialize(H: Interface "CAS IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure SetDef(V: Text)
    begin
        Def.SetValue(V);
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;
}

table 99872 "CAS Table"
{
    fields
    {
        field(1; "No."; Code[10]) { }
    }

    var
        Def: Codeunit "CAS Handler";
        Cur: Interface "CAS IFace";
        Calls: Integer;

    procedure InitDefault()
    begin
        Initialize(Def);
    end;

    procedure Initialize(H: Interface "CAS IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure SetDef(V: Text)
    begin
        Def.SetValue(V);
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;
}

// Second level: a handler that holds another handler and passes it to itself.
codeunit 99863 "CAS Mid" implements "CAS IFace"
{
    var
        Inner: Codeunit "CAS Handler";
        Cur: Interface "CAS IFace";
        V0: Text;

    procedure Name(): Text
    begin
        exit('mid' + V0 + ':' + Cur.Name());
    end;

    procedure SetValue(V: Text)
    begin
        V0 := V;
        Inner.SetValue(V);
    end;

    procedure State(): Text
    begin
        exit(V0 + ' inner ' + Inner.State());
    end;

    procedure Init()
    begin
        Init2(Inner);
    end;

    procedure Init2(H: Interface "CAS IFace")
    begin
        ClearAll();
        Cur := H;
    end;
}

codeunit 99864 "CAS List Holder"
{
    var
        L: List of [Interface "CAS IFace"];
        D: Dictionary of [Integer, Interface "CAS IFace"];

    procedure Add(H: Interface "CAS IFace")
    begin
        L.Add(H);
        D.Set(L.Count(), H);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure Counts(): Text
    begin
        exit(StrSubstNo('%1,%2', L.Count(), D.Count()));
    end;

    procedure First(): Text
    var
        I: Interface "CAS IFace";
    begin
        L.Get(1, I);
        exit(I.State());
    end;
}
