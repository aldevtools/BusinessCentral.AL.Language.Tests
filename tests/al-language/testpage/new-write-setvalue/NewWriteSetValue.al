// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 95140..95146 (NWS Value, NWS Other, NWS Attr, NWS Values, NWS Attrs,
//   NWS Log, NWS Tests)
// local object: a TestPage of a list page, a row added with New(), a write by the test's own code between New() and the SetValue of a
//   field, and what the page record, xRec, the by-value copies and the saved rows hold.
// Probe (al-runner issue 8973): the neighbors of ByValueTriggerHandlerScopePage.al, which measures an Insert of an unrelated table and an
//   Insert of a row of the same table (another attribute) between Values.New() and SetValue. Here every other kind of write:
//   - New_<write>_DrillDown: the list is opened by a drilldown of another list page with a filter on the attribute (the page's OnOpenPage
//     moves it to filter group 2); New_<write>_Direct: the list is opened with OpenEdit, no filter (the new row has Attribute ID 0);
//   - the writes: Modify of a row of another table (RunTrigger false and true), of another row of the same table inside the page's
//     view (both), of a row outside the view, of the row the page stood on before New (the first row), Rename of another row, ModifyAll
//     and DeleteAll of the same table (the whole view, one row, only rows outside the view), ModifyAll and DeleteAll of another table,
//     Delete of a row of another table, of another row in the view, of the current row, of a row outside the view, an Insert of a row
//     of the same table inside the view (Attribute ID of the page, ID 9) and an Insert with the key of the new row;
//   - Later_<write>: the new row gets two SetValue calls (Value, then Blocked) and the write happens between them.
//   The table's OnValidate (Value, Blocked) records (rec) the page record and (xrec) xRec as a copy with its filters, the Count of the
//   view, the key and values, (exists) whether the row with the page record's key is stored and the Count of the whole table, and
//   (callee, xrec copy) what its two procedures see that take Rec and xRec by value. The table triggers log into (trig ...) which of
//   OnInsert, OnModify, OnDelete and OnValidate ran after New(), for the write and for the SetValue. (rows) is the table after Close
//   (key and values of every row), (rows after SetValue) before it, (other) the Last field of the row of the other table.
// Facts (observed, the same on 27.5, 28.5 and 29.0; see the Expect lines):
//   - the new row is not stored when New() returns and not when SetValue of its first field returns: the page stores it when it is
//     closed (rows lists it only after Close; no OnInsert before it). It stays unstored across a second SetValue of the same row too;
//   - a write by the test's code runs at once and is not seen by the page record: rec and xRec keep the key of the new row (xRec is
//     empty, the same key), the Value just set, and they show the view's Count at the time of the OnValidate (rows added or deleted
//     in the view are counted; Count 3 with a Modify), exists is No, the by-value copies have the fresh view (no filter in any
//     group, group 0) with Count of the whole table and the values of rec and xRec;
//   - a Modify (also of the row the page stood on) changes the stored row; the Modify trigger of a Modify(true) runs at the write,
//     not at the SetValue; the saved new row is the same as without the write;
//   - ModifyAll or DeleteAll of the same table, whatever rows they reach (one row, rows outside the view), make the page store the
//     new row at the SetValue (OnInsert runs there); ModifyAll or DeleteAll of another table does not;
//   - an Insert with the key of the new row succeeds and the SetValue succeeds (exists is Yes in the OnValidate); the page's save at
//     Close raises the "already exists" error; asserterror rolls back the test's own Insert too, so no row is left;
//   - the second SetValue (Blocked) sees rec with Blocked set and xRec with Blocked cleared and exists No (the row is not stored
//     yet), whatever the write between the two SetValue calls was; a Get of the new row by the test between them fails (not stored);
//     the saved row has Blocked set; only a ModifyAll of the same table stores the new row at the second SetValue.
// BC versions: 27.5, 28.5, 29.0
table 95140 "NWS Value"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Attribute ID"; Integer) { }
        field(2; ID; Integer) { }
        field(3; Value; Text[250])
        {
            trigger OnValidate()
            var
                Log: Codeunit "NWS Log";
                Whole: Record "NWS Value";
                Snap: Record "NWS Value";
                SnapX: Record "NWS Value";
            begin
                Snap.Copy(Rec);
                SnapX.Copy(xRec);
                Log.Put('rec', Log.Describe(Snap));
                Log.Put('xrec', Log.Describe(SnapX));
                Log.Put('exists', Format(Whole.Get(Rec."Attribute ID", Rec.ID)) + ' total=' + Format(Whole.Count()));
                Log.Append('trig', 'Validate(Value)');
                CheckValueUniqueness(Rec, Value);
                DeleteTranslationsConditionally(xRec, Value);
            end;
        }
        field(4; Blocked; Boolean)
        {
            trigger OnValidate()
            var
                Log: Codeunit "NWS Log";
                Whole: Record "NWS Value";
                Snap: Record "NWS Value";
                SnapX: Record "NWS Value";
            begin
                Snap.Copy(Rec);
                SnapX.Copy(xRec);
                Log.Put('blocked rec', Log.Describe(Snap));
                Log.Put('blocked xrec', Log.Describe(SnapX));
                Log.Put('blocked exists', Format(Whole.Get(Rec."Attribute ID", Rec.ID)) + ' total=' + Format(Whole.Count()));
                Log.Append('trig', 'Validate(Blocked)');
            end;
        }
    }

    keys
    {
        key(PK; "Attribute ID", ID) { Clustered = true; }
        key(Key2; Value) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Append('trig', StrSubstNo('OnInsert(%1,%2)', "Attribute ID", ID));
    end;

    trigger OnModify()
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Append('trig', StrSubstNo('OnModify(%1,%2)', "Attribute ID", ID));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Append('trig', StrSubstNo('OnDelete(%1,%2)', "Attribute ID", ID));
    end;

    local procedure CheckValueUniqueness(ItemAttributeValue: Record "NWS Value"; NameToCheck: Text[250])
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Put('callee', Log.Describe(ItemAttributeValue));
        ItemAttributeValue.SetRange("Attribute ID", "Attribute ID");
        ItemAttributeValue.SetFilter(ID, '<>%1', ItemAttributeValue.ID);
        ItemAttributeValue.SetRange(Value, NameToCheck);
        Log.Put('own', Format(not ItemAttributeValue.IsEmpty()));
    end;

    local procedure DeleteTranslationsConditionally(ItemAttributeValue: Record "NWS Value"; NameToCheck: Text[250])
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Put('xrec copy', Log.Describe(ItemAttributeValue));
        if (ItemAttributeValue.Value <> '') and (ItemAttributeValue.Value <> NameToCheck) then
            Log.Put('xrec differs', 'yes');
    end;
}

