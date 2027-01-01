// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XRecViewFieldRefObjects.al

// Probe: what a RecordRef shows of its view after FieldRef.Validate, when the OnValidate of the field wrote the view
//   through xRec.
// Sources: a RecordRef from RecordRef.Open and FindFirst; a RecordRef from RecordRef.GetTable; for SetView and SetAscending
//   also Record.Validate on the record variable.
// Writers: SetRange, SetFilter, SetCurrentKey, SetView, SetAscending, MarkedOnly and FilterGroup on xRec; SetRange on Rec; no
//   write; SetRange on xRec in a table extension field.
// Measured on BC 28.5:
//   - What the trigger writes on xRec is the view of Rec inside the trigger and of the RecordRef after FieldRef.Validate:
//     GetFilters, GetView, HasFilter, FieldRef.GetFilter, FilterGroup, CurrentKey, Ascending, MarkedOnly, Count and FindSet.
//   - The record variable that GetTable took the RecordRef from keeps its own view: no filter, the primary key, all rows.
// Not measured: a caller that already has a view of its own, temporary records, RecordRef.Duplicate.
// BC versions: 27, 28, 29 (measured on 28.5)

codeunit 72533 "XFV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "XFV Mode";
        Observer: Codeunit "Probe Observer";

    local procedure Start(Writer: Text)
    var
        Row: Record "XFV Row";
    begin
        Row.DeleteAll();
        AddRow('XFV1', 'BB');
        AddRow('XFV2', 'ZZ');
        AddRow('XFV3', 'AA');
        Mode.Arm(Writer);
    end;

    local procedure AddRow(NewK: Code[20]; NewV: Text[30])
    var
        Row: Record "XFV Row";
    begin
        Row.K := NewK;
        Row.V := NewV;
        Row.Insert();
    end;

    // FieldRef.Validate on a RecordRef that RecordRef.Open and FindFirst put on the row XFV1
    local procedure FromOpen(Writer: Text; FieldNo: Integer)
    var
        Ref: RecordRef;
        Target: FieldRef;
    begin
        Start(Writer);
        Ref.Open(Database::"XFV Row");
        Ref.FindFirst();
        Target := Ref.Field(FieldNo);
        Target.Validate(1);
        Observer.Observe('in trigger', Mode.Seen());
        ReadRef(Ref);
    end;

    // FieldRef.Validate on a RecordRef that RecordRef.GetTable took from a record variable on the row XFV1
    local procedure FromGetTable(Writer: Text; FieldNo: Integer)
    var
        Row: Record "XFV Row";
        Ref: RecordRef;
        Target: FieldRef;
    begin
        Start(Writer);
        Row.Get('XFV1');
        Ref.GetTable(Row);
        Target := Ref.Field(FieldNo);
        Target.Validate(1);
        Observer.Observe('in trigger', Mode.Seen());
        ReadRef(Ref);
        ReadRecord(Row);
    end;

    // Rec.Validate on the record variable itself, for the two writers no earlier probe of this view measures
    local procedure FromRecord(Writer: Text)
    var
        Row: Record "XFV Row";
    begin
        Start(Writer);
        Row.Get('XFV1');
        Row.Validate(Chain, 1);
        Observer.Observe('in trigger', Mode.Seen());
        ReadRecord(Row);
    end;

    local procedure ReadRef(var Ref: RecordRef)
    var
        Name: FieldRef;
        Rows: Text;
    begin
        Name := Ref.Field(2);
        Observer.Observe('ref filters', 'GetFilters=' + Ref.GetFilters() + ' GetView=' + Ref.GetView() + ' HasFilter=' + Format(Ref.HasFilter()) + ' FieldRef.GetFilter=' + Name.GetFilter());
        Observer.Observe('ref state', 'MarkedOnly=' + Format(Ref.MarkedOnly()) + ' CurrentKey=' + Ref.CurrentKey() + ' Ascending=' + Format(Ref.Ascending()) + ' FilterGroup=' + Format(Ref.FilterGroup()));
        Observer.Observe('ref count', Format(Ref.Count()));
        if Ref.FindSet() then
            repeat
                Rows += Format(Ref.Field(1).Value()) + ';';
            until Ref.Next() = 0;
        Observer.Observe('ref rows', Rows);
    end;

    local procedure ReadRecord(var Row: Record "XFV Row")
    var
        Rows: Text;
    begin
        Observer.Observe('record filters', 'GetFilters=' + Row.GetFilters() + ' GetView=' + Row.GetView() + ' HasFilter=' + Format(Row.HasFilter()) + ' GetFilter=' + Row.GetFilter(V));
        Observer.Observe('record state', 'MarkedOnly=' + Format(Row.MarkedOnly()) + ' CurrentKey=' + Row.CurrentKey() + ' Ascending=' + Format(Row.Ascending()) + ' FilterGroup=' + Format(Row.FilterGroup()));
        Observer.Observe('record count', Format(Row.Count()));
        if Row.FindSet() then
            repeat
                Rows += Row.K + ';';
            until Row.Next() = 0;
        Observer.Observe('record rows', Rows);
    end;

    [Test]
    procedure Open_NoWrite_View()
    begin
        FromOpen('no write', 3);
        Observer.Expect('in trigger', 'Rec[|K|Yes|0|No] xRec[|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '3');
        Observer.Expect('ref rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_NoWrite_View()
    begin
        FromGetTable('no write', 3);
        Observer.Expect('in trigger', 'Rec[|K|Yes|0|No] xRec[|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '3');
        Observer.Expect('ref rows', 'XFV1;XFV2;XFV3;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_XRecSetRange_View()
    begin
        FromOpen('xRec SetRange', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|K|Yes|0|No] xRec[V: ZZ|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_XRecSetRange_View()
    begin
        FromGetTable('xRec SetRange', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|K|Yes|0|No] xRec[V: ZZ|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_XRecSetFilter_View()
    begin
        FromOpen('xRec SetFilter', 3);
        Observer.Expect('in trigger', 'Rec[V: A*|Z*|K|Yes|0|No] xRec[V: A*|Z*|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: A*|Z* GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(A*|Z*)) HasFilter=Yes FieldRef.GetFilter=A*|Z*');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '2');
        Observer.Expect('ref rows', 'XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_XRecSetFilter_View()
    begin
        FromGetTable('xRec SetFilter', 3);
        Observer.Expect('in trigger', 'Rec[V: A*|Z*|K|Yes|0|No] xRec[V: A*|Z*|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: A*|Z* GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(A*|Z*)) HasFilter=Yes FieldRef.GetFilter=A*|Z*');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '2');
        Observer.Expect('ref rows', 'XFV2;XFV3;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_XRecSetCurrentKey_View()
    begin
        FromOpen('xRec SetCurrentKey', 3);
        Observer.Expect('in trigger', 'Rec[|V|Yes|0|No] xRec[|V|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters= GetView=VERSION(1) SORTING(V) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=V Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '3');
        Observer.Expect('ref rows', 'XFV3;XFV1;XFV2;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_XRecSetCurrentKey_View()
    begin
        FromGetTable('xRec SetCurrentKey', 3);
        Observer.Expect('in trigger', 'Rec[|V|Yes|0|No] xRec[|V|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters= GetView=VERSION(1) SORTING(V) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=V Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '3');
        Observer.Expect('ref rows', 'XFV3;XFV1;XFV2;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_XRecSetView_View()
    begin
        FromOpen('xRec SetView', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|AA|V|No|0|No] xRec[V: ZZ|AA|V|No|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ|AA GetView=VERSION(1) SORTING(V) ORDER(Descending) WHERE(V=FILTER(ZZ|AA)) HasFilter=Yes FieldRef.GetFilter=ZZ|AA');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=V Ascending=No FilterGroup=0');
        Observer.Expect('ref count', '2');
        Observer.Expect('ref rows', 'XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_XRecSetView_View()
    begin
        FromGetTable('xRec SetView', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|AA|V|No|0|No] xRec[V: ZZ|AA|V|No|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ|AA GetView=VERSION(1) SORTING(V) ORDER(Descending) WHERE(V=FILTER(ZZ|AA)) HasFilter=Yes FieldRef.GetFilter=ZZ|AA');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=V Ascending=No FilterGroup=0');
        Observer.Expect('ref count', '2');
        Observer.Expect('ref rows', 'XFV2;XFV3;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_XRecSetAscending_View()
    begin
        FromOpen('xRec SetAscending', 3);
        Observer.Expect('in trigger', 'Rec[|K|No|0|No] xRec[|K|No|0|No]');
        Observer.Expect('ref filters', 'GetFilters= GetView=VERSION(1) SORTING(K) ORDER(Descending) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=No FilterGroup=0');
        Observer.Expect('ref count', '3');
        Observer.Expect('ref rows', 'XFV3;XFV2;XFV1;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_XRecSetAscending_View()
    begin
        FromGetTable('xRec SetAscending', 3);
        Observer.Expect('in trigger', 'Rec[|K|No|0|No] xRec[|K|No|0|No]');
        Observer.Expect('ref filters', 'GetFilters= GetView=VERSION(1) SORTING(K) ORDER(Descending) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=No FilterGroup=0');
        Observer.Expect('ref count', '3');
        Observer.Expect('ref rows', 'XFV3;XFV2;XFV1;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_XRecMarkedOnly_View()
    begin
        FromOpen('xRec MarkedOnly', 3);
        Observer.Expect('in trigger', 'Rec[Marked: Yes|K|Yes|0|Yes] xRec[Marked: Yes|K|Yes|0|Yes]');
        Observer.Expect('ref filters', 'GetFilters=Marked: Yes GetView=VERSION(1) SORTING(K) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=Yes CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV1;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_XRecMarkedOnly_View()
    begin
        FromGetTable('xRec MarkedOnly', 3);
        Observer.Expect('in trigger', 'Rec[Marked: Yes|K|Yes|0|Yes] xRec[Marked: Yes|K|Yes|0|Yes]');
        Observer.Expect('ref filters', 'GetFilters=Marked: Yes GetView=VERSION(1) SORTING(K) HasFilter=No FieldRef.GetFilter=');
        Observer.Expect('ref state', 'MarkedOnly=Yes CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV1;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_XRecFilterGroup_View()
    begin
        FromOpen('xRec FilterGroup', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|K|Yes|2|No] xRec[V: ZZ|K|Yes|2|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=2');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_XRecFilterGroup_View()
    begin
        FromGetTable('xRec FilterGroup', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|K|Yes|2|No] xRec[V: ZZ|K|Yes|2|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=2');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_RecSetRange_View()
    begin
        FromOpen('Rec SetRange', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|K|Yes|0|No] xRec[V: ZZ|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_RecSetRange_View()
    begin
        FromGetTable('Rec SetRange', 3);
        Observer.Expect('in trigger', 'Rec[V: ZZ|K|Yes|0|No] xRec[V: ZZ|K|Yes|0|No]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_ExtFieldXRecSetRange_View()
    begin
        FromOpen('xRec SetRange', 72531);
        Observer.Expect('in trigger', 'Rec[V: ZZ] xRec[V: ZZ]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_ExtFieldXRecSetRange_View()
    begin
        FromGetTable('xRec SetRange', 72531);
        Observer.Expect('in trigger', 'Rec[V: ZZ] xRec[V: ZZ]');
        Observer.Expect('ref filters', 'GetFilters=V: ZZ GetView=VERSION(1) SORTING(K) WHERE(V=FILTER(ZZ)) HasFilter=Yes FieldRef.GetFilter=ZZ');
        Observer.Expect('ref state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('ref count', '1');
        Observer.Expect('ref rows', 'XFV2;');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=Yes FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV1;XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Record_XRecSetView_View()
    begin
        FromRecord('xRec SetView');
        Observer.Expect('in trigger', 'Rec[V: ZZ|AA|V|No|0|No] xRec[V: ZZ|AA|V|No|0|No]');
        Observer.Expect('record filters', 'GetFilters=V: ZZ|AA GetView=VERSION(1) SORTING(V) ORDER(Descending) WHERE(V=FILTER(ZZ|AA)) HasFilter=Yes GetFilter=ZZ|AA');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=V Ascending=No FilterGroup=0');
        Observer.Expect('record count', '2');
        Observer.Expect('record rows', 'XFV2;XFV3;');
        Observer.Verify();
    end;

    [Test]
    procedure Record_XRecSetAscending_View()
    begin
        FromRecord('xRec SetAscending');
        Observer.Expect('in trigger', 'Rec[|K|No|0|No] xRec[|K|No|0|No]');
        Observer.Expect('record filters', 'GetFilters= GetView=VERSION(1) SORTING(K) ORDER(Descending) HasFilter=No GetFilter=');
        Observer.Expect('record state', 'MarkedOnly=No CurrentKey=K Ascending=No FilterGroup=0');
        Observer.Expect('record count', '3');
        Observer.Expect('record rows', 'XFV3;XFV2;XFV1;');
        Observer.Verify();
    end;
}
