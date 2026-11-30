// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 81990..81998 (BTB Row, BTB Source Report, BTB Target Report,
//   BTB Log, BTB Subscriber, BTB Hand On, BTB Plain Report, BTB Report Event Tests)
// local object: the report events, the reports' data items and DataItemTableView, and the procedure of the sender report are what
//   is under test.
// Probe (al-runner issue 8973, group B): a report raises an IntegrationEvent(true, false) with its data item record by value from
//   OnAfterGetRecord, while the data item holds a DataItemTableView (a declared secondary key and a const filter) and a filter set
//   by SetTableView. The subscriber hands its copy by var to a procedure of the sender report, which calls SetRecFilter and hands
//   the record to SetTableView of a second report and runs it. The shape of Base Application's report 5708 "Create Warehouse
//   Shipment" with codeunit 5995's subscriber. ByValueSubscriberView.al measured a report publisher raised from OnPreDataItem,
//   with no current row and no DataItemTableView. Cells:
//   - the sender shape with a SetTableView filter (the issue's shape), and without it;
//   - an event without IncludeSender whose subscriber hands its copy by var to a codeunit procedure that does the same;
//   - the subscriber calls SetRecFilter on its copy itself;
//   - (control) a report without DataItemTableView that raises the same kind of event from OnAfterGetRecord.
//   Readings: item (the data item at the event), sub (the subscriber's copy), sender before / sender after setrecfilter (the
//   record in the sender's procedure), target (the second report's data item in its OnPreDataItem: filters, Count, key), and sub
//   after (the subscriber's copy after the call). Each reading: filter group, filters of groups -1 to 6, Count, key, order,
//   the fields, GetView. The source report breaks after its first row.
// Facts (observed on a local BC 29.0 W1 Linux container; 27.5 and 28.5 by the local observe runs and the corpus CI):
//   - the data item holds the DataItemTableView key (Kind,Id), its where filter in filter group 2 and the SetTableView filter in
//     group 0;
//   - the subscriber's by-value copy has the view of a fresh record (no filter in groups -1 to 6, filter group 0, the primary key,
//     ascending, Count of the whole table) and the current row's fields, with and without IncludeSender and DataItemTableView;
//   - handed on by var, the sender report's procedure (or a codeunit procedure) sees that same fresh view; SetRecFilter puts the
//     current row's primary key filter in group 0 (Count 1); the second report's data item gets that filter from SetTableView;
//   - the subscriber's copy keeps the SetRecFilter filter after the call (the var hand-on changed it).
// BC versions: 27.5, 28.5, 29.0
table 81990 "BTB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Code[10]) { }
        field(3; Status; Option) { OptionMembers = Open,Released; }
        field(4; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByKind; Kind, Id) { }
    }
}

report 81991 "BTB Source Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "BTB Row")
        {
            DataItemTableView = sorting(Kind, Id) where(Status = const(Released));

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "BTB Log";
            begin
                Log.Put('item', Log.Describe(Row));
                OnRowSender(Row);
                OnRowNoSender(Row);
                CurrReport.Break();
            end;
        }
    }

    procedure CreateFromRow(var R: Record "BTB Row")
    var
        Target: Report "BTB Target Report";
        Log: Codeunit "BTB Log";
    begin
        Log.Put('sender before', Log.Describe(R));
        R.SetRecFilter();
        Log.Put('sender after setrecfilter', Log.Describe(R));
        Target.SetTableView(R);
        Target.UseRequestPage(false);
        Target.RunModal();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnRowSender(R: Record "BTB Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRowNoSender(R: Record "BTB Row")
    begin
    end;
}

report 81992 "BTB Target Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; "BTB Row")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "BTB Log";
            begin
                Log.Put('target', Log.Describe(T));
                CurrReport.Break();
            end;
        }
    }
}