table 95141 "NWS Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Last; Integer) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Append('trig', 'OnModify(Other)');
    end;

    trigger OnInsert()
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Append('trig', 'OnInsert(Other)');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "NWS Log";
    begin
        Log.Append('trig', 'OnDelete(Other)');
    end;
}

table 95142 "NWS Attr"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; ID; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; ID) { Clustered = true; }
    }

    procedure GetValues(): Text
    begin
        exit('values');
    end;

    procedure OpenValues()
    var
        V: Record "NWS Value";
    begin
        V.SetRange("Attribute ID", ID);
        Page.Run(Page::"NWS Values", V);
    end;
}

page 95143 "NWS Values"
{
    DataCaptionFields = "Attribute ID";
    PageType = List;
    SourceTable = "NWS Value";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                field(Value; Rec.Value) { }
                field(Blocked; Rec.Blocked) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        AttributeID: Integer;
    begin
        if Rec.GetFilter("Attribute ID") <> '' then
            AttributeID := Rec.GetRangeMin("Attribute ID");
        if AttributeID <> 0 then begin
            Rec.FilterGroup(2);
            Rec.SetRange("Attribute ID", AttributeID);
            Rec.FilterGroup(0);
        end;
    end;
}

page 95144 "NWS Attrs"
{
    PageType = List;
    SourceTable = "NWS Attr";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                field(Name; Rec.Name) { }
                field(Values; Rec.GetValues())
                {
                    trigger OnDrillDown()
                    begin
                        Rec.TestField(Name);
                        CurrPage.SaveRecord();
                        Rec.OpenValues();
                    end;
                }
            }
        }
    }
}

