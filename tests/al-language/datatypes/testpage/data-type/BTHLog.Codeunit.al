// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 82100..82106 (BTH Value, BTH Map, BTH Attr, BTH Values, BTH Attrs,
//   BTH Log, BTH Trigger Handler Tests)
// local object: the table's OnValidate and its own procedures that take a record of the same table by value are what is under test.
// Probe (al-runner issue 8973, group A, the shape of Base Application table 7501 "Item Attribute Value" with the test that drives it):
//   the OnValidate of a field calls its own table's CheckValueUniqueness(Rec, Value) and DeleteTranslationsConditionally(xRec, Value),
//   which get the record by value, while the caller's record holds a group-0 filter after FindFirst. Already measured by
//   ByValueHandOnView.al (group A) and ByValueTriggerOwnProcView.al: the plain trigger. Cells here, what runs before the hand-on and
//   what drives the Validate (the neighbors those files leave out); the OnValidate has a mode per cell:
//   - Plain_NoHandler (control), Plain_HandlerFunctions (the test has [HandlerFunctions]);
//   - TestFieldBeforeHandOn: TestField(Value) before the hand-on; XRecCompareBeforeHandOn: an xRec compare with exit before it;
//   - Full_*: xRec compare, TestField, HasBeenUsed() with Confirm, the hand-on, then the by-value xRec copy; not used (no Confirm
//     asked) and used with a ConfirmHandler; ConfirmOnly_Used: HasBeenUsed() and Confirm before the hand-on;
//   - Full_*_ByValueHelperBefore_Modify: a by-value helper that inserts into another table runs on the caller's record before the
//     Validate, then Validate and Modify;
//   - TestPage_*: the Validate is driven by a TestPage of the table (a list opened by Page.Run from a drilldown with a filter on the
//     attribute): a new row, and an existing row changed with a Confirm handler.
//   The callee reads (callee) its view: filters of groups -1 to 6, filter group, Count, key, order, the key fields and Value, GetView;
//   then (own) it sets its own filters and reads again; (xrec copy) the by-value xRec copy reads the same; the test reads its record
//   after the trigger (caller).
// Facts (observed, the same on 27.5, 28.5 and 29.0; see the Expect lines):
//   - in every cell the callee's by-value copy has the view of a fresh record: no filter in any group, filter group 0, the primary key,
//     ascending, Count of the whole table (4, the caller's filter selects 3), and the caller's field values as validated: the current row
//     (id=1, or id=0 for the new page row) and the new Value;
//   - the by-value xRec copy is fresh too, with the old Value (empty for a new page row);
//   - TestField, HasBeenUsed with Confirm, [HandlerFunctions] on the test, a by-value helper before the Validate and a TestPage-driven
//     Validate do not change this; the caller keeps its group-0 filter on Attribute ID and Count 3 afterwards.
//   - a [HandlerFunctions] handler the trigger does not call must still run; those tests call Confirm after recording their facts.
// BC versions: 27.5, 28.5, 29.0
table 82100 "BTH Value"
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
                Log: Codeunit "BTH Log";
                Mode: Text;
            begin
                Mode := Log.Mode();
                case Mode of
                    'plain':
                        CheckValueUniqueness(Rec, Value);
                    'testfield':
                        begin
                            TestField(Value);
                            CheckValueUniqueness(Rec, Value);
                        end;
                    'xrec':
                        begin
                            if xRec.Value = Value then
                                exit;
                            CheckValueUniqueness(Rec, Value);
                        end;
                    'confirm':
                        begin
                            if HasBeenUsed() then
                                if not Confirm('Rename the used value?') then
                                    Error('');
                            CheckValueUniqueness(Rec, Value);
                        end;
                    'full':
                        begin
                            if xRec.Value = Value then
                                exit;
                            TestField(Value);
                            if HasBeenUsed() then
                                if not Confirm('Rename the used value?') then
                                    Error('');
                            CheckValueUniqueness(Rec, Value);
                            DeleteTranslationsConditionally(xRec, Value);
                        end;
                end;
            end;
        }
    }

    keys
    {
        key(PK; "Attribute ID", ID) { Clustered = true; }
    }

    procedure HasBeenUsed(): Boolean
    var
        Map: Record "BTH Map";
    begin
        Map.SetRange("Attribute ID", "Attribute ID");
        Map.SetRange("Value ID", ID);
        exit(not Map.IsEmpty());
    end;

    local procedure CheckValueUniqueness(ItemAttributeValue: Record "BTH Value"; NameToCheck: Text[250])
    var
        Log: Codeunit "BTH Log";
    begin
        Log.Put('callee', Log.Describe(ItemAttributeValue));
        ItemAttributeValue.SetRange("Attribute ID", "Attribute ID");
        ItemAttributeValue.SetFilter(ID, '<>%1', ItemAttributeValue.ID);
        ItemAttributeValue.SetRange(Value, NameToCheck);
        if not ItemAttributeValue.IsEmpty() then
            Error('exists');
        Log.Put('own', Log.Describe(ItemAttributeValue));
    end;

    local procedure DeleteTranslationsConditionally(ItemAttributeValue: Record "BTH Value"; NameToCheck: Text[250])
    var
        Log: Codeunit "BTH Log";
    begin
        Log.Put('xrec copy', Log.Describe(ItemAttributeValue));
        if (ItemAttributeValue.Value <> '') and (ItemAttributeValue.Value <> NameToCheck) then
            Log.Put('xrec differs', 'yes');
    end;
}

