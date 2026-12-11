// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 81500..81513 (BTS Value, BTS Map, BTS Attr, BTS Values, BTS Attrs,
//   BTS Attr Card, BTS Translations, BTS Log, BTS Sender, BTS Target, BTS Subscriber, BTS Scoped Subscriber, BTS Scope Page Tests)
// local object: the table's OnValidate and its own procedures that take a record of the same table by value are what is under test.
// Probe (al-runner issue 8973, the neighbors of ByValueTriggerHandlerView.al): the same table shape as table 7501 (OnValidate calls
//   its own CheckValueUniqueness(Rec, Value) and DeleteTranslationsConditionally(xRec, Value), which get the record by value) with
//   what that file leaves out:
//   - Direct_Scope_*: the test procedure carries [Scope('OnPrem')], with and without a [HandlerFunctions] confirm handler, and
//     Direct_Handler_Only without the scope; the Validate of the record is driven by a plain Validate and Modify of the test;
//   - Page_*: the Validate is driven by a TestPage of a list page that has an OnOpenPage which moves the opening filter to filter
//     group 2, a DataCaptionFields property, and an action group whose action has RunObject and RunPageLink; opened by a drilldown
//     of a list page (List) or of a card page (Card), in the modes full (xRec compare, TestField, HasBeenUsed, both hand-ons) and plain;
//   - Page_List_DrillDown_*_UnrelatedWrite / _SameTableWrite: a write between Values.New() and SetValue (a row of an unrelated table,
//     as a number series update; a row of the same table with another attribute) changes nothing for the hand-on: the callee's by-value
//     copy and xRec copy have the fresh view (no filter, group 0, primary key); with the same-table write the whole table has 5 rows
//     (Count 5), with the unrelated write 4;
//   - Report_*: a report (sender) fires an event (IntegrationEvent, include sender) from OnAfterGetRecord of its data item and passes
//     the data item record by value; the subscriber hands the row on (var) to another procedure of the sender that calls
//     SetRecFilter and SetTableView of a second report; run with Run and with RunModal, and with a subscriber that carries
//     [Scope('OnPrem')].
//   The callee reads (callee) its view: filters of groups -1 to 6, filter group, Count, key, order, the key fields and Value, GetView;
//   then (own) sets its own filters and reads again; (xrec copy) the by-value xRec copy reads the same; the test reads its record
//   after the trigger (caller). In the report cells: (item) the data item row in the event, (hand on) the row in the subscriber,
//   (after) after SetRecFilter, (target) the second report's data item at OnPreDataItem, (subscriber after) the subscriber's row.
// Facts (observed, the same on 27.5, 28.5 and 29.0; see the Expect lines):
//   - Direct_*: [Scope('OnPrem')] on the test procedure, with or without a handler, changes nothing: the callee's by-value copy has the
//     fresh view (no filter in any group, filter group 0, primary key, whole table, Count 4) with the caller's field values; the
//     by-value xRec copy is fresh too, with the old Value; the caller keeps its group-0 filter (Count 3);
//   - Page_*: the same fresh view for a new row added on a list page that has OnOpenPage, DataCaptionFields and an action group with
//     RunObject and RunPageLink, opened by a drilldown of a list page or of a card page, in the modes full and plain (id 0 for the new
//     row, the old Value empty);
//   - Report_*: the event argument that carries the data item row (by value, filters of the data item: Attribute ID, ID and the
//     data item's own where filter in group 2) has the fresh view in the subscriber; the subscriber's own SetRecFilter and the second
//     report's data item see only the row; the same with a subscriber that carries [Scope('OnPrem')], with Run and with RunModal.
// BC versions: 27.5, 28.5, 29.0
table 81500 "BTS Value"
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
                Log: Codeunit "BTS Page Log";
                Mode: Text;
            begin
                Mode := Log.Mode();
                case Mode of
                    'plain':
                        CheckValueUniqueness(Rec, Value);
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
        field(4; Blocked; Boolean) { }
    }

    keys
    {
        key(PK; "Attribute ID", ID) { Clustered = true; }
        key(Key2; Value) { }
    }

    procedure HasBeenUsed(): Boolean
    var
        Map: Record "BTS Map";
    begin
        Map.SetRange("Attribute ID", "Attribute ID");
        Map.SetRange("Value ID", ID);
        exit(not Map.IsEmpty());
    end;

    local procedure CheckValueUniqueness(ItemAttributeValue: Record "BTS Value"; NameToCheck: Text[250])
    var
        Log: Codeunit "BTS Page Log";
    begin
        Log.Put('callee', Log.Describe(ItemAttributeValue));
        ItemAttributeValue.SetRange("Attribute ID", "Attribute ID");
        ItemAttributeValue.SetFilter(ID, '<>%1', ItemAttributeValue.ID);
        ItemAttributeValue.SetRange(Value, NameToCheck);
        if not ItemAttributeValue.IsEmpty() then
            Error('exists');
        Log.Put('own', Log.Describe(ItemAttributeValue));
    end;

    local procedure DeleteTranslationsConditionally(ItemAttributeValue: Record "BTS Value"; NameToCheck: Text[250])
    var
        Log: Codeunit "BTS Page Log";
    begin
        Log.Put('xrec copy', Log.Describe(ItemAttributeValue));
        if (ItemAttributeValue.Value <> '') and (ItemAttributeValue.Value <> NameToCheck) then
            Log.Put('xrec differs', 'yes');
    end;
}

