// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// local object: each object is under test (the record is passed by value by and to these objects, events and publishers)
// Fixtures used: none; objects 79700 (report, page), 79703..79706 (tables), 79710..79727 (codeunits)
// The objects of ByValueRecordCopy.al.

table 79703 "BVRC Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("BVRC Line".Amt where(RowId = field(Id))); }
    }
    keys { key(PK; Id) { Clustered = true; } key(Q; Qty) { } }

    /// A caller of this kind of object hands the record on by value.
    procedure Hand()
    var
        Taker: Codeunit "BVRC Taker";
        Other: Record "BVRC Row";
        Take: Interface "BVRC Take";
    begin
        Take := Taker;
        Taker.Stored(Rec);
        Take.Stored(Rec);
        Other.TakeStored(Rec);
    end;

    procedure Raise(var Given: Record "BVRC Row")
    begin
        OnTab(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTab(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    procedure TakeStored(R: Record "BVRC Row")
    var
        Log: Codeunit "BVRC Log";
    begin
        Log.Add('tab', Log.Describe(R));
    end;

    procedure TakeTemp(R: Record "BVRC Row" temporary)
    var
        Log: Codeunit "BVRC Log";
    begin
        Log.Add('tab', Log.Describe(R));
    end;
}

table 79704 "BVRC Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Amt; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    /// A caller of this kind of object hands the record on by value.
    procedure Hand(var Row: Record "BVRC Row")
    var
        Taker: Codeunit "BVRC Taker";
        Other: Record "BVRC Row";
        Take: Interface "BVRC Take";
    begin
        Take := Taker;
        Taker.Stored(Row);
        Take.Stored(Row);
        Other.TakeStored(Row);
    end;
}

table 79706 "BVRC Buffer"
{
    TableType = Temporary;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("BVRC Line".Amt where(RowId = field(Id))); }
    }
    keys { key(PK; Id) { Clustered = true; } key(Q; Qty) { } }
}

codeunit 79710 "BVRC Log"
{
    SingleInstance = true;

    var
        Held: Record "BVRC Row";
        First: Text;
        Lines: Text;
        Mode: Integer;

    procedure Start(NewMode: Integer)
    begin
        First := '';
        Lines := '';
        Mode := NewMode;
        Clear(Held);
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure Add(Slot: Text; Value: Text)
    begin
        if First = '' then begin
            First := Value;
            Lines += Slot + ':' + Value;
        end else
            if Value = First then
                Lines += ' ' + Slot + ':='
            else
                Lines += ' ' + Slot + ':' + Value;
    end;

    procedure Raw(Value: Text)
    begin
        Lines += Value + ';';
    end;

    procedure All(): Text
    begin
        exit(Lines);
    end;

    procedure HoldTxt(Value: Text[30])
    begin
        Held.Txt := Value;
    end;

    procedure HeldTxt(): Text[30]
    begin
        exit(Held.Txt);
    end;

    procedure RaiseHeld()
    var
        Events: Codeunit "BVRC Events";
    begin
        Events.OnGotOnly(Held);
    end;

    procedure Describe(var R: Record "BVRC Row"): Text
    var
        T: TextBuilder;
        Group: Integer;
    begin
        Group := R.FilterGroup();
        // The loaded fields first: a read of Txt loads it.
        T.Append(StrSubstNo('ld=%1 ', R.AreFieldsLoaded(R.Txt)));
        T.Append(StrSubstNo('t=%1 q=%2 tot=%3 tmp=%4 grp=%5', R.Txt, R.Qty, R.Total, R.IsTemporary(), Group));
        T.Append(StrSubstNo(' key=%1 asc=%2 mo=%3 mk=%4', R.CurrentKey(), R.Ascending(), R.MarkedOnly(), R.Mark()));
        T.Append(StrSubstNo(' ses=%1 iso=%2', R.CurrentCompany() = CompanyName(), R.ReadIsolation()));
        R.FilterGroup(0);
        T.Append(StrSubstNo(' f0={%1}', R.GetFilters()));
        R.FilterGroup(2);
        T.Append(StrSubstNo(' f2={%1}', R.GetFilters()));
        R.FilterGroup(4);
        T.Append(StrSubstNo(' f4={%1}', R.GetFilters()));
        R.FilterGroup(0);
        T.Append(StrSubstNo(' n=%1', R.Count()));
        // Which fields the next read loads, and whether it calculates the FlowField.
        if R.IsTemporary() then begin
            R.Reset();
            if not R.Get(1) then begin
                R.Init();
                R.Id := 1;
                R.Txt := 'new';
                R.Insert();
            end;
        end;
        if R.Get(1) then
            T.Append(StrSubstNo(' get=%1/%2/%3', R.Total, R.AreFieldsLoaded(R.Txt), R.Txt));
        exit(T.ToText());
    end;

    procedure DescribeBuffer(var R: Record "BVRC Buffer"): Text
    var
        T: TextBuilder;
        Group: Integer;
    begin
        Group := R.FilterGroup();
        T.Append(StrSubstNo('t=%1 tot=%2 grp=%3 key=%4 asc=%5 mo=%6 mk=%7', R.Txt, R.Total, Group, R.CurrentKey(), R.Ascending(), R.MarkedOnly(), R.Mark()));
        T.Append(StrSubstNo(' ses=%1 iso=%2 ld=%3 f0={%4} n=%5', R.CurrentCompany() = CompanyName(), R.ReadIsolation(), R.AreFieldsLoaded(R.Txt), R.GetFilters(), R.Count()));
        R.Reset();
        if not R.Get(1) then begin
            R.Init();
            R.Id := 1;
            R.Insert();
        end;
        R.Get(1);
        T.Append(StrSubstNo(' get=%1/%2', R.Total, R.AreFieldsLoaded(R.Txt)));
        exit(T.ToText());
    end;
}