codeunit 95145 "NWS Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Reset()
    begin
        Clear(Entries);
    end;

    procedure Put(Slot: Text; NewValue: Text)
    begin
        Entries.Set(Slot, NewValue);
    end;

    procedure Append(Slot: Text; NewValue: Text)
    var
        Old: Text;
    begin
        if Entries.Get(Slot, Old) then
            Entries.Set(Slot, Old + ' ' + NewValue)
        else
            Entries.Set(Slot, NewValue);
    end;

    procedure Take(Slot: Text): Text
    var
        Found: Text;
    begin
        if not Entries.Get(Slot, Found) then
            exit('(not called)');
        exit(Found);
    end;

    procedure TakeTrig(): Text
    var
        Found: Text;
    begin
        Found := Take('trig');
        Entries.Remove('trig');
        exit(Found);
    end;

    procedure Describe(var R: Record "NWS Value"): Text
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
        Res += StrSubstNo(' grp=%1 n=%2 key=%3', Grp, R.Count(), R.CurrentKey());
        Res += StrSubstNo(' attr=%1 id=%2 value=%3 blocked=%4', R."Attribute ID", R.ID, R.Value, R.Blocked);
        exit(Res + ' view=' + R.GetView());
    end;
}

codeunit 95146 "NWS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NWS Log";

    local procedure Setup()
    var
        V: Record "NWS Value";
        A: Record "NWS Attr";
        O: Record "NWS Other";
    begin
        Log.Reset();
        V.DeleteAll();
        A.DeleteAll();
        O.DeleteAll();
        AddValue(1, 1, 'alpha');
        AddValue(1, 2, 'beta');
        AddValue(1, 3, 'gamma');
        AddValue(2, 1, 'delta');
        A.ID := 1;
        A.Name := 'First';
        A.Insert();
        O.Code := 'X';
        O.Last := 5;
        O.Insert();
        Commit();
        Log.Reset();
    end;

    local procedure AddValue(Attr: Integer; NewId: Integer; NewValue: Text[250])
    var
        V: Record "NWS Value";
    begin
        V."Attribute ID" := Attr;
        V.ID := NewId;
        V.Value := NewValue;
        V.Insert(false);
    end;

    local procedure DrillDownValues(var Values: TestPage "NWS Values")
    var
        Attrs: TestPage "NWS Attrs";
    begin
        Attrs.OpenEdit();
        Attrs.GotoKey(1);
        Values.Trap();
        Attrs.Values.DrillDown();
        Attrs.Close();
    end;

    local procedure Rows(): Text
    var
        V: Record "NWS Value";
        Res: Text;
    begin
        if V.FindSet() then
            repeat
                Res += StrSubstNo('(%1,%2,%3,%4)', V."Attribute ID", V.ID, V.Value, V.Blocked);
            until V.Next() = 0;
        exit(Res);
    end;

    local procedure OtherRow(): Text
    var
        O: Record "NWS Other";
    begin
        if O.Get('X') then
            exit(Format(O.Last));
        exit('gone');
    end;

    local procedure DoWrite(var Observer: Codeunit "Probe Observer"; W: Integer; Attr: Integer)
    var
        V: Record "NWS Value";
        O: Record "NWS Other";
    begin
        case W of
            1:
                begin
                    O.Get('X');
                    O.Last := 6;
                    O.Modify(false);
                end;
            2:
                begin
                    O.Get('X');
                    O.Last := 6;
                    O.Modify(true);
                end;
            3:
                begin
                    V.Get(1, 2);
                    V.Value := 'beta2';
                    V.Modify(false);
                end;
            4:
                begin
                    V.Get(1, 2);
                    V.Value := 'beta2';
                    V.Modify(true);
                end;
            5:
                begin
                    V.Get(2, 1);
                    V.Value := 'delta2';
                    V.Modify(false);
                end;
            6:
                begin
                    V.Get(1, 1);
                    V.Value := 'alpha2';
                    V.Modify(false);
                end;
            7:
                begin
                    V.SetRange("Attribute ID", 1);
                    V.ModifyAll(Blocked, true);
                end;
            8:
                V.ModifyAll(Blocked, true);
            9:
                begin
                    V."Attribute ID" := 1;
                    V.ID := 9;
                    V.Value := 'nine';
                    V.Insert(false);
                end;
            10:
                begin
                    V."Attribute ID" := Attr;
                    V.ID := 0;
                    V.Value := 'samekey';
                    V.Insert(false);
                end;
            11:
                begin
                    O.Get('X');
                    O.Delete(false);
                end;
            12:
                begin
                    V.Get(1, 2);
                    V.Delete(false);
                end;
            13:
                begin
                    V.Get(1, 1);
                    V.Delete(false);
                end;
            14:
                begin
                    V.SetRange("Attribute ID", 1);
                    V.DeleteAll(false);
                end;
            15:
                begin
                    V.Get(2, 1);
                    V.Delete(false);
                end;
            16:
                begin
                    V.Get(1, 2);
                    V.Rename(1, 5);
                end;
            17:
                begin
                    O.ModifyAll(Last, 7);
                end;
            18:
                begin
                    V.SetRange("Attribute ID", 1);
                    V.SetRange(ID, 2);
                    V.ModifyAll(Blocked, true);
                end;
            19:
                O.DeleteAll(false);
            20:
                begin
                    V.SetRange("Attribute ID", 2);
                    V.DeleteAll(false);
                end;
            21:
                begin
                    V.SetRange("Attribute ID", 2);
                    V.ModifyAll(Blocked, true);
                end;
        end;
    end;

    local procedure NewWrite(var Observer: Codeunit "Probe Observer"; Direct: Boolean; W: Integer; Guard: Integer)
    var
        Values: TestPage "NWS Values";
        Attr: Integer;
    begin
        Setup();
        if Direct then begin
            Values.OpenEdit();
            Attr := 0;
        end else begin
            DrillDownValues(Values);
            Attr := 1;
        end;
        Observer.Observe('current before New', Values.Value.Value);
        Values.New();
        Observer.Observe('rows after New', Rows());
        Observer.Observe('trig New', Log.TakeTrig());
        DoWrite(Observer, W, Attr);
        Observer.Observe('trig write', Log.TakeTrig());
        if Guard = 1 then begin
            asserterror Values.Value.SetValue('pagenew');
            Observer.ObserveError('SetValue');
        end else
            Values.Value.SetValue('pagenew');
        Observer.Observe('page value', Values.Value.Value);
        Observer.Observe('rows after SetValue', Rows());
        Observer.Observe('trig SetValue', Log.TakeTrig());
        if Guard = 2 then begin
            asserterror Values.Close();
            Observer.ObserveError('Close');
        end else
            Values.Close();
        Observer.Observe('rows', Rows());
        Observer.Observe('other', OtherRow());
        ObserveHandOn(Observer);
    end;

    local procedure ObserveHandOn(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('rec', Log.Take('rec'));
        Observer.Observe('xrec', Log.Take('xrec'));
        Observer.Observe('exists', Log.Take('exists'));
        Observer.Observe('callee', Log.Take('callee'));
        Observer.Observe('own', Log.Take('own'));
        Observer.Observe('xrec copy', Log.Take('xrec copy'));
        Observer.Observe('xrec differs', Log.Take('xrec differs'));
    end;

    local procedure LaterWrite(var Observer: Codeunit "Probe Observer"; W: Integer)
    var
        Values: TestPage "NWS Values";
        V: Record "NWS Value";
        O: Record "NWS Other";
    begin
        Setup();
        DrillDownValues(Values);
        Values.New();
        Values.Value.SetValue('pagenew');
        Observer.Observe('rows after first SetValue', Rows());
        Observer.Observe('trig first', Log.TakeTrig());
        case W of
            1:
                begin
                    O.Get('X');
                    O.Last := 6;
                    O.Modify(false);
                end;
            2:
                begin
                    V.Get(1, 2);
                    V.Value := 'beta2';
                    V.Modify(false);
                end;
            3:
                begin
                    if V.Get(1, 0) then begin
                        V.Value := 'changed';
                        V.Modify(false);
                        Observer.Observe('new row', 'modified');
                    end else
                        Observer.Observe('new row', 'not stored');
                end;
            4:
                begin
                    if V.Get(1, 0) then begin
                        V.Delete(false);
                        Observer.Observe('new row', 'deleted');
                    end else
                        Observer.Observe('new row', 'not stored');
                end;
            5:
                V.ModifyAll(Blocked, false);
        end;
        Observer.Observe('trig write', Log.TakeTrig());
        Values.Blocked.SetValue(true);
        Observer.Observe('page value', Values.Value.Value);
        Observer.Observe('page blocked', Format(Values.Blocked.AsBoolean()));
        Observer.Observe('rows after second SetValue', Rows());
        Observer.Observe('trig second', Log.TakeTrig());
        Values.Close();
        Observer.Observe('rows', Rows());
        Observer.Observe('other', OtherRow());
        Observer.Observe('blocked rec', Log.Take('blocked rec'));
        Observer.Observe('blocked xrec', Log.Take('blocked xrec'));
        Observer.Observe('blocked exists', Log.Take('blocked exists'));
    end;

    [Test]
    procedure New_ModifyOtherTable_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 1, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '6');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyOtherTableTrigger_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 2, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', 'OnModify(Other)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '6');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyOtherRowInView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 3, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyOtherRowInViewTrigger_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 4, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', 'OnModify(1,2)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyRowOutsideView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 5, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta2,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta2,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyCurrentRow_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 6, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha2,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha2,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllInView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 7, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(1,0)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllTable_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 8, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,Yes)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(1,0)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,Yes)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_InsertRowInView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 9, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(1,9,nine,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(1,9,nine,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=5');
        Observer.Expect('callee', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_InsertNewRowKeyErrorAtClose_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 10, 2);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,0,samekey,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('Close|text', 'The record in table NWS Value already exists. Identification fields and values: Attribute ID=''1'',ID=''0''');
        Observer.Expect('Close|code', 'TestWrapped');
        Observer.Expect('rows', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'Yes total=5');
        Observer.Expect('callee', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteOtherTable_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 11, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', 'gone');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteOtherRowInView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 12, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=2 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=2 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteCurrentRow_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 13, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=2 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=2 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteAllInView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 14, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,0,pagenew,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(1,0)');
        Observer.Expect('rows', '(1,0,pagenew,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=0 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=0 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=1');
        Observer.Expect('callee', 'temp=No grp=0 n=1 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=1 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteRowOutsideView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 15, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_RenameOtherRowInView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 16, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,3,gamma,No)(1,5,beta,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,3,gamma,No)(1,5,beta,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllOtherTable_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 17, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '7');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllOneRowInView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 18, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,Yes)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(1,0)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,Yes)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteAllOtherTable_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 19, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', 'gone');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteAllRowsOutsideView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 20, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(1,0)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllRowsOutsideView_DrillDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, false, 21, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,Yes)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(1,0)');
        Observer.Expect('rows', '(1,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,Yes)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=1 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyOtherTable_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 1, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '6');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyOtherTableTrigger_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 2, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', 'OnModify(Other)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '6');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyOtherRowInView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 3, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyOtherRowInViewTrigger_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 4, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', 'OnModify(1,2)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyRowOutsideView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 5, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta2,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta2,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyCurrentRow_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 6, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha2,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha2,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllInView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 7, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(0,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(0,0)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllTable_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 8, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(0,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,Yes)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(0,0)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,Yes)(1,2,beta,Yes)(1,3,gamma,Yes)(2,1,delta,Yes)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_InsertRowInView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 9, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(1,9,nine,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(1,9,nine,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=5');
        Observer.Expect('callee', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_InsertNewRowKeyErrorAtClose_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 10, 2);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(0,0,samekey,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('Close|text', 'The record in table NWS Value already exists. Identification fields and values: Attribute ID=''0'',ID=''0''');
        Observer.Expect('Close|code', 'TestWrapped');
        Observer.Expect('rows', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'Yes total=5');
        Observer.Expect('callee', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=5 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteOtherTable_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 11, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', 'gone');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteOtherRowInView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 12, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteCurrentRow_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 13, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteAllInView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 14, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(0,0,pagenew,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(0,0)');
        Observer.Expect('rows', '(0,0,pagenew,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=1 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=1 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=1');
        Observer.Expect('callee', 'temp=No grp=0 n=1 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=1 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteRowOutsideView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 15, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_RenameOtherRowInView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 16, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,3,gamma,No)(1,5,beta,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,3,gamma,No)(1,5,beta,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllOtherTable_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 17, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '7');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllOneRowInView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 18, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,Yes)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(0,0)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,Yes)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteAllOtherTable_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 19, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig SetValue', 'Validate(Value)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', 'gone');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_DeleteAllRowsOutsideView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 20, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(0,0)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=3');
        Observer.Expect('callee', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=3 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure New_ModifyAllRowsOutsideView_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewWrite(Observer, true, 21, 0);
        Observer.Expect('current before New', 'alpha');
        Observer.Expect('rows after New', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig New', '(not called)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('rows after SetValue', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,Yes)');
        Observer.Expect('trig SetValue', 'Validate(Value) OnInsert(0,0)');
        Observer.Expect('rows', '(0,0,pagenew,No)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,Yes)');
        Observer.Expect('other', '5');
        Observer.Expect('rec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('exists', 'No total=4');
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'No');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID attr=0 id=0 value= blocked=No view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure Later_ModifyOtherTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LaterWrite(Observer, 1);
        Observer.Expect('rows after first SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig first', 'Validate(Value)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('page blocked', 'Yes');
        Observer.Expect('rows after second SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig second', 'Validate(Blocked)');
        Observer.Expect('rows', '(1,0,pagenew,Yes)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '6');
        Observer.Expect('blocked rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=Yes view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked exists', 'No total=4');
        Observer.Verify();
    end;

    [Test]
    procedure Later_ModifyOtherRowInView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LaterWrite(Observer, 2);
        Observer.Expect('rows after first SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig first', 'Validate(Value)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('page blocked', 'Yes');
        Observer.Expect('rows after second SetValue', '(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig second', 'Validate(Blocked)');
        Observer.Expect('rows', '(1,0,pagenew,Yes)(1,1,alpha,No)(1,2,beta2,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('blocked rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=Yes view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked exists', 'No total=4');
        Observer.Verify();
    end;

    [Test]
    procedure Later_ModifyNewRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LaterWrite(Observer, 3);
        Observer.Expect('rows after first SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig first', 'Validate(Value)');
        Observer.Expect('new row', 'not stored');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('page blocked', 'Yes');
        Observer.Expect('rows after second SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig second', 'Validate(Blocked)');
        Observer.Expect('rows', '(1,0,pagenew,Yes)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('blocked rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=Yes view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked exists', 'No total=4');
        Observer.Verify();
    end;

    [Test]
    procedure Later_DeleteNewRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LaterWrite(Observer, 4);
        Observer.Expect('rows after first SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig first', 'Validate(Value)');
        Observer.Expect('new row', 'not stored');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('page blocked', 'Yes');
        Observer.Expect('rows after second SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig second', 'Validate(Blocked)');
        Observer.Expect('rows', '(1,0,pagenew,Yes)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('blocked rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=Yes view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked exists', 'No total=4');
        Observer.Verify();
    end;

    [Test]
    procedure Later_ModifyAllTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        LaterWrite(Observer, 5);
        Observer.Expect('rows after first SetValue', '(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig first', 'Validate(Value)');
        Observer.Expect('trig write', '(not called)');
        Observer.Expect('page value', 'pagenew');
        Observer.Expect('page blocked', 'Yes');
        Observer.Expect('rows after second SetValue', '(1,0,pagenew,Yes)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('trig second', 'Validate(Blocked) OnInsert(1,0)');
        Observer.Expect('rows', '(1,0,pagenew,Yes)(1,1,alpha,No)(1,2,beta,No)(1,3,gamma,No)(2,1,delta,No)');
        Observer.Expect('other', '5');
        Observer.Expect('blocked rec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=Yes view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked xrec', 'temp=No g0={Attribute ID: 1} g2={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID attr=1 id=0 value=pagenew blocked=No view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Expect('blocked exists', 'No total=4');
        Observer.Verify();
    end;
}