report 81996 "BTB Plain Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(P; "BTB Row")
        {
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "BTB Log";
            begin
                Log.Put('item', Log.Describe(P));
                OnPlainRow(P);
                CurrReport.Break();
            end;
        }
    }

    [IntegrationEvent(true, false)]
    local procedure OnPlainRow(R: Record "BTB Row")
    begin
    end;
}

codeunit 81993 "BTB Log"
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

    procedure Describe(var R: Record "BTB Row"): Text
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
        Res += StrSubstNo(' id=%1 kind=%2 status=%3 name=%4', R.Id, R.Kind, R.Status, R.Name);
        exit(Res + ' view=' + R.GetView());
    end;
}

codeunit 81997 "BTB Hand On"
{
    procedure CreateFromRow(var R: Record "BTB Row")
    var
        Target: Report "BTB Target Report";
        Log: Codeunit "BTB Log";
    begin
        Log.Put('sender before', Log.Describe(R));
        R.SetRecFilter();
        Log.Put('sender after setrecfilter', Log.Describe(R));
        Target.SetTableView(R);
        Target.UseRequestPage(false);
        Target.RunModal();
    end;
}

codeunit 81994 "BTB Subscriber"
{
    [EventSubscriber(ObjectType::Report, Report::"BTB Source Report", 'OnRowSender', '', false, false)]
    local procedure HandleRowSender(var Sender: Report "BTB Source Report"; R: Record "BTB Row")
    var
        Log: Codeunit "BTB Log";
    begin
        case Log.Mode() of
            'sender':
                begin
                    Log.Put('sub', Log.Describe(R));
                    Sender.CreateFromRow(R);
                    Log.Put('sub after', Log.Describe(R));
                end;
            'setrecfilter':
                begin
                    Log.Put('sub', Log.Describe(R));
                    R.SetRecFilter();
                    Log.Put('sub after', Log.Describe(R));
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Report, Report::"BTB Source Report", 'OnRowNoSender', '', false, false)]
    local procedure HandleRowNoSender(R: Record "BTB Row")
    var
        HandOn: Codeunit "BTB Hand On";
        Log: Codeunit "BTB Log";
    begin
        if Log.Mode() <> 'nosender' then
            exit;
        Log.Put('sub', Log.Describe(R));
        HandOn.CreateFromRow(R);
        Log.Put('sub after', Log.Describe(R));
    end;

    [EventSubscriber(ObjectType::Report, Report::"BTB Plain Report", 'OnPlainRow', '', false, false)]
    local procedure HandlePlainRow(var Sender: Report "BTB Plain Report"; R: Record "BTB Row")
    var
        Log: Codeunit "BTB Log";
    begin
        if Log.Mode() <> 'plain' then
            exit;
        Log.Put('sub', Log.Describe(R));
        R.SetRecFilter();
        Log.Put('sub after', Log.Describe(R));
    end;
}