table 81501 "BTS Map"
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

table 81502 "BTS Attr"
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
        V: Record "BTS Value";
    begin
        V.SetRange("Attribute ID", ID);
        Page.Run(Page::"BTS Values", V);
    end;
}

page 81503 "BTS Values"
{
    DataCaptionFields = "Attribute ID";
    PageType = List;
    SourceTable = "BTS Value";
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

    actions
    {
        area(processing)
        {
            group(Process)
            {
                Caption = 'Process';
                action(Translations)
                {
                    Caption = 'Translations';
                    Image = Translations;
                    RunObject = Page "BTS Translations";
                    RunPageLink = "Attribute ID" = field("Attribute ID"), "Value ID" = field(ID);
                    ToolTip = 'Opens translations.';
                }
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';
                actionref(Translations_Promoted; Translations)
                {
                }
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

page 81504 "BTS Translations"
{
    PageType = List;
    SourceTable = "BTS Map";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                field("Value ID"; Rec."Value ID") { }
            }
        }
    }
}

page 81505 "BTS Attrs"
{
    PageType = List;
    SourceTable = "BTS Attr";
    CardPageId = "BTS Attr Card";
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

page 81506 "BTS Attr Card"
{
    PageType = Card;
    SourceTable = "BTS Attr";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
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

table 81513 "BTS Other"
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
}

codeunit 81507 "BTS Page Log"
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

    procedure Describe(var R: Record "BTS Value"): Text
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

report 81508 "BTS Sender"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "BTS Value")
        {
            DataItemTableView = sorting(Value) where(Blocked = const(false));

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "BTS Page Log";
            begin
                Log.Put('item', Log.Describe(Row));
                OnRowAfterGet(Row);
                OnRowAfterGetScoped(Row);
                CurrReport.Break();
            end;
        }
    }

    procedure CreateFrom(var R: Record "BTS Value"; Slot: Text)
    var
        Target: Report "BTS Target";
        Log: Codeunit "BTS Page Log";
    begin
        Log.Put(Slot + ' hand on', Log.Describe(R));
        R.SetRecFilter();
        Log.Put(Slot + ' after', Log.Describe(R));
        Target.SetTableView(R);
        Target.UseRequestPage(false);
        Target.RunModal();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnRowAfterGet(R: Record "BTS Value")
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnRowAfterGetScoped(R: Record "BTS Value")
    begin
    end;
}

report 81509 "BTS Target"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; "BTS Value")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "BTS Page Log";
            begin
                Log.Put('target', Log.Describe(T));
                CurrReport.Break();
            end;
        }
    }
}