interface "BVRC Take"
{
    procedure Stored(R: Record "BVRC Row");
    procedure Temp(R: Record "BVRC Row" temporary);
    procedure Pair(var Given: Record "BVRC Row"; Got: Record "BVRC Row");
}

codeunit 79711 "BVRC Taker" implements "BVRC Take"
{
    var
        Log: Codeunit "BVRC Log";

    procedure Stored(R: Record "BVRC Row")
    begin
        Log.Add('oth', Log.Describe(R));
    end;

    procedure Temp(R: Record "BVRC Row" temporary)
    begin
        Log.Add('oth', Log.Describe(R));
    end;

    procedure Pair(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Given.Txt += '+';
        Log.Raw('got=' + Got.Txt);
    end;
}

codeunit 79716 "BVRC Events"
{
    [IntegrationEvent(false, false)]
    procedure OnStored(Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnTemp(Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnDeclaredTemp(Got: Record "BVRC Row" temporary)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarStored(var Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarTemp(var Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnBuffer(Got: Record "BVRC Buffer")
    begin
    end;

    // The live source: every subscriber adds one '+' to the caller's record and reads its by-value record.
    [IntegrationEvent(false, false)]
    procedure OnPair(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPairTemp(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [BusinessEvent(false)]
    procedure OnPairBusiness(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [InternalEvent(false)]
    procedure OnPairInternal(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false, true)]
    procedure OnPairIsolated(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPairManual(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnMode(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnModeTemp(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnGotOnly(Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnOwnCopy(Got: Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVariant(var Given: Record "BVRC Row"; Got: Variant)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnArray(var Given: array[2] of Record "BVRC Row"; Got: array[2] of Record "BVRC Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnIntArray(var Given: array[2] of Integer; Got: array[2] of Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnInt(var Given: Integer; Got: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnText(var Given: Text; Got: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnIntVariant(var Given: Integer; Got: Variant)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarPublisher(var Given: Record "BVRC Row")
    begin
    end;

    procedure Forward(R: Record "BVRC Row"): Text
    begin
        OnPair(R, R);
        exit(R.Txt);
    end;
}

codeunit 79721 "BVRC Sender"
{
    var
        Own: Record "BVRC Row";

    procedure SetTxt(Value: Text[30])
    begin
        Own.Txt := Value;
    end;

    procedure GetTxt(): Text[30]
    begin
        exit(Own.Txt);
    end;

    procedure Raise()
    begin
        OnSender(Own);
    end;

    [IntegrationEvent(true, false)]
    local procedure OnSender(Got: Record "BVRC Row")
    begin
    end;
}

report 79700 "BVRC Report"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    /// A caller of this kind of object hands the record on by value.
    procedure Hand(var Row: Record "BVRC Row")
    var
        Taker: Codeunit "BVRC Taker";
        Other: Record "BVRC Row";
        Take: Interface "BVRC Take";
    begin
        Take := Taker;
        Taker.Stored(Row);
        Take.Stored(Row);
        Other.TakeStored(Row);
    end;

    procedure Raise(var S: Record "BVRC Row")
    begin
        OnRep(S, S);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRep(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    procedure TakeStored(R: Record "BVRC Row")
    var
        Log: Codeunit "BVRC Log";
    begin
        Log.Add('rep', Log.Describe(R));
    end;

    procedure TakeTemp(R: Record "BVRC Row" temporary)
    var
        Log: Codeunit "BVRC Log";
    begin
        Log.Add('rep', Log.Describe(R));
    end;
}

page 79700 "BVRC Page"
{
    SourceTable = "BVRC Row";

    /// A caller of this kind of object hands the record on by value.
    procedure Hand(var Row: Record "BVRC Row")
    var
        Taker: Codeunit "BVRC Taker";
        Other: Record "BVRC Row";
        Take: Interface "BVRC Take";
    begin
        Take := Taker;
        Taker.Stored(Row);
        Take.Stored(Row);
        Other.TakeStored(Row);
    end;

    procedure Raise(var S: Record "BVRC Row")
    begin
        OnPag(S, S);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPag(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
    end;

    procedure TakeStored(R: Record "BVRC Row")
    var
        Log: Codeunit "BVRC Log";
    begin
        Log.Add('pag', Log.Describe(R));
    end;

    procedure TakeTemp(R: Record "BVRC Row" temporary)
    var
        Log: Codeunit "BVRC Log";
    begin
        Log.Add('pag', Log.Describe(R));
    end;
}