codeunit 81998 "BTB Report Event Tests"
{
    Subtype = Test;

    local procedure Setup(NewMode: Text)
    var
        R: Record "BTB Row";
        Log: Codeunit "BTB Log";
    begin
        Log.Reset(NewMode);
        R.DeleteAll();
        AddRow(1, 'K2', R.Status::Released, 'one');
        AddRow(2, 'K1', R.Status::Open, 'two');
        AddRow(3, 'K1', R.Status::Released, 'three');
        AddRow(4, 'K1', R.Status::Released, 'four');
        AddRow(5, 'K3', R.Status::Released, 'five');
    end;

    local procedure AddRow(NewId: Integer; NewKind: Code[10]; NewStatus: Integer; NewName: Text[30])
    var
        R: Record "BTB Row";
    begin
        R.Id := NewId;
        R.Kind := NewKind;
        R.Status := NewStatus;
        R.Name := NewName;
        R.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "BTB Log";
    begin
        Observer.Observe('item', Log.Take('item'));
        Observer.Observe('sub', Log.Take('sub'));
        Observer.Observe('sender before', Log.Take('sender before'));
        Observer.Observe('sender after setrecfilter', Log.Take('sender after setrecfilter'));
        Observer.Observe('target', Log.Take('target'));
        Observer.Observe('sub after', Log.Take('sub after'));
    end;

    [Test]
    procedure Sender_TableViewFilter_SetRecFilterSetTableView()
    var
        R: Record "BTB Row";
        Source: Report "BTB Source Report";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('sender');
        R.SetFilter(Id, '>=3');
        Source.SetTableView(R);
        Source.UseRequestPage(false);
        Source.RunModal();
        ObserveAll(Observer);
        Observer.Expect('item', 'temp=No g0={Id: >=3} g2={Status: Released} grp=0 n=3 key=Kind,Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Kind,Id) WHERE(Id=FILTER(>=3))');
        Observer.Expect('sub', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender before', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender after setrecfilter', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Expect('target', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=0 kind= status=Open name= view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Expect('sub after', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Verify();
    end;

    [Test]
    procedure Sender_NoTableViewFilter_SetRecFilterSetTableView()
    var
        Source: Report "BTB Source Report";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('sender');
        Source.UseRequestPage(false);
        Source.RunModal();
        ObserveAll(Observer);
        Observer.Expect('item', 'temp=No g2={Status: Released} grp=0 n=4 key=Kind,Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Kind,Id)');
        Observer.Expect('sub', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender before', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender after setrecfilter', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Expect('target', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=0 kind= status=Open name= view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Expect('sub after', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Verify();
    end;

    [Test]
    procedure NoSender_CodeunitHandOn_SetRecFilterSetTableView()
    var
        R: Record "BTB Row";
        Source: Report "BTB Source Report";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('nosender');
        R.SetFilter(Id, '>=3');
        Source.SetTableView(R);
        Source.UseRequestPage(false);
        Source.RunModal();
        ObserveAll(Observer);
        Observer.Expect('item', 'temp=No g0={Id: >=3} g2={Status: Released} grp=0 n=3 key=Kind,Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Kind,Id) WHERE(Id=FILTER(>=3))');
        Observer.Expect('sub', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender before', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender after setrecfilter', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Expect('target', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=0 kind= status=Open name= view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Expect('sub after', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Verify();
    end;

    [Test]
    procedure Sender_SubscriberSetRecFilter()
    var
        R: Record "BTB Row";
        Source: Report "BTB Source Report";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('setrecfilter');
        R.SetFilter(Id, '>=3');
        Source.SetTableView(R);
        Source.UseRequestPage(false);
        Source.RunModal();
        ObserveAll(Observer);
        Observer.Expect('item', 'temp=No g0={Id: >=3} g2={Status: Released} grp=0 n=3 key=Kind,Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Kind,Id) WHERE(Id=FILTER(>=3))');
        Observer.Expect('sub', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender before', '(not called)');
        Observer.Expect('sender after setrecfilter', '(not called)');
        Observer.Expect('target', '(not called)');
        Observer.Expect('sub after', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Verify();
    end;

    [Test]
    procedure PlainReport_NoTableView_SubscriberSetRecFilter()
    var
        R: Record "BTB Row";
        Plain: Report "BTB Plain Report";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('plain');
        R.SetFilter(Id, '>=3');
        Plain.SetTableView(R);
        Plain.UseRequestPage(false);
        Plain.RunModal();
        ObserveAll(Observer);
        Observer.Expect('item', 'temp=No g0={Id: >=3} grp=0 n=3 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(>=3))');
        Observer.Expect('sub', 'temp=No grp=0 n=5 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender before', '(not called)');
        Observer.Expect('sender after setrecfilter', '(not called)');
        Observer.Expect('target', '(not called)');
        Observer.Expect('sub after', 'temp=No g0={Id: 3} grp=0 n=1 key=Id asc=Yes id=3 kind=K1 status=Released name=three view=VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Verify();
    end;
}