table 82101 "BTH Map"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Attribute ID"; Integer) { }
        field(2; "Value ID"; Integer) { }
    }

    keys
    {
        key(PK; "Attribute ID", "Value ID") { Clustered = true; }
    }
}

table 82102 "BTH Attr"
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
        V: Record "BTH Value";
    begin
        V.SetRange("Attribute ID", ID);
        Page.Run(Page::"BTH Values", V);
    end;
}

page 82103 "BTH Values"
{
    PageType = List;
    SourceTable = "BTH Value";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                field(Value; Rec.Value) { }
            }
        }
    }
}

page 82104 "BTH Attrs"
{
    PageType = List;
    SourceTable = "BTH Attr";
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
                        Rec.OpenValues();
                    end;
                }
            }
        }
    }
}

codeunit 82105 "BTH Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];
        CurrentMode: Text;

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

    procedure Reset(NewMode: Text)
    begin
        Clear(Entries);
        CurrentMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurrentMode);
    end;

    procedure Describe(var R: Record "BTH Value"): Text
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
        Res += StrSubstNo(' grp=%1 n=%2 key=%3 asc=%4', Grp, R.Count(), R.CurrentKey(), R.Ascending());
        Res += StrSubstNo(' attr=%1 id=%2 value=%3', R."Attribute ID", R.ID, R.Value);
        exit(Res + ' view=' + R.GetView());
    end;
}