codeunit 81510 "BTS Page Subscriber"
{
    [EventSubscriber(ObjectType::Report, Report::"BTS Sender", 'OnRowAfterGet', '', true, false)]
    local procedure OnRow(R: Record "BTS Value"; sender: Report "BTS Sender")
    var
        Log: Codeunit "BTS Page Log";
    begin
        if R."Attribute ID" <> 1 then
            exit;
        sender.CreateFrom(R, 'plain');
        Log.Put('plain subscriber after', Log.Describe(R));
    end;
}

codeunit 81511 "BTS Scoped Subscriber"
{
    [EventSubscriber(ObjectType::Report, Report::"BTS Sender", 'OnRowAfterGetScoped', '', true, false)]
    [Scope('OnPrem')]
    local procedure OnRow(R: Record "BTS Value"; sender: Report "BTS Sender")
    var
        Log: Codeunit "BTS Page Log";
    begin
        if R."Attribute ID" <> 1 then
            exit;
        sender.CreateFrom(R, 'scoped');
        Log.Put('scoped subscriber after', Log.Describe(R));
    end;
}

codeunit 81512 "BTS Scope Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BTS Page Log";
        Answer: Boolean;

    local procedure Setup(NewMode: Text; Used: Boolean)
    var
        V: Record "BTS Value";
        M: Record "BTS Map";
        A: Record "BTS Attr";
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
        V: Record "BTS Value";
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
        V: Record "BTS Value";
    begin
        V.SetRange("Attribute ID", 1);
        V.FindFirst();
        V.Validate(Value, NewName);
        V.Modify();
        Log.Put('caller', Log.Describe(V));
    end;

    local procedure DrillDownValues(var Values: TestPage "BTS Values"; FromCard: Boolean)
    var
        Attrs: TestPage "BTS Attrs";
        Card: TestPage "BTS Attr Card";
    begin
        Attrs.OpenEdit();
        Attrs.GotoKey(1);
        if FromCard then begin
            Card.Trap();
            Attrs.Edit().Invoke();
            Values.Trap();
            Card.Values.DrillDown();
            Card.Close();
        end else begin
            Values.Trap();
            Attrs.Values.DrillDown();
        end;
        Attrs.Close();
    end;

    local procedure NewPageRow(Mode: Text; FromCard: Boolean)
    var
        Values: TestPage "BTS Values";
    begin
        Setup(Mode, false);
        DrillDownValues(Values, FromCard);
        Values.New();
        Values.Value.SetValue('pagenew');
        Values.Close();
    end;

    // The test writes between New() and SetValue: Write 1 = a row of an unrelated table (as a number series update), 2 = a row of the
    // same table (another attribute).
    local procedure NewPageRowWithWrite(Mode: Text; Write: Integer)
    var
        Values: TestPage "BTS Values";
        Other: Record "BTS Other";
        V: Record "BTS Value";
    begin
        Setup(Mode, false);
        Other.DeleteAll();
        DrillDownValues(Values, false);
        Values.New();
        if Write = 1 then begin
            Other.Code := 'X';
            Other.Last := 1;
            Other.Insert();
        end else begin
            V."Attribute ID" := 2;
            V.ID := 9;
            V.Value := 'other';
            V.Insert(false);
        end;
        Values.Value.SetValue('pagenew');
        Values.Close();
    end;

    local procedure RunSender(Direct: Boolean)
    var
        V: Record "BTS Value";
        Rep: Report "BTS Sender";
    begin
        Commit();
        V.SetRange("Attribute ID", 1);
        V.SetFilter(ID, '>0');
        Rep.SetTableView(V);
        Rep.UseRequestPage(false);
        if Direct then
            Rep.Run()
        else
            Rep.RunModal();
    end;

    local procedure ObserveReport(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('item', Log.Take('item'));
        Observer.Observe('plain hand on', Log.Take('plain hand on'));
        Observer.Observe('plain after', Log.Take('plain after'));
        Observer.Observe('plain subscriber after', Log.Take('plain subscriber after'));
        Observer.Observe('scoped hand on', Log.Take('scoped hand on'));
        Observer.Observe('scoped after', Log.Take('scoped after'));
        Observer.Observe('scoped subscriber after', Log.Take('scoped subscriber after'));
        Observer.Observe('target', Log.Take('target'));
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    [Scope('OnPrem')]
    procedure Direct_Scope_Handler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', false);
        Answer := false;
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
    [Scope('OnPrem')]
    procedure Direct_Scope_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('full', false);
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
    procedure Direct_Handler_Only()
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
    [Scope('OnPrem')]
    procedure Page_List_DrillDown_Full()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewPageRow('full', false);
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>0, Value: pagenew} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>0),Value=FILTER(pagenew))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value= view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [Test]
    [Scope('OnPrem')]
    procedure Page_Card_DrillDown_Full()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewPageRow('full', true);
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>0, Value: pagenew} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>0),Value=FILTER(pagenew))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value= view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [Test]
    [Scope('OnPrem')]
    procedure Page_List_DrillDown_Plain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewPageRow('plain', false);
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>0, Value: pagenew} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>0),Value=FILTER(pagenew))');
        Observer.Expect('xrec copy', '(not called)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [Test]
    [Scope('OnPrem')]
    procedure Page_List_DrillDown_Full_UnrelatedWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewPageRowWithWrite('full', 1);
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>0, Value: pagenew} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>0),Value=FILTER(pagenew))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=0 value= view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [Test]
    [Scope('OnPrem')]
    procedure Page_List_DrillDown_Full_SameTableWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewPageRowWithWrite('full', 2);
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=5 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('own', 'temp=No g0={Attribute ID: 1, ID: <>0, Value: pagenew} grp=0 n=0 key=Attribute ID,ID asc=Yes attr=1 id=0 value=pagenew view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(<>0),Value=FILTER(pagenew))');
        Observer.Expect('xrec copy', 'temp=No grp=0 n=5 key=Attribute ID,ID asc=Yes attr=1 id=0 value= view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('xrec differs', '(not called)');
        Observer.Expect('caller', '(not called)');
        Observer.Verify();
    end;

    [Test]
    [Scope('OnPrem')]
    procedure Page_List_DrillDown_Plain_UnrelatedWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewPageRowWithWrite('plain', 1);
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
    procedure Report_RunModal_Handler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('plain', false);
        RunSender(false);
        ObserveReport(Observer);
        UseHandler();
        Observer.Expect('item', 'temp=No g0={Attribute ID: 1, ID: >0} g2={Blocked: No} grp=0 n=3 key=Value asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Value) WHERE(Attribute ID=FILTER(1),ID=FILTER(>0))');
        Observer.Expect('plain hand on', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('plain after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('plain subscriber after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('scoped hand on', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('scoped after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('scoped subscriber after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('target', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=0 id=0 value= view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Verify();
    end;




    [Test]
    procedure Report_Run_Plain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup('plain', false);
        RunSender(true);
        ObserveReport(Observer);
        Observer.Expect('item', 'temp=No g0={Attribute ID: 1, ID: >0} g2={Blocked: No} grp=0 n=3 key=Value asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Value) WHERE(Attribute ID=FILTER(1),ID=FILTER(>0))');
        Observer.Expect('plain hand on', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('plain after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('plain subscriber after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('scoped hand on', 'temp=No grp=0 n=4 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID)');
        Observer.Expect('scoped after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('scoped subscriber after', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=1 id=1 value=alpha view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Expect('target', 'temp=No g0={Attribute ID: 1, ID: 1} grp=0 n=1 key=Attribute ID,ID asc=Yes attr=0 id=0 value= view=VERSION(1) SORTING(Attribute ID,ID) WHERE(Attribute ID=FILTER(1),ID=FILTER(1))');
        Observer.Verify();
    end;




    [ConfirmHandler]
    procedure ConfirmHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Reply := Answer;
    end;
}
