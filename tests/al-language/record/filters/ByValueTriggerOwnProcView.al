// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 81980..81984 (BTA Row, BTA Log, BTA Row Ext, BTA Trigger Tests)
// local object: the table's triggers and its own procedure that takes a record of the same table by value are what is under test.
// Probe (al-runner issue 8973, group A): a table trigger calls a procedure of its own table and hands Rec by value, while the
//   caller's Rec holds a view in filter group 0. The shape of Base Application's table 7501 "Item Attribute Value": the
//   OnValidate of Value calls its own CheckValueUniqueness(Rec, Value) after the caller set a SetRange and read with FindFirst.
//   ByValueRecordViewListPart.al measured Rec.Proc(Rec) from an OnValidate with a filter in group 4 only; ByValueRecordView.al
//   measured Rec.CountSameStatus(Rec) called from a codeunit. Cells (one fact apart from the issue's shape each):
//   - OnValidate calls CheckUnique(Rec, Value) (no receiver, a second Text parameter): a group 0 filter on a non-key field
//     after FindFirst (the issue's shape), a group 0 filter on the primary key, no filter after Get (control), a declared
//     secondary key read descending with two group 0 filters, a filter in group 2, the second row of a FindSet loop, a marked
//     row with MarkedOnly;
//   - OnValidate calls Rec.CheckOne(Rec) (the receiver form, one parameter) with a group 0 filter;
//   - OnModify and OnInsert call CheckUnique(Rec, Value) with a group 0 filter (Modify(true), Insert(true));
//   - the OnValidate of a table extension field calls a local procedure of the extension with Rec, group 0 filter.
//   The callee reads (callee) its filter group, the filters of groups -1 to 6, Count, key, order, ReadIsolation, MarkedOnly,
//   the fields and GetView; then (own) it sets its own filters (the uniqueness check: same Kind, other Id, same Value) and
//   reads them again. The trigger reads Rec after the call (trigger after), and the test reads its record after the trigger
//   returned (caller).
// BC versions: 27.5, 28.5, 29.0
table 81980 "BTA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Code[10]) { }
        field(3; Value; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BTA Log";
            begin
                CheckUnique(Rec, Value);
                Log.Put('trigger after', Log.Describe(Rec));
            end;
        }
        field(4; Note; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BTA Log";
            begin
                Rec.CheckOne(Rec);
                Log.Put('trigger after', Log.Describe(Rec));
            end;
        }
        field(5; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByKind; Kind, Id) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "BTA Log";
    begin
        CheckUnique(Rec, Value);
        Log.Put('trigger after', Log.Describe(Rec));
    end;

    trigger OnModify()
    var
        Log: Codeunit "BTA Log";
    begin
        CheckUnique(Rec, Value);
        Log.Put('trigger after', Log.Describe(Rec));
    end;

    local procedure CheckUnique(Other: Record "BTA Row"; NameToCheck: Text[30])
    var
        Log: Codeunit "BTA Log";
    begin
        Log.Put('callee', Log.Describe(Other));
        Other.SetRange(Kind, Kind);
        Other.SetFilter(Id, '<>%1', Id);
        Other.SetRange(Value, NameToCheck);
        Log.Put('own', Log.Describe(Other));
    end;

    procedure CheckOne(Other: Record "BTA Row")
    var
        Log: Codeunit "BTA Log";
    begin
        Log.Put('callee', Log.Describe(Other));
        Other.SetRange(Kind, Kind);
        Other.SetFilter(Id, '<>%1', Id);
        Log.Put('own', Log.Describe(Other));
    end;
}

tableextension 81984 "BTA Row Ext" extends "BTA Row"
{
    fields
    {
        field(81980; "Ext Note"; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "BTA Log";
            begin
                ExtCheck(Rec);
                Log.Put('trigger after', Log.Describe(Rec));
            end;
        }
    }

    local procedure ExtCheck(Other: Record "BTA Row")
    var
        Log: Codeunit "BTA Log";
    begin
        Log.Put('callee', Log.Describe(Other));
        Other.SetRange(Kind, Kind);
        Log.Put('own', Log.Describe(Other));
    end;
}