codeunit 82106 "BTH Trigger Handler Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BTH Log";
        Answer: Boolean;

    local procedure Setup(NewMode: Text; Used: Boolean)
    var
        V: Record "BTH Value";
        M: Record "BTH Map";
        A: Record "BTH Attr";
    begin
        Log.Reset(NewMode);
        V.DeleteAll();
        M.DeleteAll();
        A.DeleteAll();
        AddValue(1, 1, 'alpha');
        AddValue(1, 2, 'beta');
        AddValue(1, 3, 'gamma');
        AddValue(2, 1, 'delta');
        A.ID := 1;
        A.Name := 'First';
        A.Insert();
        if Used then begin
            M."Attribute ID" := 1;
            M."Value ID" := 1;
            M.Insert();
        end;
    end;

    local procedure AddValue(Attr: Integer; NewId: Integer; NewValue: Text[250])
    var
        V: Record "BTH Value";
    begin
        V."Attribute ID" := Attr;
        V.ID := NewId;
        V.Value := NewValue;
        V.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('callee', Log.Take('callee'));
        Observer.Observe('own', Log.Take('own'));
        Observer.Observe('xrec copy', Log.Take('xrec copy'));
        Observer.Observe('xrec differs', Log.Take('xrec differs'));
        Observer.Observe('caller', Log.Take('caller'));
    end;

    // A handler named by [HandlerFunctions] must run or the test fails: the cells whose trigger does not ask run it here, after the
    // Validate and after the facts of the cell were recorded.
    local procedure UseHandler()
    begin
        Answer := true;
        if not Confirm('Use the handler?') then
            Error('handler not used');
    end;

    local procedure Rename(NewName: Text[250])
    var
        V: Record "BTH Value";
    begin
        V.SetRange("Attribute ID", 1);
        V.FindFirst();
        V.Validate(Value, NewName);
        Log.Put('caller', Log.Describe(V));
    end;

    local procedure RenameWithHelper(NewName: Text[250])
    var
        V: Record "BTH Value";
    begin
        V.SetRange("Attribute ID", 1);
        V.FindFirst();
        Helper(V);
        V.Validate(Value, NewName);
        V.Modify();
        Log.Put('caller', Log.Describe(V));
    end;

    local procedure Helper(V: Record "BTH Value")
    var
        M: Record "BTH Map";
    begin
        M.Init();
        M."Attribute ID" := V."Attribute ID";
        M."Value ID" := V.ID + 100;
        M.Insert();
    end;

    local procedure OpenValues(var Values: TestPage "BTH Values")
    var
        Attrs: TestPage "BTH Attrs";
    begin
        Attrs.OpenEdit();
        Attrs.GotoKey(1);
        Values.Trap();
        Attrs.Values.DrillDown();
        Attrs.Close();
    end;

    [Test]
    procedure Plain_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('plain', false);
        Rename('new');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', '(not called)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure Plain_HandlerFunctions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('plain', false);
        Rename('new');
        ObserveAll(Observer);
        UseHandler();
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', '(not called)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldBeforeHandOn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('testfield', false);
        Rename('new');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', '(not called)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    procedure XRecCompareBeforeHandOn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('xrec', false);
        Rename('new');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', '(not called)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure Full_NotUsed_HandlerFunctions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', false);
        Rename('new');
        ObserveAll(Observer);
        UseHandler();
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', 'yes');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure Full_Used_ConfirmHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', true);
        Answer := true;
        Rename('new');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', 'yes');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure ConfirmOnly_Used_ConfirmHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('confirm', true);
        Answer := true;
        Rename('new');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', '(not called)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure Full_Used_ByValueHelperBefore_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', true);
        Answer := true;
        RenameWithHelper('new');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', 'yes');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure Full_NotUsed_ByValueHelperBefore_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', false);
        RenameWithHelper('new');
        ObserveAll(Observer);
        UseHandler();
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: new} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(new))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', 'yes');
        Observer.Expect('caller', 'temp=No g0={Attribute ID: 1} grp=0 n=3 key=Attribute ID,ID asc=Yes attr=1 id=1 value=new view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure TestPage_NewRow_Full_NotUsed()
    var
        Values: TestPage "BTH Values";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', false);
        OpenValues(Values);
        Values.New();
        Values.Value.SetValue('pagenew');
        Values.Close();
        ObserveAll(Observer);
        UseHandler();
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>0, Value: pagenew} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>0),Value=FILTER(pagenew))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value= view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_NewRow_Plain()
    var
        Values: TestPage "BTH Values";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('plain', false);
        OpenValues(Values);
        Values.New();
        Values.Value.SetValue('pagenew');
        Values.Close();
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>0, Value: pagenew} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>0),Value=FILTER(pagenew))');
        Observer.Expect('xrec copy', '(not called)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure TestPage_ExistingRow_Full_Used()
    var
        Values: TestPage "BTH Values";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', true);
        Answer := true;
        OpenValues(Values);
        Values.First();
        Values.Value.SetValue('pagechanged');
        Values.Close();
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=pagechanged view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>1, Value: pagechanged} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=1 value=pagechanged view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>1),Value=FILTER(pagechanged))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', 'yes');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [ConfirmHandler]
    procedure ConfirmHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Reply := Answer;
    end;
}