codeunit 81981 "BTA Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Put(Slot: Text; Value: Text)
    begin
        Entries.Set(Slot, Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not called)');
        exit(Value);
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;

    procedure Describe(var R: Record "BTA Row"): Text
    var
        G: Integer;
        Grp: Integer;
        F: Text;
        Res: Text;
    begin
        Grp := R.FilterGroup();
        Res := 'temp=' + Format(R.IsTemporary());
        for G := -1 to 6 do begin
            R.FilterGroup(G);
            F := R.GetFilters();
            if F <> '' then
                Res += StrSubstNo(' g%1={%2}', G, F);
        end;
        R.FilterGroup(Grp);
        Res += StrSubstNo(' grp=%1 n=%2 key=%3 asc=%4 iso=%5 mo=%6', Grp, R.Count(), R.CurrentKey(), R.Ascending(), R.ReadIsolation, R.MarkedOnly());
        Res += StrSubstNo(' id=%1 kind=%2 value=%3 note=%4 ext=%5', R.Id, R.Kind, R.Value, R.Note, R."Ext Note");
        exit(Res + ' view=' + R.GetView());
    end;
}

codeunit 81983 "BTA Trigger Tests"
{
    Subtype = Test;

    local procedure Setup()
    var
        R: Record "BTA Row";
        Log: Codeunit "BTA Log";
    begin
        Log.Reset();
        R.DeleteAll();
        AddRow(1, 'K1', 'a', 5);
        AddRow(2, 'K1', 'b', 0);
        AddRow(3, 'K1', 'c', 7);
        AddRow(4, 'K2', 'a', 1);
    end;

    local procedure AddRow(NewId: Integer; NewKind: Code[10]; NewValue: Text[30]; NewAmount: Decimal)
    var
        R: Record "BTA Row";
    begin
        R.Id := NewId;
        R.Kind := NewKind;
        R.Value := NewValue;
        R.Amount := NewAmount;
        R.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer"; var R: Record "BTA Row")
    var
        Log: Codeunit "BTA Log";
    begin
        Observer.Observe('callee', Log.Take('callee'));
        Observer.Observe('own', Log.Take('own'));
        Observer.Observe('trigger after', Log.Take('trigger after'));
        Observer.Observe('caller', Log.Describe(R));
    end;

    [Test]
    procedure Validate_Group0NonKeyFilter_FindFirst()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetRange(Kind, 'K1');
        R.FindFirst();
        R.Validate(Value, 'x');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure Validate_Group0PrimaryKeyFilter()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetRange(Id, 2);
        R.FindFirst();
        R.Validate(Value, 'x');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure Validate_NoFilter_Get()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.Get(2);
        R.Validate(Value, 'x');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure Validate_SecondaryKeyDescTwoFilters()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetCurrentKey(Kind, Id);
        R.Ascending(false);
        R.SetRange(Kind, 'K1');
        R.SetFilter(Amount, '>0');
        R.FindFirst();
        R.Validate(Value, 'x');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure Validate_Group2Filter()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.FilterGroup(2);
        R.SetRange(Kind, 'K1');
        R.FilterGroup(0);
        R.FindFirst();
        R.Validate(Value, 'x');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure Validate_FindSetSecondRow()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetRange(Kind, 'K1');
        R.FindSet();
        R.Next();
        R.Validate(Value, 'x');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure Validate_MarkedOnly()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.Get(3);
        R.Mark(true);
        R.Get(1);
        R.Mark(true);
        R.MarkedOnly(true);
        R.FindFirst();
        R.Validate(Value, 'x');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure ValidateReceiverForm_Group0Filter()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetRange(Kind, 'K1');
        R.FindFirst();
        R.Validate(Note, 'n');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure ModifyTrigger_Group0Filter()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetRange(Kind, 'K1');
        R.FindFirst();
        R.Value := 'y';
        R.Modify(true);
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure InsertTrigger_Group0Filter()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetRange(Kind, 'K1');
        R.Init();
        R.Id := 9;
        R.Kind := 'K1';
        R.Value := 'z';
        R.Insert(true);
        ObserveAll(Observer, R);
        Observer.Finish();
    end;

    [Test]
    procedure ExtensionFieldValidate_Group0Filter()
    var
        R: Record "BTA Row";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        R.SetRange(Kind, 'K1');
        R.FindFirst();
        R.Validate("Ext Note", 'e');
        ObserveAll(Observer, R);
        Observer.Finish();
    end;
}
