// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: one table with a field of every type a filter can be set on, a FlowFilter and a FlowField; the page, the report and the
//   xmlport show what a page, a data item and an export get from a record whose filter was set in a high group.
// Probe: al-runner issue 11354. Written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Area: a filter set while FilterGroup is 256 or higher, or negative and not -1, next to RECFGHHighNumbers.Codeunit.al (same topic), which measures the group numbers,
//   the order of the calls and the reads and writes with a Text filter.
//   Types: every field type x SetRange and SetFilter of Record and FieldRef x stored (group 256) and temporary (group 1000) record.
//   Readers: views, CopyFilter, FlowFields, system fields, finds, marks, GetRangeMin, filter texts that raise, in groups 256, 300 and 2147483647.
//   Objects: page, report, xmlport, codeunit, FilterPageBuilder and SetSelectionFilter with such a record.
// Every test of a group past 255 makes the same calls in group 255 as control: there the filter holds. The `NegativeGroup` tests make them in
//   groups -2 and -300. The `EveryGroup` tests hand on or move the current group from ten groups (-300 to 256).
// Facts past 255: no filter is held for any type, setter or reader, GetRangeMin raises as without a filter, and a text that is no filter for the
//   type raises the same error as in group 255. SetSelectionFilter into a record in such a group leaves the record in group 0 with the filter there.
// Facts in a negative group: the filter holds and applies with the filters of the other groups, for every type, setter and reader.
// Facts in every group: RecordRef.SetTable and Page.Run hand on the current group; SetSelectionFilter ends in group 0.
// Not measured: text filters on a Time and a DateTime field (their text depends on the region), Blob (no filter can be set), group 1 filters of
//   another record (RECFG1OtherVariable.Codeunit.al).
// BC versions: 27.5, 28.5, 29.0 (27.5 and 29.0 are measured by the corpus CI)

enum 97773 "REC FGO Enum" { Extensible = true; value(0; " ") { } value(1; One) { } value(2; Two) { } value(3; Three) { } }

table 97773 "REC FGO Row"
{
    Caption = 'FGO Row'; // the error texts name the table by its caption
    DataClassification = SystemMetadata;
    LookupPageId = "REC FGO List";
    DrillDownPageId = "REC FGO List";

    fields
    {
        field(1; PK; Integer) { }
        field(10; Int; Integer) { }
        field(11; Big; BigInteger) { }
        field(12; Dec; Decimal) { }
        field(13; Bool; Boolean) { }
        field(14; Date; Date) { }
        field(15; Time; Time) { }
        field(16; DT; DateTime) { }
        field(17; Dur; Duration) { }
        field(18; Guid; Guid) { }
        field(19; Opt; Option) { OptionMembers = " ",One,Two,Three; }
        field(20; Enu; Enum "REC FGO Enum") { }
        field(21; Txt; Text[30]) { }
        field(22; Cod; Code[20]) { }
        field(23; RID; RecordId) { }
        field(24; DF; DateFormula) { }
        field(30; Med; Media) { }
        field(31; MSet; MediaSet) { }
        field(40; Flt; Integer) { FieldClass = FlowFilter; }
        field(41; Ff; Integer) { FieldClass = FlowField; CalcFormula = count("REC FGO Row" where(Int = field(Flt))); }
        field(42; FfK; Integer) { FieldClass = FlowField; CalcFormula = lookup("REC FGO Row".Int where(PK = field(PK))); }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
        key(K2; Cod) { }
    }
}

table 97774 "REC FGO Other"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PK; Integer) { }
        field(2; Int; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

page 99943 "REC FGO List"
{
    PageType = List;
    SourceTable = "REC FGO Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(PK; Rec.PK) { ApplicationArea = All; }
                field(Int; Rec.Int) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Selection)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    R: Record "REC FGO Row";
                    Log: Codeunit "REC FGO Log";
                    Lib: Codeunit "REC FGO Lib";
                begin
                    if Log.GetMode() = 'filters' then begin
                        R.SetRange(Int, 2, 3);
                        R.FilterGroup(Log.GetGroup());
                        R.SetRange(Cod, 'TWO');
                    end;
                    R.FilterGroup(Log.GetGroup());
                    CurrPage.SetSelectionFilter(R);
                    Log.Put(Lib.State(R));
                end;
            }
            action(Info)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "REC FGO Log";
                    Lib: Codeunit "REC FGO Lib";
                begin
                    Log.Put(Lib.State(Rec));
                end;
            }
            action(SetIt)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "REC FGO Log";
                begin
                    Rec.FilterGroup(Log.GetGroup());
                    Rec.SetRange(Int, 2);
                    Rec.FilterGroup(0);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "REC FGO Log";
    begin
        if not (Log.GetMode() in ['open', 'openkeep']) then
            exit;
        Rec.FilterGroup(Log.GetGroup());
        Rec.SetRange(Int, 2);
        if Log.GetMode() = 'open' then
            Rec.FilterGroup(0);
    end;
}

report 97773 "REC FGO Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(D; "REC FGO Row")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "REC FGO Log";
            begin
                if Log.GetMode() <> 'pre' then
                    exit;
                D.FilterGroup(Log.GetGroup());
                D.SetRange(Int, 2);
                D.FilterGroup(0);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "REC FGO Log";
            begin
                Log.Put(Format(D.PK));
            end;
        }
    }

    trigger OnPostReport()
    var
        Log: Codeunit "REC FGO Log";
    begin
        Log.Put('filters=' + D.GetFilters());
    end;
}

xmlport 97773 "REC FGO Port"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(D; "REC FGO Row")
            {
                fieldelement(PK; D.PK) { }
                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "REC FGO Log";
                begin
                    Log.Put(Format(D.PK));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        Log: Codeunit "REC FGO Log";
    begin
        Log.Put('filters=' + D.GetFilters());
    end;
}

codeunit 97777 "REC FGO Run"
{
    TableNo = "REC FGO Row";

    trigger OnRun()
    var
        Log: Codeunit "REC FGO Log";
        Lib: Codeunit "REC FGO Lib";
    begin
        Log.Put(Lib.State(Rec));
    end;
}

codeunit 97778 "REC FGO Log"
{
    SingleInstance = true; // the page, report, xmlport and codeunit write into it; used by the tests of "REC FGO Objects" only

    var
        Group: Integer;
        Mode: Text;
        Log: Text;

    procedure Start(NewGroup: Integer; NewMode: Text)
    begin
        Group := NewGroup;
        Mode := NewMode;
        Log := '';
    end;

    procedure GetGroup(): Integer
    begin
        exit(Group);
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure Put(Value: Text)
    begin
        Log += Value + ';';
    end;

    procedure Got(): Text
    begin
        exit(Log);
    end;
}

codeunit 97776 "REC FGO Lib"
{
    procedure Fill(var R: Record "REC FGO Row")
    var
        I: Integer;
    begin
        R.Reset();
        R.DeleteAll();
        for I := 1 to 3 do begin
            R.Init();
            R.PK := I;
            case I of
                1:
                    Clear(R.Int);
                2:
                    R.Int := 2;
                3:
                    R.Int := 3;
            end;
            case I of
                1:
                    Clear(R.Big);
                2:
                    R.Big := 2;
                3:
                    R.Big := 3;
            end;
            case I of
                1:
                    Clear(R.Dec);
                2:
                    R.Dec := 2.5;
                3:
                    R.Dec := 3.5;
            end;
            R.Bool := I = 2;
            case I of
                1:
                    Clear(R.Date);
                2:
                    R.Date := 20240102D;
                3:
                    R.Date := 20240103D;
            end;
            case I of
                1:
                    Clear(R.Time);
                2:
                    R.Time := 020000T;
                3:
                    R.Time := 030000T;
            end;
            case I of
                1:
                    Clear(R.DT);
                2:
                    R.DT := CreateDateTime(20240102D, 020000T);
                3:
                    R.DT := CreateDateTime(20240103D, 020000T);
            end;
            case I of
                1:
                    Clear(R.Dur);
                2:
                    R.Dur := 2000;
                3:
                    R.Dur := 3000;
            end;
            case I of
                1:
                    Clear(R.Guid);
                2:
                    R.Guid := '{22222222-2222-2222-2222-222222222222}';
                3:
                    R.Guid := '{33333333-3333-3333-3333-333333333333}';
            end;
            case I of
                1:
                    Clear(R.Opt);
                2:
                    R.Opt := R.Opt::Two;
                3:
                    R.Opt := R.Opt::Three;
            end;
            case I of
                1:
                    Clear(R.Enu);
                2:
                    R.Enu := "REC FGO Enum"::Two;
                3:
                    R.Enu := "REC FGO Enum"::Three;
            end;
            case I of
                1:
                    Clear(R.Txt);
                2:
                    R.Txt := 'two';
                3:
                    R.Txt := 'twz';
            end;
            case I of
                1:
                    Clear(R.Cod);
                2:
                    R.Cod := 'TWO';
                3:
                    R.Cod := 'TWZ';
            end;
            Clear(R.RID);
            if I = 2 then
                R.RID := Row2Id();
            Clear(R.DF);
            if I = 2 then
                R.DF := DF('<2D>');
            R.Insert();
        end;
        R.Reset();
        Clear(R);
    end;

    procedure Clean()
    var
        R: Record "REC FGO Row";
    begin
        R.DeleteAll();
    end;

    procedure Row2Id(): RecordId
    var
        R: Record "REC FGO Row";
    begin
        R.PK := 2;
        exit(R.RecordId());
    end;

    procedure DF(T: Text) F: DateFormula
    begin
        Evaluate(F, T);
    end;

    procedure Ids(var R: Record "REC FGO Row") V: Text
    begin
        if R.FindSet() then
            repeat
                V += Format(R.PK);
            until R.Next() = 0;
    end;

    /// The group is `high` for the group the cell runs in, so that one literal holds for every group past 255.
    procedure Name(AGroup: Integer): Text
    begin
        if AGroup >= 255 then
            exit('high');
        exit(Format(AGroup, 0, 9));
    end;

    procedure State(var R: Record "REC FGO Row") V: Text
    var
        G: Integer;
    begin
        G := R.FilterGroup();
        V := 'grp=' + Name(G) + ' count=' + Format(R.Count(), 0, 9) + ' empty=' + Format(R.IsEmpty(), 0, 9) + ' has=' + Format(R.HasFilter(), 0, 9) +
            ' filters=[' + R.GetFilters() + '] view=' + R.GetView(false) + ' ids=' + Ids(R);
        R.FilterGroup(0);
        V += ' g0=[' + R.GetFilters() + ']';
        R.FilterGroup(G);
    end;
}

codeunit 97773 "REC FGO Types"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC FGO Lib";

    [Test]
    procedure IntegerField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Int_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Int_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Int_Stored(255));
        Observer.Expect('255', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Observe('temp255', Int_Temp(255));
        Observer.Expect('temp255', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Verify();
    end;

    [Test]
    procedure BigIntegerField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Big_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Big_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Big_Stored(255));
        Observer.Expect('255', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Observe('temp255', Big_Temp(255));
        Observer.Expect('temp255', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Verify();
    end;

    [Test]
    procedure DecimalField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Dec_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Dec_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Dec_Stored(255));
        Observer.Expect('255', '22.5|232.5..3.5|22.5|232.5..3.5|13<>2.5|22.5|12.5|22.5..3.5|12.5|22.5..3.5|2<>2.5|12.5|');
        Observer.Observe('temp255', Dec_Temp(255));
        Observer.Expect('temp255', '22.5|232.5..3.5|22.5|232.5..3.5|13<>2.5|22.5|12.5|22.5..3.5|12.5|22.5..3.5|2<>2.5|12.5|');
        Observer.Verify();
    end;

    [Test]
    procedure BooleanField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Bool_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|3|3|3|3|3|');
        Observer.Observe('temp1000', Bool_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|3|3|3|3|3|');
        Observer.Observe('255', Bool_Stored(255));
        Observer.Expect('255', '2Yes|2Yes|2Yes|13<>Yes|2Yes|1Yes|1Yes|1Yes|2<>Yes|1Yes|');
        Observer.Observe('temp255', Bool_Temp(255));
        Observer.Expect('temp255', '2Yes|2Yes|2Yes|13<>Yes|2Yes|1Yes|1Yes|1Yes|2<>Yes|1Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure DateField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Date_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Date_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Date_Stored(255));
        Observer.Expect('255', '201/02/24|2301/02/24..01/03/24|201/02/24|2301/02/24..01/03/24|13<>01/02/24|201/02/24|101/02/24|201/02/24..01/03/24|101/02/24|201/02/24..01/03/24|2<>01/02/24|101/02/24|');
        Observer.Observe('temp255', Date_Temp(255));
        Observer.Expect('temp255', '201/02/24|2301/02/24..01/03/24|201/02/24|2301/02/24..01/03/24|13<>01/02/24|201/02/24|101/02/24|201/02/24..01/03/24|101/02/24|201/02/24..01/03/24|2<>01/02/24|101/02/24|');
        Observer.Verify();
    end;

    [Test]
    procedure TimeField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Time_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|3|3|3|3|3|');
        Observer.Observe('temp1000', Time_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|3|3|3|3|3|');
        Observer.Observe('255', Time_Stored(255));
        Observer.Expect('255', '2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|13<> 2:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|2<> 2:00:00 AM|');
        Observer.Observe('temp255', Time_Temp(255));
        Observer.Expect('temp255', '2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|13<> 2:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|2<> 2:00:00 AM|');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', DT_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|3|3|3|3|3|');
        Observer.Observe('temp1000', DT_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|3|3|3|3|3|');
        Observer.Observe('255', DT_Stored(255));
        Observer.Expect('255', '201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|13<>01/02/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|2<>01/02/24 02:00 AM|');
        Observer.Observe('temp255', DT_Temp(255));
        Observer.Expect('temp255', '201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|13<>01/02/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|2<>01/02/24 02:00 AM|');
        Observer.Verify();
    end;

    [Test]
    procedure DurationField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Dur_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Dur_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Dur_Stored(255));
        Observer.Expect('255', '22 seconds|232 seconds..3 seconds|22 seconds|232 seconds..3 seconds|13<>2 seconds|22 seconds|12 seconds|22 seconds..3 seconds|12 seconds|22 seconds..3 seconds|2<>2 seconds|12 seconds|');
        Observer.Observe('temp255', Dur_Temp(255));
        Observer.Expect('temp255', '22 seconds|232 seconds..3 seconds|22 seconds|232 seconds..3 seconds|13<>2 seconds|22 seconds|12 seconds|22 seconds..3 seconds|12 seconds|22 seconds..3 seconds|2<>2 seconds|12 seconds|');
        Observer.Verify();
    end;

    [Test]
    procedure GuidField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Guid_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Guid_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Guid_Stored(255));
        Observer.Expect('255', '2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|13<>{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2<>{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|');
        Observer.Observe('temp255', Guid_Temp(255));
        Observer.Expect('temp255', '2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|13<>{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2<>{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|');
        Observer.Verify();
    end;

    [Test]
    procedure OptionField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Opt_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Opt_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Opt_Stored(255));
        Observer.Expect('255', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Observe('temp255', Opt_Temp(255));
        Observer.Expect('temp255', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Enu_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Enu_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Enu_Stored(255));
        Observer.Expect('255', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Observe('temp255', Enu_Temp(255));
        Observer.Expect('temp255', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Verify();
    end;

    [Test]
    procedure TextField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Txt_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Txt_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Txt_Stored(255));
        Observer.Expect('255', '2two|23two..twz|2two|23two..twz|13<>two|2two|1two|2two..twz|1two|2two..twz|2<>two|1two|');
        Observer.Observe('temp255', Txt_Temp(255));
        Observer.Expect('temp255', '2two|23two..twz|2two|23two..twz|13<>two|2two|1two|2two..twz|1two|2two..twz|2<>two|1two|');
        Observer.Verify();
    end;

    [Test]
    procedure CodeField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Cod_Stored(256));
        Observer.Expect('256', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('temp1000', Cod_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|123|123|3|3|3|3|3|3|');
        Observer.Observe('255', Cod_Stored(255));
        Observer.Expect('255', '2TWO|23TWO..TWZ|2TWO|23TWO..TWZ|13<>TWO|2TWO|1TWO|2TWO..TWZ|1TWO|2TWO..TWZ|2<>TWO|1TWO|');
        Observer.Observe('temp255', Cod_Temp(255));
        Observer.Expect('temp255', '2TWO|23TWO..TWZ|2TWO|23TWO..TWZ|13<>TWO|2TWO|1TWO|2TWO..TWZ|1TWO|2TWO..TWZ|2<>TWO|1TWO|');
        Observer.Verify();
    end;

    [Test]
    procedure RecordIdField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', RID_Stored(256));
        Observer.Expect('256', '123|123|123|3|3|3|');
        Observer.Observe('temp1000', RID_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|3|3|3|');
        Observer.Observe('255', RID_Stored(255));
        Observer.Expect('255', '2REC FGO Row: 2|2REC FGO Row: 2|13<>REC FGO Row: 2|1REC FGO Row: 2|1REC FGO Row: 2|2<>REC FGO Row: 2|');
        Observer.Observe('temp255', RID_Temp(255));
        Observer.Expect('temp255', '2REC FGO Row: 2|2REC FGO Row: 2|13<>REC FGO Row: 2|1REC FGO Row: 2|1REC FGO Row: 2|2<>REC FGO Row: 2|');
        Observer.Verify();
    end;

    [Test]
    procedure DateFormulaField_SetRangeSetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', DF_Stored(256));
        Observer.Expect('256', '123|123|123|123|3|3|3|3|');
        Observer.Observe('temp1000', DF_Temp(1000));
        Observer.Expect('temp1000', '123|123|123|123|3|3|3|3|');
        Observer.Observe('255', DF_Stored(255));
        Observer.Expect('255', '22D|22D|13<>2D|22D|12D|12D|2<>2D|12D|');
        Observer.Observe('temp255', DF_Temp(255));
        Observer.Expect('temp255', '22D|22D|13<>2D|22D|12D|12D|2<>2D|12D|');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Int_Stored(-2));
        Observer.Expect('m2', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Observe('tempm300', Int_Temp(-300));
        Observer.Expect('tempm300', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Verify();
    end;

    [Test]
    procedure BigIntegerField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Big_Stored(-2));
        Observer.Expect('m2', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Observe('tempm300', Big_Temp(-300));
        Observer.Expect('tempm300', '22|232..3|22|232..3|13<>2|22|12|22..3|12|22..3|2<>2|12|');
        Observer.Verify();
    end;

    [Test]
    procedure DecimalField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Dec_Stored(-2));
        Observer.Expect('m2', '22.5|232.5..3.5|22.5|232.5..3.5|13<>2.5|22.5|12.5|22.5..3.5|12.5|22.5..3.5|2<>2.5|12.5|');
        Observer.Observe('tempm300', Dec_Temp(-300));
        Observer.Expect('tempm300', '22.5|232.5..3.5|22.5|232.5..3.5|13<>2.5|22.5|12.5|22.5..3.5|12.5|22.5..3.5|2<>2.5|12.5|');
        Observer.Verify();
    end;

    [Test]
    procedure BooleanField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Bool_Stored(-2));
        Observer.Expect('m2', '2Yes|2Yes|2Yes|13<>Yes|2Yes|1Yes|1Yes|1Yes|2<>Yes|1Yes|');
        Observer.Observe('tempm300', Bool_Temp(-300));
        Observer.Expect('tempm300', '2Yes|2Yes|2Yes|13<>Yes|2Yes|1Yes|1Yes|1Yes|2<>Yes|1Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure DateField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Date_Stored(-2));
        Observer.Expect('m2', '201/02/24|2301/02/24..01/03/24|201/02/24|2301/02/24..01/03/24|13<>01/02/24|201/02/24|101/02/24|201/02/24..01/03/24|101/02/24|201/02/24..01/03/24|2<>01/02/24|101/02/24|');
        Observer.Observe('tempm300', Date_Temp(-300));
        Observer.Expect('tempm300', '201/02/24|2301/02/24..01/03/24|201/02/24|2301/02/24..01/03/24|13<>01/02/24|201/02/24|101/02/24|201/02/24..01/03/24|101/02/24|201/02/24..01/03/24|2<>01/02/24|101/02/24|');
        Observer.Verify();
    end;

    [Test]
    procedure TimeField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Time_Stored(-2));
        Observer.Expect('m2', '2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|13<> 2:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|2<> 2:00:00 AM|');
        Observer.Observe('tempm300', Time_Temp(-300));
        Observer.Expect('tempm300', '2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|2 2:00:00 AM|23 2:00:00 AM.. 3:00:00 AM|13<> 2:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|1 2:00:00 AM|2 2:00:00 AM.. 3:00:00 AM|2<> 2:00:00 AM|');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', DT_Stored(-2));
        Observer.Expect('m2', '201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|13<>01/02/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|2<>01/02/24 02:00 AM|');
        Observer.Observe('tempm300', DT_Temp(-300));
        Observer.Expect('tempm300', '201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|201/02/24 02:00 AM|2301/02/24 02:00 AM..01/03/24 02:00 AM|13<>01/02/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|101/02/24 02:00 AM|201/02/24 02:00 AM..01/03/24 02:00 AM|2<>01/02/24 02:00 AM|');
        Observer.Verify();
    end;

    [Test]
    procedure DurationField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Dur_Stored(-2));
        Observer.Expect('m2', '22 seconds|232 seconds..3 seconds|22 seconds|232 seconds..3 seconds|13<>2 seconds|22 seconds|12 seconds|22 seconds..3 seconds|12 seconds|22 seconds..3 seconds|2<>2 seconds|12 seconds|');
        Observer.Observe('tempm300', Dur_Temp(-300));
        Observer.Expect('tempm300', '22 seconds|232 seconds..3 seconds|22 seconds|232 seconds..3 seconds|13<>2 seconds|22 seconds|12 seconds|22 seconds..3 seconds|12 seconds|22 seconds..3 seconds|2<>2 seconds|12 seconds|');
        Observer.Verify();
    end;

    [Test]
    procedure GuidField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Guid_Stored(-2));
        Observer.Expect('m2', '2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|13<>{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2<>{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|');
        Observer.Observe('tempm300', Guid_Temp(-300));
        Observer.Expect('tempm300', '2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2{22222222-2222-2222-2222-222222222222}|23{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|13<>{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|1{22222222-2222-2222-2222-222222222222}|2{22222222-2222-2222-2222-222222222222}..{33333333-3333-3333-3333-333333333333}|2<>{22222222-2222-2222-2222-222222222222}|1{22222222-2222-2222-2222-222222222222}|');
        Observer.Verify();
    end;

    [Test]
    procedure OptionField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Opt_Stored(-2));
        Observer.Expect('m2', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Observe('tempm300', Opt_Temp(-300));
        Observer.Expect('tempm300', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Enu_Stored(-2));
        Observer.Expect('m2', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Observe('tempm300', Enu_Temp(-300));
        Observer.Expect('tempm300', '2Two|23Two..Three|2Two|23Two..Three|13<>Two|2Two|1Two|2Two..Three|1Two|2Two..Three|2<>Two|1Two|');
        Observer.Verify();
    end;

    [Test]
    procedure TextField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Txt_Stored(-2));
        Observer.Expect('m2', '2two|23two..twz|2two|23two..twz|13<>two|2two|1two|2two..twz|1two|2two..twz|2<>two|1two|');
        Observer.Observe('tempm300', Txt_Temp(-300));
        Observer.Expect('tempm300', '2two|23two..twz|2two|23two..twz|13<>two|2two|1two|2two..twz|1two|2two..twz|2<>two|1two|');
        Observer.Verify();
    end;

    [Test]
    procedure CodeField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Cod_Stored(-2));
        Observer.Expect('m2', '2TWO|23TWO..TWZ|2TWO|23TWO..TWZ|13<>TWO|2TWO|1TWO|2TWO..TWZ|1TWO|2TWO..TWZ|2<>TWO|1TWO|');
        Observer.Observe('tempm300', Cod_Temp(-300));
        Observer.Expect('tempm300', '2TWO|23TWO..TWZ|2TWO|23TWO..TWZ|13<>TWO|2TWO|1TWO|2TWO..TWZ|1TWO|2TWO..TWZ|2<>TWO|1TWO|');
        Observer.Verify();
    end;

    [Test]
    procedure RecordIdField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', RID_Stored(-2));
        Observer.Expect('m2', '2REC FGO Row: 2|2REC FGO Row: 2|13<>REC FGO Row: 2|1REC FGO Row: 2|1REC FGO Row: 2|2<>REC FGO Row: 2|');
        Observer.Observe('tempm300', RID_Temp(-300));
        Observer.Expect('tempm300', '2REC FGO Row: 2|2REC FGO Row: 2|13<>REC FGO Row: 2|1REC FGO Row: 2|1REC FGO Row: 2|2<>REC FGO Row: 2|');
        Observer.Verify();
    end;

    [Test]
    procedure DateFormulaField_SetRangeSetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', DF_Stored(-2));
        Observer.Expect('m2', '22D|22D|13<>2D|22D|12D|12D|2<>2D|12D|');
        Observer.Observe('tempm300', DF_Temp(-300));
        Observer.Expect('tempm300', '22D|22D|13<>2D|22D|12D|12D|2<>2D|12D|');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Lib.Clean();
    end;

    local procedure Int_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Int_Forms(R, G));
    end;

    local procedure Int_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Int_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Int_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Integer;
        B: Integer;
    begin
        Lib.Fill(R);
        A := 2;
        B := 3;
        R.FilterGroup(G);
        R.SetRange(Int, A);
        V += Lib.Ids(R) + R.GetFilter(Int) + '|';
        R.SetRange(Int);
        R.SetRange(Int, A, B);
        V += Lib.Ids(R) + R.GetFilter(Int) + '|';
        R.SetRange(Int);
        R.SetFilter(Int, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Int) + '|';
        R.SetRange(Int);
        R.SetFilter(Int, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Int) + '|';
        R.SetRange(Int);
        R.SetFilter(Int, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Int) + '|';
        R.SetRange(Int);
        R.SetFilter(Int, '2');
        V += Lib.Ids(R) + R.GetFilter(Int) + '|';
        R.SetRange(Int);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Int));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('2');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Big_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Big_Forms(R, G));
    end;

    local procedure Big_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Big_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Big_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: BigInteger;
        B: BigInteger;
    begin
        Lib.Fill(R);
        A := 2;
        B := 3;
        R.FilterGroup(G);
        R.SetRange(Big, A);
        V += Lib.Ids(R) + R.GetFilter(Big) + '|';
        R.SetRange(Big);
        R.SetRange(Big, A, B);
        V += Lib.Ids(R) + R.GetFilter(Big) + '|';
        R.SetRange(Big);
        R.SetFilter(Big, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Big) + '|';
        R.SetRange(Big);
        R.SetFilter(Big, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Big) + '|';
        R.SetRange(Big);
        R.SetFilter(Big, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Big) + '|';
        R.SetRange(Big);
        R.SetFilter(Big, '2');
        V += Lib.Ids(R) + R.GetFilter(Big) + '|';
        R.SetRange(Big);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Big));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('2');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Dec_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Dec_Forms(R, G));
    end;

    local procedure Dec_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Dec_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Dec_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Decimal;
        B: Decimal;
    begin
        Lib.Fill(R);
        A := 2.5;
        B := 3.5;
        R.FilterGroup(G);
        R.SetRange(Dec, A);
        V += Lib.Ids(R) + R.GetFilter(Dec) + '|';
        R.SetRange(Dec);
        R.SetRange(Dec, A, B);
        V += Lib.Ids(R) + R.GetFilter(Dec) + '|';
        R.SetRange(Dec);
        R.SetFilter(Dec, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Dec) + '|';
        R.SetRange(Dec);
        R.SetFilter(Dec, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Dec) + '|';
        R.SetRange(Dec);
        R.SetFilter(Dec, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Dec) + '|';
        R.SetRange(Dec);
        R.SetFilter(Dec, '2.5');
        V += Lib.Ids(R) + R.GetFilter(Dec) + '|';
        R.SetRange(Dec);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Dec));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('2.5');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Bool_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Bool_Forms(R, G));
    end;

    local procedure Bool_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Bool_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Bool_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Boolean;
        B: Boolean;
    begin
        Lib.Fill(R);
        A := true;
        B := true;
        R.FilterGroup(G);
        R.SetRange(Bool, A);
        V += Lib.Ids(R) + R.GetFilter(Bool) + '|';
        R.SetRange(Bool);
        R.SetRange(Bool, A, B);
        V += Lib.Ids(R) + R.GetFilter(Bool) + '|';
        R.SetRange(Bool);
        R.SetFilter(Bool, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Bool) + '|';
        R.SetRange(Bool);
        R.SetFilter(Bool, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Bool) + '|';
        R.SetRange(Bool);
        R.SetFilter(Bool, 'Yes');
        V += Lib.Ids(R) + R.GetFilter(Bool) + '|';
        R.SetRange(Bool);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Bool));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('Yes');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Date_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Date_Forms(R, G));
    end;

    local procedure Date_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Date_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Date_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Date;
        B: Date;
    begin
        Lib.Fill(R);
        A := 20240102D;
        B := 20240103D;
        R.FilterGroup(G);
        R.SetRange(Date, A);
        V += Lib.Ids(R) + R.GetFilter(Date) + '|';
        R.SetRange(Date);
        R.SetRange(Date, A, B);
        V += Lib.Ids(R) + R.GetFilter(Date) + '|';
        R.SetRange(Date);
        R.SetFilter(Date, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Date) + '|';
        R.SetRange(Date);
        R.SetFilter(Date, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Date) + '|';
        R.SetRange(Date);
        R.SetFilter(Date, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Date) + '|';
        R.SetRange(Date);
        R.SetFilter(Date, '01/02/24');
        V += Lib.Ids(R) + R.GetFilter(Date) + '|';
        R.SetRange(Date);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Date));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('01/02/24');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Time_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Time_Forms(R, G));
    end;

    local procedure Time_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Time_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Time_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Time;
        B: Time;
    begin
        Lib.Fill(R);
        A := 020000T;
        B := 030000T;
        R.FilterGroup(G);
        R.SetRange(Time, A);
        V += Lib.Ids(R) + R.GetFilter(Time) + '|';
        R.SetRange(Time);
        R.SetRange(Time, A, B);
        V += Lib.Ids(R) + R.GetFilter(Time) + '|';
        R.SetRange(Time);
        R.SetFilter(Time, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Time) + '|';
        R.SetRange(Time);
        R.SetFilter(Time, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Time) + '|';
        R.SetRange(Time);
        R.SetFilter(Time, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Time) + '|';
        R.SetRange(Time);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Time));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure DT_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(DT_Forms(R, G));
    end;

    local procedure DT_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(DT_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure DT_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: DateTime;
        B: DateTime;
    begin
        Lib.Fill(R);
        A := CreateDateTime(20240102D, 020000T);
        B := CreateDateTime(20240103D, 020000T);
        R.FilterGroup(G);
        R.SetRange(DT, A);
        V += Lib.Ids(R) + R.GetFilter(DT) + '|';
        R.SetRange(DT);
        R.SetRange(DT, A, B);
        V += Lib.Ids(R) + R.GetFilter(DT) + '|';
        R.SetRange(DT);
        R.SetFilter(DT, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(DT) + '|';
        R.SetRange(DT);
        R.SetFilter(DT, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(DT) + '|';
        R.SetRange(DT);
        R.SetFilter(DT, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(DT) + '|';
        R.SetRange(DT);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(DT));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Dur_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Dur_Forms(R, G));
    end;

    local procedure Dur_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Dur_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Dur_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Duration;
        B: Duration;
    begin
        Lib.Fill(R);
        A := 2000;
        B := 3000;
        R.FilterGroup(G);
        R.SetRange(Dur, A);
        V += Lib.Ids(R) + R.GetFilter(Dur) + '|';
        R.SetRange(Dur);
        R.SetRange(Dur, A, B);
        V += Lib.Ids(R) + R.GetFilter(Dur) + '|';
        R.SetRange(Dur);
        R.SetFilter(Dur, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Dur) + '|';
        R.SetRange(Dur);
        R.SetFilter(Dur, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Dur) + '|';
        R.SetRange(Dur);
        R.SetFilter(Dur, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Dur) + '|';
        R.SetRange(Dur);
        R.SetFilter(Dur, '2 seconds');
        V += Lib.Ids(R) + R.GetFilter(Dur) + '|';
        R.SetRange(Dur);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Dur));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('2 seconds');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Guid_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Guid_Forms(R, G));
    end;

    local procedure Guid_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Guid_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Guid_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Guid;
        B: Guid;
    begin
        Lib.Fill(R);
        A := '{22222222-2222-2222-2222-222222222222}';
        B := '{33333333-3333-3333-3333-333333333333}';
        R.FilterGroup(G);
        R.SetRange(Guid, A);
        V += Lib.Ids(R) + R.GetFilter(Guid) + '|';
        R.SetRange(Guid);
        R.SetRange(Guid, A, B);
        V += Lib.Ids(R) + R.GetFilter(Guid) + '|';
        R.SetRange(Guid);
        R.SetFilter(Guid, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Guid) + '|';
        R.SetRange(Guid);
        R.SetFilter(Guid, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Guid) + '|';
        R.SetRange(Guid);
        R.SetFilter(Guid, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Guid) + '|';
        R.SetRange(Guid);
        R.SetFilter(Guid, '{22222222-2222-2222-2222-222222222222}');
        V += Lib.Ids(R) + R.GetFilter(Guid) + '|';
        R.SetRange(Guid);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Guid));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('{22222222-2222-2222-2222-222222222222}');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Opt_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Opt_Forms(R, G));
    end;

    local procedure Opt_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Opt_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Opt_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Option " ",One,Two,Three;
        B: Option " ",One,Two,Three;
    begin
        Lib.Fill(R);
        A := R.Opt::Two;
        B := R.Opt::Three;
        R.FilterGroup(G);
        R.SetRange(Opt, A);
        V += Lib.Ids(R) + R.GetFilter(Opt) + '|';
        R.SetRange(Opt);
        R.SetRange(Opt, A, B);
        V += Lib.Ids(R) + R.GetFilter(Opt) + '|';
        R.SetRange(Opt);
        R.SetFilter(Opt, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Opt) + '|';
        R.SetRange(Opt);
        R.SetFilter(Opt, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Opt) + '|';
        R.SetRange(Opt);
        R.SetFilter(Opt, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Opt) + '|';
        R.SetRange(Opt);
        R.SetFilter(Opt, 'Two');
        V += Lib.Ids(R) + R.GetFilter(Opt) + '|';
        R.SetRange(Opt);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Opt));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('Two');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Enu_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Enu_Forms(R, G));
    end;

    local procedure Enu_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Enu_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Enu_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Enum "REC FGO Enum";
        B: Enum "REC FGO Enum";
    begin
        Lib.Fill(R);
        A := "REC FGO Enum"::Two;
        B := "REC FGO Enum"::Three;
        R.FilterGroup(G);
        R.SetRange(Enu, A);
        V += Lib.Ids(R) + R.GetFilter(Enu) + '|';
        R.SetRange(Enu);
        R.SetRange(Enu, A, B);
        V += Lib.Ids(R) + R.GetFilter(Enu) + '|';
        R.SetRange(Enu);
        R.SetFilter(Enu, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Enu) + '|';
        R.SetRange(Enu);
        R.SetFilter(Enu, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Enu) + '|';
        R.SetRange(Enu);
        R.SetFilter(Enu, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Enu) + '|';
        R.SetRange(Enu);
        R.SetFilter(Enu, 'Two');
        V += Lib.Ids(R) + R.GetFilter(Enu) + '|';
        R.SetRange(Enu);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Enu));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('Two');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Txt_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Txt_Forms(R, G));
    end;

    local procedure Txt_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Txt_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Txt_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Text[30];
        B: Text[30];
    begin
        Lib.Fill(R);
        A := 'two';
        B := 'twz';
        R.FilterGroup(G);
        R.SetRange(Txt, A);
        V += Lib.Ids(R) + R.GetFilter(Txt) + '|';
        R.SetRange(Txt);
        R.SetRange(Txt, A, B);
        V += Lib.Ids(R) + R.GetFilter(Txt) + '|';
        R.SetRange(Txt);
        R.SetFilter(Txt, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Txt) + '|';
        R.SetRange(Txt);
        R.SetFilter(Txt, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Txt) + '|';
        R.SetRange(Txt);
        R.SetFilter(Txt, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Txt) + '|';
        R.SetRange(Txt);
        R.SetFilter(Txt, 'two');
        V += Lib.Ids(R) + R.GetFilter(Txt) + '|';
        R.SetRange(Txt);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Txt));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('two');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure Cod_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(Cod_Forms(R, G));
    end;

    local procedure Cod_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(Cod_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure Cod_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: Code[20];
        B: Code[20];
    begin
        Lib.Fill(R);
        A := 'TWO';
        B := 'TWZ';
        R.FilterGroup(G);
        R.SetRange(Cod, A);
        V += Lib.Ids(R) + R.GetFilter(Cod) + '|';
        R.SetRange(Cod);
        R.SetRange(Cod, A, B);
        V += Lib.Ids(R) + R.GetFilter(Cod) + '|';
        R.SetRange(Cod);
        R.SetFilter(Cod, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(Cod) + '|';
        R.SetRange(Cod);
        R.SetFilter(Cod, '%1..%2', A, B);
        V += Lib.Ids(R) + R.GetFilter(Cod) + '|';
        R.SetRange(Cod);
        R.SetFilter(Cod, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(Cod) + '|';
        R.SetRange(Cod);
        R.SetFilter(Cod, 'TWO');
        V += Lib.Ids(R) + R.GetFilter(Cod) + '|';
        R.SetRange(Cod);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Cod));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetRange(A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1..%2', A, B);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('TWO');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure RID_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(RID_Forms(R, G));
    end;

    local procedure RID_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(RID_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure RID_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: RecordId;
    begin
        Lib.Fill(R);
        A := Lib.Row2Id();
        R.FilterGroup(G);
        R.SetRange(RID, A);
        V += Lib.Ids(R) + R.GetFilter(RID) + '|';
        R.SetRange(RID);
        R.SetFilter(RID, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(RID) + '|';
        R.SetRange(RID);
        R.SetFilter(RID, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(RID) + '|';
        R.SetRange(RID);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(RID));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;

    local procedure DF_Stored(G: Integer): Text
    var
        R: Record "REC FGO Row";
    begin
        exit(DF_Forms(R, G));
    end;

    local procedure DF_Temp(G: Integer): Text
    var
        R: Record "REC FGO Row" temporary;
    begin
        exit(DF_Forms(R, G));
    end;

    /// SetRange with one and two values, SetFilter with one and two values, `<>` and a text, on the Record and on a FieldRef.
    local procedure DF_Forms(var R: Record "REC FGO Row"; G: Integer) V: Text
    var
        RR: RecordRef;
        FR: FieldRef;
        A: DateFormula;
    begin
        Lib.Fill(R);
        A := Lib.DF('<2D>');
        R.FilterGroup(G);
        R.SetRange(DF, A);
        V += Lib.Ids(R) + R.GetFilter(DF) + '|';
        R.SetRange(DF);
        R.SetFilter(DF, '%1', A);
        V += Lib.Ids(R) + R.GetFilter(DF) + '|';
        R.SetRange(DF);
        R.SetFilter(DF, '<>%1', A);
        V += Lib.Ids(R) + R.GetFilter(DF) + '|';
        R.SetRange(DF);
        R.SetFilter(DF, '2D');
        V += Lib.Ids(R) + R.GetFilter(DF) + '|';
        R.SetRange(DF);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(DF));
        FR.SetRange(A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('<>%1', A);
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
        FR.SetFilter('2D');
        V += Format(RR.Count(), 0, 9) + FR.GetFilter() + '|';
        FR.SetRange();
    end;
}

codeunit 97774 "REC FGO Readers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC FGO Lib";

    [Test]
    procedure SetView_SortingAndWhere_Past255_KeepsTheSorting()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SetView_SortingAndWhere_Past255_KeepsTheSorting(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field22) ORDER(1) ids=321 g0=[]');
        Observer.Observe('300', Do_SetView_SortingAndWhere_Past255_KeepsTheSorting(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field22) ORDER(1) ids=321 g0=[]');
        Observer.Observe('2147483647', Do_SetView_SortingAndWhere_Past255_KeepsTheSorting(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field22) ORDER(1) ids=321 g0=[]');
        Observer.Observe('255', Do_SetView_SortingAndWhere_Past255_KeepsTheSorting(255));
        Observer.Expect('255', 'grp=high count=2 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field22) ORDER(1) WHERE(Field10=1(2..3)) ids=32 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstOnTwoFields_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SetView_ConstOnTwoFields_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('300', Do_SetView_ConstOnTwoFields_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_SetView_ConstOnTwoFields_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('255', Do_SetView_ConstOnTwoFields_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'grp=high count=1 empty=false has=true filters=[Int: 2, Cod: TWO] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2),Field22=1(TWO)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Past255_LeavesTheGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SetView_Past255_LeavesTheGroup0Filter(256));
        Observer.Expect('256', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[Int: 2]');
        Observer.Observe('300', Do_SetView_Past255_LeavesTheGroup0Filter(300));
        Observer.Expect('300', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[Int: 2]');
        Observer.Observe('2147483647', Do_SetView_Past255_LeavesTheGroup0Filter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[Int: 2]');
        Observer.Observe('255', Do_SetView_Past255_LeavesTheGroup0Filter(255));
        Observer.Expect('255', 'grp=high count=0 empty=true has=true filters=[Cod: TWZ] view=VERSION(1) SORTING(Field1) WHERE(Field22=1(TWZ)) ids= g0=[Int: 2]');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetView_Past255_KeepsTheSorting()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_RecordRefSetView_Past255_KeepsTheSorting(256));
        Observer.Expect('256', 'high|3||VERSION(1) SORTING(Field22) ORDER(1)');
        Observer.Observe('300', Do_RecordRefSetView_Past255_KeepsTheSorting(300));
        Observer.Expect('300', 'high|3||VERSION(1) SORTING(Field22) ORDER(1)');
        Observer.Observe('2147483647', Do_RecordRefSetView_Past255_KeepsTheSorting(2147483647));
        Observer.Expect('2147483647', 'high|3||VERSION(1) SORTING(Field22) ORDER(1)');
        Observer.Observe('255', Do_RecordRefSetView_Past255_KeepsTheSorting(255));
        Observer.Expect('255', 'high|1|Int: 2|VERSION(1) SORTING(Field22) ORDER(1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure SetRecFilter_Past255_LeavesTheGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SetRecFilter_Past255_LeavesTheGroup0Filter(256));
        Observer.Expect('256', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=3 g0=[PK: 3]');
        Observer.Observe('300', Do_SetRecFilter_Past255_LeavesTheGroup0Filter(300));
        Observer.Expect('300', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=3 g0=[PK: 3]');
        Observer.Observe('2147483647', Do_SetRecFilter_Past255_LeavesTheGroup0Filter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=3 g0=[PK: 3]');
        Observer.Observe('255', Do_SetRecFilter_Past255_LeavesTheGroup0Filter(255));
        Observer.Expect('255', 'grp=high count=0 empty=true has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids= g0=[PK: 3]');
        Observer.Verify();
    end;

    [Test]
    procedure SetRecFilter_OtherKey_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SetRecFilter_OtherKey_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field22) ids=123 g0=[]');
        Observer.Observe('300', Do_SetRecFilter_OtherKey_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field22) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_SetRecFilter_OtherKey_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field22) ids=123 g0=[]');
        Observer.Observe('255', Do_SetRecFilter_OtherKey_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'grp=high count=1 empty=false has=true filters=[PK: 2, Cod: TWO] view=VERSION(1) SORTING(Field22) WHERE(Field1=1(2),Field22=1(TWO)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetRecFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_RecordRefSetRecFilter_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('300', Do_RecordRefSetRecFilter_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('2147483647', Do_RecordRefSetRecFilter_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('255', Do_RecordRefSetRecFilter_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'high|1|PK: 2|VERSION(1) SORTING(Field1) WHERE(Field1=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefDuplicate_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_RecordRefDuplicate_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('300', Do_RecordRefDuplicate_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('2147483647', Do_RecordRefDuplicate_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('255', Do_RecordRefDuplicate_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'high|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCopy_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_RecordRefCopy_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('300', Do_RecordRefCopy_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('2147483647', Do_RecordRefCopy_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('255', Do_RecordRefCopy_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'high|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefReads_Past255_SeeEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_RecordRefReads_Past255_SeeEveryRow(256));
        Observer.Expect('256', 'falsefalsetrue3');
        Observer.Observe('300', Do_RecordRefReads_Past255_SeeEveryRow(300));
        Observer.Expect('300', 'falsefalsetrue3');
        Observer.Observe('2147483647', Do_RecordRefReads_Past255_SeeEveryRow(2147483647));
        Observer.Expect('2147483647', 'falsefalsetrue3');
        Observer.Observe('255', Do_RecordRefReads_Past255_SeeEveryRow(255));
        Observer.Expect('255', 'truefalsetrue2');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefGetTable_Past255_SeesEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_RecordRefGetTable_Past255_SeesEveryRow(256));
        Observer.Expect('256', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('300', Do_RecordRefGetTable_Past255_SeesEveryRow(300));
        Observer.Expect('300', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('2147483647', Do_RecordRefGetTable_Past255_SeesEveryRow(2147483647));
        Observer.Expect('2147483647', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('255', Do_RecordRefGetTable_Past255_SeesEveryRow(255));
        Observer.Expect('255', 'high|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_IntoHighGroup_LeavesTheGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_CopyFilter_IntoHighGroup_LeavesTheGroup0Filter(256));
        Observer.Expect('256', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=3 g0=[Int: 3]');
        Observer.Observe('300', Do_CopyFilter_IntoHighGroup_LeavesTheGroup0Filter(300));
        Observer.Expect('300', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=3 g0=[Int: 3]');
        Observer.Observe('2147483647', Do_CopyFilter_IntoHighGroup_LeavesTheGroup0Filter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=3 g0=[Int: 3]');
        Observer.Observe('255', Do_CopyFilter_IntoHighGroup_LeavesTheGroup0Filter(255));
        Observer.Expect('255', 'grp=high count=0 empty=true has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids= g0=[Int: 3]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('300', Do_CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('255', Do_CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter(255));
        Observer.Expect('255', 'grp=high count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('300', Do_CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('255', Do_CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter(255));
        Observer.Expect('255', 'grp=high count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow(256));
        Observer.Expect('256', '3');
        Observer.Observe('300', Do_CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow(300));
        Observer.Expect('300', '3');
        Observer.Observe('2147483647', Do_CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow(2147483647));
        Observer.Expect('2147483647', '3');
        Observer.Observe('255', Do_CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow(255));
        Observer.Expect('255', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_Past255_SeesEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_ArrayElement_Past255_SeesEveryRow(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('300', Do_ArrayElement_Past255_SeesEveryRow(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_ArrayElement_Past255_SeesEveryRow(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('255', Do_ArrayElement_Past255_SeesEveryRow(255));
        Observer.Expect('255', 'grp=high count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyShareTable_Past255_SeesEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_CopyShareTable_Past255_SeesEveryRow(256));
        Observer.Expect('256', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=1 g0=[]');
        Observer.Observe('300', Do_CopyShareTable_Past255_SeesEveryRow(300));
        Observer.Expect('300', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=1 g0=[]');
        Observer.Observe('2147483647', Do_CopyShareTable_Past255_SeesEveryRow(2147483647));
        Observer.Expect('2147483647', 'grp=high count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=1 g0=[]');
        Observer.Observe('255', Do_CopyShareTable_Past255_SeesEveryRow(255));
        Observer.Expect('255', 'grp=high count=0 empty=true has=true filters=[Int: 7] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(7)) ids= g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_SetFilter_Past255_CountsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_FlowFilter_SetFilter_Past255_CountsEveryRow(256));
        Observer.Expect('256', '3');
        Observer.Observe('300', Do_FlowFilter_SetFilter_Past255_CountsEveryRow(300));
        Observer.Expect('300', '3');
        Observer.Observe('2147483647', Do_FlowFilter_SetFilter_Past255_CountsEveryRow(2147483647));
        Observer.Expect('2147483647', '3');
        Observer.Observe('255', Do_FlowFilter_SetFilter_Past255_CountsEveryRow(255));
        Observer.Expect('255', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow(256));
        Observer.Expect('256', '3');
        Observer.Observe('300', Do_FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow(300));
        Observer.Expect('300', '3');
        Observer.Observe('2147483647', Do_FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow(2147483647));
        Observer.Expect('2147483647', '3');
        Observer.Observe('255', Do_FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow(255));
        Observer.Expect('255', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FlowField_SetRange_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_FlowField_SetRange_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('300', Do_FlowField_SetRange_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_FlowField_SetRange_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('255', Do_FlowField_SetRange_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'grp=high count=1 empty=false has=true filters=[FfK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field42=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure FlowField_FieldRefSetRange_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_FlowField_FieldRefSetRange_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('300', Do_FlowField_FieldRefSetRange_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('2147483647', Do_FlowField_FieldRefSetRange_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'high|3||VERSION(1) SORTING(Field1)');
        Observer.Observe('255', Do_FlowField_FieldRefSetRange_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'high|1|FfK: 2|VERSION(1) SORTING(Field1) WHERE(Field42=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure Media_SetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_Media_SetFilter_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('300', Do_Media_SetFilter_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_Media_SetFilter_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('255', Do_Media_SetFilter_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'grp=high count=0 empty=true has=true filters=[Med: {22222222-2222-2222-2222-222222222222}] view=VERSION(1) SORTING(Field1) WHERE(Field30=1({22222222-2222-2222-2222-222222222222})) ids= g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_SetFilter_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_MediaSet_SetFilter_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('300', Do_MediaSet_SetFilter_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('2147483647', Do_MediaSet_SetFilter_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[]');
        Observer.Observe('255', Do_MediaSet_SetFilter_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'grp=high count=0 empty=true has=true filters=[MSet: {22222222-2222-2222-2222-222222222222}] view=VERSION(1) SORTING(Field1) WHERE(Field31=1({22222222-2222-2222-2222-222222222222})) ids= g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SystemId_SetRange_Past255_SeesEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SystemId_SetRange_Past255_SeesEveryRow(256));
        Observer.Expect('256', '123false');
        Observer.Observe('300', Do_SystemId_SetRange_Past255_SeesEveryRow(300));
        Observer.Expect('300', '123false');
        Observer.Observe('2147483647', Do_SystemId_SetRange_Past255_SeesEveryRow(2147483647));
        Observer.Expect('2147483647', '123false');
        Observer.Observe('255', Do_SystemId_SetRange_Past255_SeesEveryRow(255));
        Observer.Expect('255', '2true');
        Observer.Verify();
    end;

    [Test]
    procedure SystemCreatedAt_SetFilter_Past255_SeesEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SystemCreatedAt_SetFilter_Past255_SeesEveryRow(256));
        Observer.Expect('256', '123false');
        Observer.Observe('300', Do_SystemCreatedAt_SetFilter_Past255_SeesEveryRow(300));
        Observer.Expect('300', '123false');
        Observer.Observe('2147483647', Do_SystemCreatedAt_SetFilter_Past255_SeesEveryRow(2147483647));
        Observer.Expect('2147483647', '123false');
        Observer.Observe('255', Do_SystemCreatedAt_SetFilter_Past255_SeesEveryRow(255));
        Observer.Expect('255', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure SystemRowVersion_SetRange_Past255_SeesEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SystemRowVersion_SetRange_Past255_SeesEveryRow(256));
        Observer.Expect('256', '123false');
        Observer.Observe('300', Do_SystemRowVersion_SetRange_Past255_SeesEveryRow(300));
        Observer.Expect('300', '123false');
        Observer.Observe('2147483647', Do_SystemRowVersion_SetRange_Past255_SeesEveryRow(2147483647));
        Observer.Expect('2147483647', '123false');
        Observer.Observe('255', Do_SystemRowVersion_SetRange_Past255_SeesEveryRow(255));
        Observer.Expect('255', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Past255_FindsTheRowOutsideTheFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_Find_Past255_FindsTheRowOutsideTheFilter(256));
        Observer.Expect('256', 'true2');
        Observer.Observe('300', Do_Find_Past255_FindsTheRowOutsideTheFilter(300));
        Observer.Expect('300', 'true2');
        Observer.Observe('2147483647', Do_Find_Past255_FindsTheRowOutsideTheFilter(2147483647));
        Observer.Expect('2147483647', 'true2');
        Observer.Observe('255', Do_Find_Past255_FindsTheRowOutsideTheFilter(255));
        Observer.Expect('255', 'false2');
        Observer.Verify();
    end;

    [Test]
    procedure FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter(256));
        Observer.Expect('256', 'true2');
        Observer.Observe('300', Do_FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter(300));
        Observer.Expect('300', 'true2');
        Observer.Observe('2147483647', Do_FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter(2147483647));
        Observer.Expect('2147483647', 'true2');
        Observer.Observe('255', Do_FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter(255));
        Observer.Expect('255', 'true3');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Past255_GoesToTheNextRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_Next_Past255_GoesToTheNextRow(256));
        Observer.Expect('256', '12');
        Observer.Observe('300', Do_Next_Past255_GoesToTheNextRow(300));
        Observer.Expect('300', '12');
        Observer.Observe('2147483647', Do_Next_Past255_GoesToTheNextRow(2147483647));
        Observer.Expect('2147483647', '12');
        Observer.Observe('255', Do_Next_Past255_GoesToTheNextRow(255));
        Observer.Expect('255', '13');
        Observer.Verify();
    end;

    [Test]
    procedure SetRangeInALoop_Past255_ReadsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SetRangeInALoop_Past255_ReadsEveryRow(256));
        Observer.Expect('256', '123');
        Observer.Observe('300', Do_SetRangeInALoop_Past255_ReadsEveryRow(300));
        Observer.Expect('300', '123');
        Observer.Observe('2147483647', Do_SetRangeInALoop_Past255_ReadsEveryRow(2147483647));
        Observer.Expect('2147483647', '123');
        Observer.Observe('255', Do_SetRangeInALoop_Past255_ReadsEveryRow(255));
        Observer.Expect('255', '13');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_Past255_ShowsTheMarkedRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_MarkedOnly_Past255_ShowsTheMarkedRow(256));
        Observer.Expect('256', 'grp=high count=1 empty=false has=false filters=[Marked: Yes] view=VERSION(1) SORTING(Field1) ids=1 g0=[Marked: Yes]');
        Observer.Observe('300', Do_MarkedOnly_Past255_ShowsTheMarkedRow(300));
        Observer.Expect('300', 'grp=high count=1 empty=false has=false filters=[Marked: Yes] view=VERSION(1) SORTING(Field1) ids=1 g0=[Marked: Yes]');
        Observer.Observe('2147483647', Do_MarkedOnly_Past255_ShowsTheMarkedRow(2147483647));
        Observer.Expect('2147483647', 'grp=high count=1 empty=false has=false filters=[Marked: Yes] view=VERSION(1) SORTING(Field1) ids=1 g0=[Marked: Yes]');
        Observer.Observe('255', Do_MarkedOnly_Past255_ShowsTheMarkedRow(255));
        Observer.Expect('255', 'grp=high count=0 empty=true has=true filters=[Marked: Yes, Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids= g0=[Marked: Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetTable_EveryGroup_HandsOnTheGroup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(-300));
        Observer.Expect('m300', '-300');
        Observer.Observe('m2', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(-2));
        Observer.Expect('m2', '-2');
        Observer.Observe('m1', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(-1));
        Observer.Expect('m1', '-1');
        Observer.Observe('1', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(1));
        Observer.Expect('1', '1');
        Observer.Observe('2', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(2));
        Observer.Expect('2', '2');
        Observer.Observe('7', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(7));
        Observer.Expect('7', '7');
        Observer.Observe('10', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(10));
        Observer.Expect('10', '10');
        Observer.Observe('254', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(254));
        Observer.Expect('254', '254');
        Observer.Observe('255', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(255));
        Observer.Expect('255', '255');
        Observer.Observe('256', Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(256));
        Observer.Expect('256', '256');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(-300));
        Observer.Expect('m300', '-300');
        Observer.Observe('m2', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(-2));
        Observer.Expect('m2', '-2');
        Observer.Observe('m1', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(-1));
        Observer.Expect('m1', '-1');
        Observer.Observe('1', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(1));
        Observer.Expect('1', '1');
        Observer.Observe('2', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(2));
        Observer.Expect('2', '2');
        Observer.Observe('7', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(7));
        Observer.Expect('7', '7');
        Observer.Observe('10', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(10));
        Observer.Expect('10', '10');
        Observer.Observe('254', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(254));
        Observer.Expect('254', '254');
        Observer.Observe('255', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(255));
        Observer.Expect('255', '255');
        Observer.Observe('256', Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(256));
        Observer.Expect('256', '256');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(-300));
        Observer.Expect('m300', '-300|123');
        Observer.Observe('m2', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(-2));
        Observer.Expect('m2', '-2|123');
        Observer.Observe('m1', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(-1));
        Observer.Expect('m1', '-1|123');
        Observer.Observe('1', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(1));
        Observer.Expect('1', '1|123');
        Observer.Observe('2', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(2));
        Observer.Expect('2', '2|123');
        Observer.Observe('7', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(7));
        Observer.Expect('7', '7|123');
        Observer.Observe('10', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(10));
        Observer.Expect('10', '10|123');
        Observer.Observe('254', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(254));
        Observer.Expect('254', '254|123');
        Observer.Observe('255', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(255));
        Observer.Expect('255', '255|123');
        Observer.Observe('256', Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(256));
        Observer.Expect('256', '256|123');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(-300));
        Observer.Expect('m300', '-300');
        Observer.Observe('m2', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(-2));
        Observer.Expect('m2', '-2');
        Observer.Observe('m1', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(-1));
        Observer.Expect('m1', '-1');
        Observer.Observe('1', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(1));
        Observer.Expect('1', '1');
        Observer.Observe('2', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(2));
        Observer.Expect('2', '2');
        Observer.Observe('7', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(7));
        Observer.Expect('7', '7');
        Observer.Observe('10', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(10));
        Observer.Expect('10', '10');
        Observer.Observe('254', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(254));
        Observer.Expect('254', '254');
        Observer.Observe('255', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(255));
        Observer.Expect('255', '255');
        Observer.Observe('256', Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(256));
        Observer.Expect('256', '256');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(-300));
        Observer.Expect('m300', '-300');
        Observer.Observe('m2', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(-2));
        Observer.Expect('m2', '-2');
        Observer.Observe('m1', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(-1));
        Observer.Expect('m1', '-1');
        Observer.Observe('1', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(1));
        Observer.Expect('1', '1');
        Observer.Observe('2', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(2));
        Observer.Expect('2', '2');
        Observer.Observe('7', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(7));
        Observer.Expect('7', '7');
        Observer.Observe('10', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(10));
        Observer.Expect('10', '10');
        Observer.Observe('254', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(254));
        Observer.Expect('254', '254');
        Observer.Observe('255', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(255));
        Observer.Expect('255', '255');
        Observer.Observe('256', Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(256));
        Observer.Expect('256', '256');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetTable_Group0_TargetInAGroup_TakesGroup0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_RecordRefSetTable_Group0_TargetInAGroup_TakesGroup0(256));
        Observer.Expect('256', '0');
        Observer.Observe('300', Do_RecordRefSetTable_Group0_TargetInAGroup_TakesGroup0(300));
        Observer.Expect('300', '0');
        Observer.Observe('2147483647', Do_RecordRefSetTable_Group0_TargetInAGroup_TakesGroup0(2147483647));
        Observer.Expect('2147483647', '0');
        Observer.Observe('255', Do_RecordRefSetTable_Group0_TargetInAGroup_TakesGroup0(255));
        Observer.Expect('255', '0');
        Observer.Verify();
    end;

    [Test]
    procedure GetRangeMin_Past255_RaisesAsWithoutAFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_GetRangeMin_Past255_RaisesAsWithoutAFilter(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'Specify a filter for the Int field in the FGO Row table.');
        asserterror Do_GetRangeMin_Past255_RaisesAsWithoutAFilter(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'Specify a filter for the Int field in the FGO Row table.');
        asserterror Do_GetRangeMin_Past255_RaisesAsWithoutAFilter(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'Specify a filter for the Int field in the FGO Row table.');
        Observer.Observe('255', Do_GetRangeMin_Past255_RaisesAsWithoutAFilter(255));
        Observer.Expect('255', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GetRangeMax_Past255_RaisesAsWithoutAFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_GetRangeMax_Past255_RaisesAsWithoutAFilter(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'Specify a filter for the Int field in the FGO Row table.');
        asserterror Do_GetRangeMax_Past255_RaisesAsWithoutAFilter(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'Specify a filter for the Int field in the FGO Row table.');
        asserterror Do_GetRangeMax_Past255_RaisesAsWithoutAFilter(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'Specify a filter for the Int field in the FGO Row table.');
        Observer.Observe('255', Do_GetRangeMax_Past255_RaisesAsWithoutAFilter(255));
        Observer.Expect('255', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'Specify a filter for the Int field in the FGO Row table.');
        asserterror Do_FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'Specify a filter for the Int field in the FGO Row table.');
        asserterror Do_FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'Specify a filter for the Int field in the FGO Row table.');
        Observer.Observe('255', Do_FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter(255));
        Observer.Expect('255', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FindFirst_NoRow_Past255_SaysTheTableIsEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_FindFirst_NoRow_Past255_SaysTheTableIsEmpty(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'The FGO Row table is empty.');
        asserterror Do_FindFirst_NoRow_Past255_SaysTheTableIsEmpty(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'The FGO Row table is empty.');
        asserterror Do_FindFirst_NoRow_Past255_SaysTheTableIsEmpty(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'The FGO Row table is empty.');
        asserterror Do_FindFirst_NoRow_Past255_SaysTheTableIsEmpty(255);
        Observer.Observe('255', GetLastErrorText());
        Observer.Expect('255', 'There is no FGO Row within the filter.\\Filters: Int: 77');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForInteger_Past255_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForInteger_Past255_Raises(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_SetFilter_TextForInteger_Past255_Raises(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_SetFilter_TextForInteger_Past255_Raises(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_SetFilter_TextForInteger_Past255_Raises(255);
        Observer.Observe('255', GetLastErrorText());
        Observer.Expect('255', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForDate_Past255_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForDate_Past255_Raises(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'The filter "nodate" is not valid for the Date field on the FGO Row table. The format of the Date ''nodate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        asserterror Do_SetFilter_TextForDate_Past255_Raises(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'The filter "nodate" is not valid for the Date field on the FGO Row table. The format of the Date ''nodate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        asserterror Do_SetFilter_TextForDate_Past255_Raises(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'The filter "nodate" is not valid for the Date field on the FGO Row table. The format of the Date ''nodate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        asserterror Do_SetFilter_TextForDate_Past255_Raises(255);
        Observer.Observe('255', GetLastErrorText());
        Observer.Expect('255', 'The filter "nodate" is not valid for the Date field on the FGO Row table. The format of the Date ''nodate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForGuid_Past255_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForGuid_Past255_Raises(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'The filter "nope" is not valid for the Guid field on the FGO Row table. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        asserterror Do_SetFilter_TextForGuid_Past255_Raises(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'The filter "nope" is not valid for the Guid field on the FGO Row table. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        asserterror Do_SetFilter_TextForGuid_Past255_Raises(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'The filter "nope" is not valid for the Guid field on the FGO Row table. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        asserterror Do_SetFilter_TextForGuid_Past255_Raises(255);
        Observer.Observe('255', GetLastErrorText());
        Observer.Expect('255', 'The filter "nope" is not valid for the Guid field on the FGO Row table. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForOption_Past255_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForOption_Past255_Raises(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'The filter "Nope" is not valid for the Opt field on the FGO Row table. ''Nope'' is not an option. The existing options are:  ,One,Two,Three');
        asserterror Do_SetFilter_TextForOption_Past255_Raises(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'The filter "Nope" is not valid for the Opt field on the FGO Row table. ''Nope'' is not an option. The existing options are:  ,One,Two,Three');
        asserterror Do_SetFilter_TextForOption_Past255_Raises(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'The filter "Nope" is not valid for the Opt field on the FGO Row table. ''Nope'' is not an option. The existing options are:  ,One,Two,Three');
        asserterror Do_SetFilter_TextForOption_Past255_Raises(255);
        Observer.Observe('255', GetLastErrorText());
        Observer.Expect('255', 'The filter "Nope" is not valid for the Opt field on the FGO Row table. ''Nope'' is not an option. The existing options are:  ,One,Two,Three');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_OpenParenthesis_Past255_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_OpenParenthesis_Past255_Raises(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'The filter "(A" is not valid for the Cod field on the FGO Row table. A '')'' is missing.');
        asserterror Do_SetFilter_OpenParenthesis_Past255_Raises(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'The filter "(A" is not valid for the Cod field on the FGO Row table. A '')'' is missing.');
        asserterror Do_SetFilter_OpenParenthesis_Past255_Raises(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'The filter "(A" is not valid for the Cod field on the FGO Row table. A '')'' is missing.');
        asserterror Do_SetFilter_OpenParenthesis_Past255_Raises(255);
        Observer.Observe('255', GetLastErrorText());
        Observer.Expect('255', 'The filter "(A" is not valid for the Cod field on the FGO Row table. A '')'' is missing.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefSetFilter_TextForInteger_Past255_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_FieldRefSetFilter_TextForInteger_Past255_Raises(256);
        Observer.Observe('256', GetLastErrorText());
        Observer.Expect('256', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_FieldRefSetFilter_TextForInteger_Past255_Raises(300);
        Observer.Observe('300', GetLastErrorText());
        Observer.Expect('300', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_FieldRefSetFilter_TextForInteger_Past255_Raises(2147483647);
        Observer.Observe('2147483647', GetLastErrorText());
        Observer.Expect('2147483647', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_FieldRefSetFilter_TextForInteger_Past255_Raises(255);
        Observer.Observe('255', GetLastErrorText());
        Observer.Expect('255', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SortingAndWhere_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SetView_SortingAndWhere_Past255_KeepsTheSorting(-2));
        Observer.Expect('m2', 'grp=-2 count=2 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field22) ORDER(1) WHERE(Field10=1(2..3)) ids=32 g0=[]');
        Observer.Observe('m300', Do_SetView_SortingAndWhere_Past255_KeepsTheSorting(-300));
        Observer.Expect('m300', 'grp=-300 count=2 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field22) ORDER(1) WHERE(Field10=1(2..3)) ids=32 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstOnTwoFields_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SetView_ConstOnTwoFields_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', 'grp=-2 count=1 empty=false has=true filters=[Int: 2, Cod: TWO] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2),Field22=1(TWO)) ids=2 g0=[]');
        Observer.Observe('m300', Do_SetView_ConstOnTwoFields_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', 'grp=-300 count=1 empty=false has=true filters=[Int: 2, Cod: TWO] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2),Field22=1(TWO)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Group0Filter_NegativeGroup_AppliesWithIt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SetView_Past255_LeavesTheGroup0Filter(-2));
        Observer.Expect('m2', 'grp=-2 count=0 empty=true has=true filters=[Cod: TWZ] view=VERSION(1) SORTING(Field1) WHERE(Field22=1(TWZ)) ids= g0=[Int: 2]');
        Observer.Observe('m300', Do_SetView_Past255_LeavesTheGroup0Filter(-300));
        Observer.Expect('m300', 'grp=-300 count=0 empty=true has=true filters=[Cod: TWZ] view=VERSION(1) SORTING(Field1) WHERE(Field22=1(TWZ)) ids= g0=[Int: 2]');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetView_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_RecordRefSetView_Past255_KeepsTheSorting(-2));
        Observer.Expect('m2', '-2|1|Int: 2|VERSION(1) SORTING(Field22) ORDER(1) WHERE(Field10=1(2))');
        Observer.Observe('m300', Do_RecordRefSetView_Past255_KeepsTheSorting(-300));
        Observer.Expect('m300', '-300|1|Int: 2|VERSION(1) SORTING(Field22) ORDER(1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure SetRecFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SetRecFilter_Past255_LeavesTheGroup0Filter(-2));
        Observer.Expect('m2', 'grp=-2 count=0 empty=true has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids= g0=[PK: 3]');
        Observer.Observe('m300', Do_SetRecFilter_Past255_LeavesTheGroup0Filter(-300));
        Observer.Expect('m300', 'grp=-300 count=0 empty=true has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids= g0=[PK: 3]');
        Observer.Verify();
    end;

    [Test]
    procedure SetRecFilter_OtherKey_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SetRecFilter_OtherKey_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', 'grp=-2 count=1 empty=false has=true filters=[PK: 2, Cod: TWO] view=VERSION(1) SORTING(Field22) WHERE(Field1=1(2),Field22=1(TWO)) ids=2 g0=[]');
        Observer.Observe('m300', Do_SetRecFilter_OtherKey_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', 'grp=-300 count=1 empty=false has=true filters=[PK: 2, Cod: TWO] view=VERSION(1) SORTING(Field22) WHERE(Field1=1(2),Field22=1(TWO)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetRecFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_RecordRefSetRecFilter_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', '-2|1|PK: 2|VERSION(1) SORTING(Field1) WHERE(Field1=1(2))');
        Observer.Observe('m300', Do_RecordRefSetRecFilter_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', '-300|1|PK: 2|VERSION(1) SORTING(Field1) WHERE(Field1=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefDuplicate_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_RecordRefDuplicate_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', '-2|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Observe('m300', Do_RecordRefDuplicate_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', '-300|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCopy_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_RecordRefCopy_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', '-2|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Observe('m300', Do_RecordRefCopy_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', '-300|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefReads_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_RecordRefReads_Past255_SeeEveryRow(-2));
        Observer.Expect('m2', 'truefalsetrue2');
        Observer.Observe('m300', Do_RecordRefReads_Past255_SeeEveryRow(-300));
        Observer.Expect('m300', 'truefalsetrue2');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefGetTable_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_RecordRefGetTable_Past255_SeesEveryRow(-2));
        Observer.Expect('m2', '-2|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Observe('m300', Do_RecordRefGetTable_Past255_SeesEveryRow(-300));
        Observer.Expect('m300', '-300|1|Int: 2|VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_IntoNegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_CopyFilter_IntoHighGroup_LeavesTheGroup0Filter(-2));
        Observer.Expect('m2', 'grp=-2 count=0 empty=true has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids= g0=[Int: 3]');
        Observer.Observe('m300', Do_CopyFilter_IntoHighGroup_LeavesTheGroup0Filter(-300));
        Observer.Expect('m300', 'grp=-300 count=0 empty=true has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids= g0=[Int: 3]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_OtherField_IntoNegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter(-2));
        Observer.Expect('m2', 'grp=-2 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[]');
        Observer.Observe('m300', Do_CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter(-300));
        Observer.Expect('m300', 'grp=-300 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_OtherTable_IntoNegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter(-2));
        Observer.Expect('m2', 'grp=-2 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[]');
        Observer.Observe('m300', Do_CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter(-300));
        Observer.Expect('m300', 'grp=-300 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_FlowFilter_IntoNegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow(-2));
        Observer.Expect('m2', '1');
        Observer.Observe('m300', Do_CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow(-300));
        Observer.Expect('m300', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_ArrayElement_Past255_SeesEveryRow(-2));
        Observer.Expect('m2', 'grp=-2 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[]');
        Observer.Observe('m300', Do_ArrayElement_Past255_SeesEveryRow(-300));
        Observer.Expect('m300', 'grp=-300 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyShareTable_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_CopyShareTable_Past255_SeesEveryRow(-2));
        Observer.Expect('m2', 'grp=-2 count=0 empty=true has=true filters=[Int: 7] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(7)) ids= g0=[]');
        Observer.Observe('m300', Do_CopyShareTable_Past255_SeesEveryRow(-300));
        Observer.Expect('m300', 'grp=-300 count=0 empty=true has=true filters=[Int: 7] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(7)) ids= g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_SetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FlowFilter_SetFilter_Past255_CountsEveryRow(-2));
        Observer.Expect('m2', '2');
        Observer.Observe('m300', Do_FlowFilter_SetFilter_Past255_CountsEveryRow(-300));
        Observer.Expect('m300', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_SetAutoCalcFields_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow(-2));
        Observer.Expect('m2', '1');
        Observer.Observe('m300', Do_FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow(-300));
        Observer.Expect('m300', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FlowField_SetRange_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FlowField_SetRange_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', 'grp=-2 count=1 empty=false has=true filters=[FfK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field42=1(2)) ids=2 g0=[]');
        Observer.Observe('m300', Do_FlowField_SetRange_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', 'grp=-300 count=1 empty=false has=true filters=[FfK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field42=1(2)) ids=2 g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure FlowField_FieldRefSetRange_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FlowField_FieldRefSetRange_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', '-2|1|FfK: 2|VERSION(1) SORTING(Field1) WHERE(Field42=1(2))');
        Observer.Observe('m300', Do_FlowField_FieldRefSetRange_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', '-300|1|FfK: 2|VERSION(1) SORTING(Field1) WHERE(Field42=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure Media_SetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_Media_SetFilter_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', 'grp=-2 count=0 empty=true has=true filters=[Med: {22222222-2222-2222-2222-222222222222}] view=VERSION(1) SORTING(Field1) WHERE(Field30=1({22222222-2222-2222-2222-222222222222})) ids= g0=[]');
        Observer.Observe('m300', Do_Media_SetFilter_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', 'grp=-300 count=0 empty=true has=true filters=[Med: {22222222-2222-2222-2222-222222222222}] view=VERSION(1) SORTING(Field1) WHERE(Field30=1({22222222-2222-2222-2222-222222222222})) ids= g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_SetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_MediaSet_SetFilter_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', 'grp=-2 count=0 empty=true has=true filters=[MSet: {22222222-2222-2222-2222-222222222222}] view=VERSION(1) SORTING(Field1) WHERE(Field31=1({22222222-2222-2222-2222-222222222222})) ids= g0=[]');
        Observer.Observe('m300', Do_MediaSet_SetFilter_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', 'grp=-300 count=0 empty=true has=true filters=[MSet: {22222222-2222-2222-2222-222222222222}] view=VERSION(1) SORTING(Field1) WHERE(Field31=1({22222222-2222-2222-2222-222222222222})) ids= g0=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SystemId_SetRange_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SystemId_SetRange_Past255_SeesEveryRow(-2));
        Observer.Expect('m2', '2true');
        Observer.Observe('m300', Do_SystemId_SetRange_Past255_SeesEveryRow(-300));
        Observer.Expect('m300', '2true');
        Observer.Verify();
    end;

    [Test]
    procedure SystemCreatedAt_SetFilter_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SystemCreatedAt_SetFilter_Past255_SeesEveryRow(-2));
        Observer.Expect('m2', 'true');
        Observer.Observe('m300', Do_SystemCreatedAt_SetFilter_Past255_SeesEveryRow(-300));
        Observer.Expect('m300', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure SystemRowVersion_SetRange_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SystemRowVersion_SetRange_Past255_SeesEveryRow(-2));
        Observer.Expect('m2', 'true');
        Observer.Observe('m300', Do_SystemRowVersion_SetRange_Past255_SeesEveryRow(-300));
        Observer.Expect('m300', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure Find_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_Find_Past255_FindsTheRowOutsideTheFilter(-2));
        Observer.Expect('m2', 'false2');
        Observer.Observe('m300', Do_Find_Past255_FindsTheRowOutsideTheFilter(-300));
        Observer.Expect('m300', 'false2');
        Observer.Verify();
    end;

    [Test]
    procedure FindEqualSmallerGreater_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter(-2));
        Observer.Expect('m2', 'true3');
        Observer.Observe('m300', Do_FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter(-300));
        Observer.Expect('m300', 'true3');
        Observer.Verify();
    end;

    [Test]
    procedure Next_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_Next_Past255_GoesToTheNextRow(-2));
        Observer.Expect('m2', '13');
        Observer.Observe('m300', Do_Next_Past255_GoesToTheNextRow(-300));
        Observer.Expect('m300', '13');
        Observer.Verify();
    end;

    [Test]
    procedure SetRangeInALoop_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_SetRangeInALoop_Past255_ReadsEveryRow(-2));
        Observer.Expect('m2', '13');
        Observer.Observe('m300', Do_SetRangeInALoop_Past255_ReadsEveryRow(-300));
        Observer.Expect('m300', '13');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_MarkedOnly_Past255_ShowsTheMarkedRow(-2));
        Observer.Expect('m2', 'grp=-2 count=0 empty=true has=true filters=[Marked: Yes, Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids= g0=[Marked: Yes]');
        Observer.Observe('m300', Do_MarkedOnly_Past255_ShowsTheMarkedRow(-300));
        Observer.Expect('m300', 'grp=-300 count=0 empty=true has=true filters=[Marked: Yes, Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids= g0=[Marked: Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure GetRangeMin_NegativeGroup_ReadsTheFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_GetRangeMin_Past255_RaisesAsWithoutAFilter(-2));
        Observer.Expect('m2', '2');
        Observer.Observe('m300', Do_GetRangeMin_Past255_RaisesAsWithoutAFilter(-300));
        Observer.Expect('m300', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GetRangeMax_NegativeGroup_ReadsTheFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_GetRangeMax_Past255_RaisesAsWithoutAFilter(-2));
        Observer.Expect('m2', '3');
        Observer.Observe('m300', Do_GetRangeMax_Past255_RaisesAsWithoutAFilter(-300));
        Observer.Expect('m300', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetRangeMin_NegativeGroup_ReadsTheFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter(-2));
        Observer.Expect('m2', '2');
        Observer.Observe('m300', Do_FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter(-300));
        Observer.Expect('m300', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FindFirst_NoRow_NegativeGroup_NamesTheFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_FindFirst_NoRow_Past255_SaysTheTableIsEmpty(-2);
        Observer.Observe('m2', GetLastErrorText());
        Observer.Expect('m2', 'There is no FGO Row within the filter.\\Filters: Int: 77');
        asserterror Do_FindFirst_NoRow_Past255_SaysTheTableIsEmpty(-300);
        Observer.Observe('m300', GetLastErrorText());
        Observer.Expect('m300', 'There is no FGO Row within the filter.\\Filters: Int: 77');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForInteger_NegativeGroup_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForInteger_Past255_Raises(-2);
        Observer.Observe('m2', GetLastErrorText());
        Observer.Expect('m2', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_SetFilter_TextForInteger_Past255_Raises(-300);
        Observer.Observe('m300', GetLastErrorText());
        Observer.Expect('m300', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForDate_NegativeGroup_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForDate_Past255_Raises(-2);
        Observer.Observe('m2', GetLastErrorText());
        Observer.Expect('m2', 'The filter "nodate" is not valid for the Date field on the FGO Row table. The format of the Date ''nodate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        asserterror Do_SetFilter_TextForDate_Past255_Raises(-300);
        Observer.Observe('m300', GetLastErrorText());
        Observer.Expect('m300', 'The filter "nodate" is not valid for the Date field on the FGO Row table. The format of the Date ''nodate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForGuid_NegativeGroup_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForGuid_Past255_Raises(-2);
        Observer.Observe('m2', GetLastErrorText());
        Observer.Expect('m2', 'The filter "nope" is not valid for the Guid field on the FGO Row table. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        asserterror Do_SetFilter_TextForGuid_Past255_Raises(-300);
        Observer.Observe('m300', GetLastErrorText());
        Observer.Expect('m300', 'The filter "nope" is not valid for the Guid field on the FGO Row table. Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_TextForOption_NegativeGroup_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_TextForOption_Past255_Raises(-2);
        Observer.Observe('m2', GetLastErrorText());
        Observer.Expect('m2', 'The filter "Nope" is not valid for the Opt field on the FGO Row table. ''Nope'' is not an option. The existing options are:  ,One,Two,Three');
        asserterror Do_SetFilter_TextForOption_Past255_Raises(-300);
        Observer.Observe('m300', GetLastErrorText());
        Observer.Expect('m300', 'The filter "Nope" is not valid for the Opt field on the FGO Row table. ''Nope'' is not an option. The existing options are:  ,One,Two,Three');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_OpenParenthesis_NegativeGroup_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_SetFilter_OpenParenthesis_Past255_Raises(-2);
        Observer.Observe('m2', GetLastErrorText());
        Observer.Expect('m2', 'The filter "(A" is not valid for the Cod field on the FGO Row table. A '')'' is missing.');
        asserterror Do_SetFilter_OpenParenthesis_Past255_Raises(-300);
        Observer.Observe('m300', GetLastErrorText());
        Observer.Expect('m300', 'The filter "(A" is not valid for the Cod field on the FGO Row table. A '')'' is missing.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefSetFilter_TextForInteger_NegativeGroup_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Do_FieldRefSetFilter_TextForInteger_Past255_Raises(-2);
        Observer.Observe('m2', GetLastErrorText());
        Observer.Expect('m2', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        asserterror Do_FieldRefSetFilter_TextForInteger_Past255_Raises(-300);
        Observer.Observe('m300', GetLastErrorText());
        Observer.Expect('m300', 'The filter "abc" is not valid for the Int field on the FGO Row table. The value "abc" can''t be evaluated into type Integer.');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Lib.Clean();
    end;

    local procedure Do_SetView_SortingAndWhere_Past255_KeepsTheSorting(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetView('sorting(Cod) order(descending) where(Int=filter(2..3))');
        V := Lib.State(R);
    end;

    local procedure Do_SetView_ConstOnTwoFields_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetView('where(Int=const(2),Cod=const(TWO))');
        V := Lib.State(R);
    end;

    local procedure Do_SetView_Past255_LeavesTheGroup0Filter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.SetRange(Int, 2);
        R.FilterGroup(G);
        R.SetView('where(Cod=filter(TWZ))');
        V := Lib.State(R);
    end;

    local procedure Do_RecordRefSetView_Past255_KeepsTheSorting(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R);
        RR.FilterGroup(G);
        RR.SetView('sorting(Cod) order(descending) where(Int=filter(2))');
        V := Lib.Name(RR.FilterGroup()) + '|' + Format(RR.Count(), 0, 9) + '|' + RR.GetFilters() + '|' + RR.GetView(false);
    end;

    local procedure Do_SetRecFilter_Past255_LeavesTheGroup0Filter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.Get(2);
        R.SetRange(PK, 3);
        R.FilterGroup(G);
        R.SetRecFilter();
        V := Lib.State(R);
    end;

    local procedure Do_SetRecFilter_OtherKey_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.SetCurrentKey(Cod);
        R.Get(2);
        R.FilterGroup(G);
        R.SetRecFilter();
        V := Lib.State(R);
    end;

    local procedure Do_RecordRefSetRecFilter_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
    begin
        Lib.Fill(R);
        R.Get(2);
        RR.GetTable(R);
        RR.FilterGroup(G);
        RR.SetRecFilter();
        V := Lib.Name(RR.FilterGroup()) + '|' + Format(RR.Count(), 0, 9) + '|' + RR.GetFilters() + '|' + RR.GetView(false);
    end;

    local procedure Do_RecordRefDuplicate_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        RR2: RecordRef;
        FR: FieldRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Int));
        FR.SetRange(2);
        RR2 := RR.Duplicate();
        V := Lib.Name(RR2.FilterGroup()) + '|' + Format(RR2.Count(), 0, 9) + '|' + RR2.GetFilters() + '|' + RR2.GetView(false);
    end;

    local procedure Do_RecordRefCopy_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        RR2: RecordRef;
        FR: FieldRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Int));
        FR.SetRange(2);
        RR2.Open(Database::"REC FGO Row");
        RR2.Copy(RR);
        V := Lib.Name(RR2.FilterGroup()) + '|' + Format(RR2.Count(), 0, 9) + '|' + RR2.GetFilters() + '|' + RR2.GetView(false);
    end;

    local procedure Do_RecordRefReads_Past255_SeeEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Int));
        FR.SetRange(2);
        V := Format(RR.HasFilter(), 0, 9) + Format(RR.IsEmpty(), 0, 9) + Format(RR.FindLast(), 0, 9);
        FR := RR.Field(R.FieldNo(PK));
        V += Format(FR.Value());
    end;

    local procedure Do_RecordRefGetTable_Past255_SeesEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        RR: RecordRef;
    begin
        Lib.Fill(R);
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        RR.GetTable(R2);
        V := Lib.Name(RR.FilterGroup()) + '|' + Format(RR.Count(), 0, 9) + '|' + RR.GetFilters() + '|' + RR.GetView(false);
    end;

    local procedure Do_CopyFilter_IntoHighGroup_LeavesTheGroup0Filter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R2.SetRange(Int, 2);
        R.SetRange(Int, 3);
        R.FilterGroup(G);
        R2.CopyFilter(Int, R.Int);
        V := Lib.State(R);
    end;

    local procedure Do_CopyFilter_OtherField_IntoHighGroup_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R2.SetRange(Int, 2);
        R.FilterGroup(G);
        R2.CopyFilter(Int, R.PK);
        V := Lib.State(R);
    end;

    local procedure Do_CopyFilter_OtherTable_IntoHighGroup_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        Oth: Record "REC FGO Other";
    begin
        Lib.Fill(R);
        Oth.SetRange(Int, 2);
        R.FilterGroup(G);
        Oth.CopyFilter(Int, R.Int);
        V := Lib.State(R);
    end;

    local procedure Do_CopyFilter_FlowFilter_IntoHighGroup_CountsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R2.SetRange(Int, 2);
        R.FilterGroup(G);
        R2.CopyFilter(Int, R.Flt);
        R.Get(1);
        R.CalcFields(Ff);
        V := Format(R.Ff);
    end;

    local procedure Do_ArrayElement_Past255_SeesEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        Arr: array[2] of Record "REC FGO Row";
    begin
        Lib.Fill(R);
        Arr[2].FilterGroup(G);
        Arr[2].SetRange(Int, 2);
        V := Lib.State(Arr[2]);
    end;

    local procedure Do_CopyShareTable_Past255_SeesEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        Tmp: Record "REC FGO Row" temporary;
        Tmp2: Record "REC FGO Row" temporary;
    begin
        Lib.Fill(R);
        Tmp.PK := 1;
        Tmp.Insert();
        Tmp.FilterGroup(G);
        Tmp.SetRange(Int, 7);
        Tmp2.Copy(Tmp, true);
        V := Lib.State(Tmp2);
    end;

    local procedure Do_FlowFilter_SetFilter_Past255_CountsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(Flt, '2|3');
        R.Get(1);
        R.CalcFields(Ff);
        V := Format(R.Ff);
    end;

    local procedure Do_FlowFilter_SetAutoCalcFields_Past255_CountsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetRange(Flt, 2);
        R.SetAutoCalcFields(Ff);
        R.FindFirst();
        V := Format(R.Ff);
    end;

    local procedure Do_FlowField_SetRange_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetRange(FfK, 2);
        V := Lib.State(R);
    end;

    local procedure Do_FlowField_FieldRefSetRange_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(FfK));
        FR.SetRange(2);
        V := Lib.Name(RR.FilterGroup()) + '|' + Format(RR.Count(), 0, 9) + '|' + RR.GetFilters() + '|' + RR.GetView(false);
    end;

    local procedure Do_Media_SetFilter_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(Med, '{22222222-2222-2222-2222-222222222222}');
        V := Lib.State(R);
    end;

    local procedure Do_MediaSet_SetFilter_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(MSet, '{22222222-2222-2222-2222-222222222222}');
        V := Lib.State(R);
    end;

    local procedure Do_SystemId_SetRange_Past255_SeesEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.Get(2);
        R.FilterGroup(G);
        R.SetRange(SystemId, R.SystemId);
        V := Lib.Ids(R) + Format(R.HasFilter(), 0, 9);
    end;

    local procedure Do_SystemCreatedAt_SetFilter_Past255_SeesEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.Get(2);
        R.FilterGroup(G);
        R.SetFilter(SystemCreatedAt, '>%1', CurrentDateTime() + 100000000);
        V := Lib.Ids(R) + Format(R.HasFilter(), 0, 9);
    end;

    local procedure Do_SystemRowVersion_SetRange_Past255_SeesEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.Get(2);
        R.FilterGroup(G);
        R.SetRange(SystemRowVersion, 0);
        V := Lib.Ids(R) + Format(R.HasFilter(), 0, 9);
    end;

    local procedure Do_Find_Past255_FindsTheRowOutsideTheFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.Get(2);
        R.FilterGroup(G);
        R.SetRange(Int, 3);
        V := Format(R.Find(), 0, 9) + Format(R.PK);
    end;

    local procedure Do_FindEqualSmallerGreater_Past255_FindsTheRowOutsideTheFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.Get(2);
        R.FilterGroup(G);
        R.SetRange(Int, 3);
        V := Format(R.Find('=<>'), 0, 9) + Format(R.PK);
    end;

    local procedure Do_Next_Past255_GoesToTheNextRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FindFirst();
        R.FilterGroup(G);
        R.SetRange(Int, 3);
        V := Format(R.Next()) + Format(R.PK);
    end;

    local procedure Do_SetRangeInALoop_Past255_ReadsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        if R.FindSet() then
            repeat
                V += Format(R.PK);
                R.SetRange(Int, 3);
            until R.Next() = 0;
    end;

    local procedure Do_MarkedOnly_Past255_ShowsTheMarkedRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.Get(1);
        R.Mark(true);
        R.FilterGroup(G);
        R.SetRange(Int, 2);
        R.MarkedOnly(true);
        V := Lib.State(R);
    end;

    local procedure Do_RecordRefSetTable_EveryGroup_HandsOnTheGroup(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        RR: RecordRef;
    begin
        Lib.Fill(R);
        R2.FilterGroup(G);
        RR.GetTable(R2);
        RR.SetTable(R);
        V := Format(R.FilterGroup(), 0, 9);
    end;

    local procedure Do_RecordRefSetTable_EveryGroupSetOnTheRef_HandsOnTheGroup(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        RR: RecordRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R2);
        RR.FilterGroup(G);
        RR.SetTable(R);
        V := Format(R.FilterGroup(), 0, 9);
    end;

    local procedure Do_RecordRefSetTable_EveryGroup_TargetInGroup4_TakesTheGroup(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        RR: RecordRef;
    begin
        Lib.Fill(R);
        R.FilterGroup(4);
        R.SetRange(Int, 3);
        R2.FilterGroup(G);
        RR.GetTable(R2);
        RR.SetTable(R);
        V := Format(R.FilterGroup(), 0, 9) + '|' + Lib.Ids(R);
    end;

    local procedure Do_RecordRefSetTable_EveryGroup_Temporary_HandsOnTheGroup(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        Tmp: Record "REC FGO Row" temporary;
        Tmp2: Record "REC FGO Row" temporary;
    begin
        Lib.Fill(R);
        Tmp.FilterGroup(G);
        RR.GetTable(Tmp);
        RR.SetTable(Tmp2);
        V := Format(Tmp2.FilterGroup(), 0, 9);
    end;

    local procedure Do_RecordRefSetTable_EveryGroup_ShareTable_HandsOnTheGroup(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        Tmp: Record "REC FGO Row" temporary;
        Tmp2: Record "REC FGO Row" temporary;
    begin
        Lib.Fill(R);
        Tmp.FilterGroup(G);
        RR.GetTable(Tmp);
        RR.SetTable(Tmp2, true);
        V := Format(Tmp2.FilterGroup(), 0, 9);
    end;

    local procedure Do_RecordRefSetTable_Group0_TargetInAGroup_TakesGroup0(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        RR: RecordRef;
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        RR.GetTable(R2);
        RR.SetTable(R);
        V := Format(R.FilterGroup(), 0, 9);
    end;

    local procedure Do_GetRangeMin_Past255_RaisesAsWithoutAFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetRange(Int, 2, 3);
        V := Format(R.GetRangeMin(Int));
    end;

    local procedure Do_GetRangeMax_Past255_RaisesAsWithoutAFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetRange(Int, 2, 3);
        V := Format(R.GetRangeMax(Int));
    end;

    local procedure Do_FieldRefGetRangeMin_Past255_RaisesAsWithoutAFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Int));
        FR.SetRange(2, 3);
        V := Format(FR.GetRangeMin());
    end;

    local procedure Do_FindFirst_NoRow_Past255_SaysTheTableIsEmpty(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.SetRange(PK, 55);
        R.FilterGroup(G);
        R.SetRange(Int, 77);
        R.FindFirst();
    end;

    local procedure Do_SetFilter_TextForInteger_Past255_Raises(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(Int, 'abc');
    end;

    local procedure Do_SetFilter_TextForDate_Past255_Raises(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(Date, 'nodate');
    end;

    local procedure Do_SetFilter_TextForGuid_Past255_Raises(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(Guid, 'nope');
    end;

    local procedure Do_SetFilter_TextForOption_Past255_Raises(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(Opt, 'Nope');
    end;

    local procedure Do_SetFilter_OpenParenthesis_Past255_Raises(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
    begin
        Lib.Fill(R);
        R.FilterGroup(G);
        R.SetFilter(Cod, '(A');
    end;

    local procedure Do_FieldRefSetFilter_TextForInteger_Past255_Raises(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Lib.Fill(R);
        RR.GetTable(R);
        RR.FilterGroup(G);
        FR := RR.Field(R.FieldNo(Int));
        FR.SetFilter('abc');
    end;
}

codeunit 97775 "REC FGO Objects"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC FGO Lib";
        Log: Codeunit "REC FGO Log";

    [Test]
    procedure PageSetTableView_Past255_ShowsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_PageSetTableView_Past255_ShowsEveryRow(256));
        Observer.Expect('256', '1230|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('300', Do_PageSetTableView_Past255_ShowsEveryRow(300));
        Observer.Expect('300', '1230|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('2147483647', Do_PageSetTableView_Past255_ShowsEveryRow(2147483647));
        Observer.Expect('2147483647', '1230|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('255', Do_PageSetTableView_Past255_ShowsEveryRow(255));
        Observer.Expect('255', '20|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetTableView_Past255_KeepsTheGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_PageSetTableView_Past255_KeepsTheGroup0Filter(256));
        Observer.Expect('256', '230|grp=0 count=2 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2..3)) ids=23 g0=[Int: 2..3];');
        Observer.Observe('300', Do_PageSetTableView_Past255_KeepsTheGroup0Filter(300));
        Observer.Expect('300', '230|grp=0 count=2 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2..3)) ids=23 g0=[Int: 2..3];');
        Observer.Observe('2147483647', Do_PageSetTableView_Past255_KeepsTheGroup0Filter(2147483647));
        Observer.Expect('2147483647', '230|grp=0 count=2 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2..3)) ids=23 g0=[Int: 2..3];');
        Observer.Observe('255', Do_PageSetTableView_Past255_KeepsTheGroup0Filter(255));
        Observer.Expect('255', '20|grp=0 count=1 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2..3)) ids=2 g0=[Int: 2..3];');
        Observer.Verify();
    end;

    [Test]
    procedure PageRunWithRecord_Past255_ShowsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_PageRunWithRecord_Past255_ShowsEveryRow(256));
        Observer.Expect('256', '1230');
        Observer.Observe('300', Do_PageRunWithRecord_Past255_ShowsEveryRow(300));
        Observer.Expect('300', '1230');
        Observer.Observe('2147483647', Do_PageRunWithRecord_Past255_ShowsEveryRow(2147483647));
        Observer.Expect('2147483647', '1230');
        Observer.Observe('255', Do_PageRunWithRecord_Past255_ShowsEveryRow(255));
        Observer.Expect('255', '20');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_Past255_ShowsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_OnOpenPage_Past255_ShowsEveryRow(256));
        Observer.Expect('256', '123|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('300', Do_OnOpenPage_Past255_ShowsEveryRow(300));
        Observer.Expect('300', '123|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('2147483647', Do_OnOpenPage_Past255_ShowsEveryRow(2147483647));
        Observer.Expect('2147483647', '123|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('255', Do_OnOpenPage_Past255_ShowsEveryRow(255));
        Observer.Expect('255', '2|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_StaysPast255_ShowsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_OnOpenPage_StaysPast255_ShowsEveryRow(256));
        Observer.Expect('256', '123|grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('300', Do_OnOpenPage_StaysPast255_ShowsEveryRow(300));
        Observer.Expect('300', '123|grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('2147483647', Do_OnOpenPage_StaysPast255_ShowsEveryRow(2147483647));
        Observer.Expect('2147483647', '123|grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('255', Do_OnOpenPage_StaysPast255_ShowsEveryRow(255));
        Observer.Expect('255', '2|grp=high count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure PageAction_Past255_ShowsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_PageAction_Past255_ShowsEveryRow(256));
        Observer.Expect('256', '123|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('300', Do_PageAction_Past255_ShowsEveryRow(300));
        Observer.Expect('300', '123|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('2147483647', Do_PageAction_Past255_ShowsEveryRow(2147483647));
        Observer.Expect('2147483647', '123|grp=0 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('255', Do_PageAction_Past255_ShowsEveryRow(255));
        Observer.Expect('255', '2|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_Past255_EndsInGroup0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_SetSelectionFilter_Past255_EndsInGroup0(256));
        Observer.Expect('256', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('300', Do_SetSelectionFilter_Past255_EndsInGroup0(300));
        Observer.Expect('300', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('2147483647', Do_SetSelectionFilter_Past255_EndsInGroup0(2147483647));
        Observer.Expect('2147483647', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_Group255_EndsInGroup0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('255', Do_SetSelectionFilter_Group255_EndsInGroup0(255));
        Observer.Expect('255', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Verify();
    end;

    [Test]
    procedure ReportSetTableView_Past255_ReadsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_ReportSetTableView_Past255_ReadsEveryRow(256));
        Observer.Expect('256', '1;2;3;filters=;');
        Observer.Observe('300', Do_ReportSetTableView_Past255_ReadsEveryRow(300));
        Observer.Expect('300', '1;2;3;filters=;');
        Observer.Observe('2147483647', Do_ReportSetTableView_Past255_ReadsEveryRow(2147483647));
        Observer.Expect('2147483647', '1;2;3;filters=;');
        Observer.Observe('255', Do_ReportSetTableView_Past255_ReadsEveryRow(255));
        Observer.Expect('255', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure ReportRunWithRecord_Past255_ReadsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_ReportRunWithRecord_Past255_ReadsEveryRow(256));
        Observer.Expect('256', '1;2;3;filters=;');
        Observer.Observe('300', Do_ReportRunWithRecord_Past255_ReadsEveryRow(300));
        Observer.Expect('300', '1;2;3;filters=;');
        Observer.Observe('2147483647', Do_ReportRunWithRecord_Past255_ReadsEveryRow(2147483647));
        Observer.Expect('2147483647', '1;2;3;filters=;');
        Observer.Observe('255', Do_ReportRunWithRecord_Past255_ReadsEveryRow(255));
        Observer.Expect('255', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure OnPreDataItem_Past255_ReadsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_OnPreDataItem_Past255_ReadsEveryRow(256));
        Observer.Expect('256', '1;2;3;filters=;');
        Observer.Observe('300', Do_OnPreDataItem_Past255_ReadsEveryRow(300));
        Observer.Expect('300', '1;2;3;filters=;');
        Observer.Observe('2147483647', Do_OnPreDataItem_Past255_ReadsEveryRow(2147483647));
        Observer.Expect('2147483647', '1;2;3;filters=;');
        Observer.Observe('255', Do_OnPreDataItem_Past255_ReadsEveryRow(255));
        Observer.Expect('255', '2;filters=;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortSetTableView_Past255_ExportsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_XmlPortSetTableView_Past255_ExportsEveryRow(256));
        Observer.Expect('256', '1;2;3;filters=;');
        Observer.Observe('300', Do_XmlPortSetTableView_Past255_ExportsEveryRow(300));
        Observer.Expect('300', '1;2;3;filters=;');
        Observer.Observe('2147483647', Do_XmlPortSetTableView_Past255_ExportsEveryRow(2147483647));
        Observer.Expect('2147483647', '1;2;3;filters=;');
        Observer.Observe('255', Do_XmlPortSetTableView_Past255_ExportsEveryRow(255));
        Observer.Expect('255', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortExportWithRecord_Past255_ExportsEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_XmlPortExportWithRecord_Past255_ExportsEveryRow(256));
        Observer.Expect('256', '1;2;3;filters=;');
        Observer.Observe('300', Do_XmlPortExportWithRecord_Past255_ExportsEveryRow(300));
        Observer.Expect('300', '1;2;3;filters=;');
        Observer.Observe('2147483647', Do_XmlPortExportWithRecord_Past255_ExportsEveryRow(2147483647));
        Observer.Expect('2147483647', '1;2;3;filters=;');
        Observer.Observe('255', Do_XmlPortExportWithRecord_Past255_ExportsEveryRow(255));
        Observer.Expect('255', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRunWithRecord_Past255_SeesEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_CodeunitRunWithRecord_Past255_SeesEveryRow(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('300', Do_CodeunitRunWithRecord_Past255_SeesEveryRow(300));
        Observer.Expect('300', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('2147483647', Do_CodeunitRunWithRecord_Past255_SeesEveryRow(2147483647));
        Observer.Expect('2147483647', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('255', Do_CodeunitRunWithRecord_Past255_SeesEveryRow(255));
        Observer.Expect('255', 'grp=high count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure FilterPageBuilderAddRecord_Past255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_FilterPageBuilderAddRecord_Past255_HoldsNoFilter(256));
        Observer.Expect('256', 'VERSION(1) SORTING(Field1)');
        Observer.Observe('300', Do_FilterPageBuilderAddRecord_Past255_HoldsNoFilter(300));
        Observer.Expect('300', 'VERSION(1) SORTING(Field1)');
        Observer.Observe('2147483647', Do_FilterPageBuilderAddRecord_Past255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'VERSION(1) SORTING(Field1)');
        Observer.Observe('255', Do_FilterPageBuilderAddRecord_Past255_HoldsNoFilter(255));
        Observer.Expect('255', 'VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure FilterPageBuilderAddField_RecordPast255_HoldsNoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('256', Do_FilterPageBuilderAddField_RecordPast255_HoldsNoFilter(256));
        Observer.Expect('256', 'VERSION(1) SORTING(Field1)');
        Observer.Observe('300', Do_FilterPageBuilderAddField_RecordPast255_HoldsNoFilter(300));
        Observer.Expect('300', 'VERSION(1) SORTING(Field1)');
        Observer.Observe('2147483647', Do_FilterPageBuilderAddField_RecordPast255_HoldsNoFilter(2147483647));
        Observer.Expect('2147483647', 'VERSION(1) SORTING(Field1)');
        Observer.Observe('255', Do_FilterPageBuilderAddField_RecordPast255_HoldsNoFilter(255));
        Observer.Expect('255', 'VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(-300));
        Observer.Expect('m300', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('m2', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(-2));
        Observer.Expect('m2', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('m1', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(-1));
        Observer.Expect('m1', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('2', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(2));
        Observer.Expect('2', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('7', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(7));
        Observer.Expect('7', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('10', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(10));
        Observer.Expect('10', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('254', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(254));
        Observer.Expect('254', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('255', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(255));
        Observer.Expect('255', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('256', Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(256));
        Observer.Expect('256', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Verify();
    end;

    [Test]
    procedure PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(-300));
        Observer.Expect('m300', 'grp=-300 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('m2', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(-2));
        Observer.Expect('m2', 'grp=-2 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('m1', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(-1));
        Observer.Expect('m1', 'grp=-1 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('1', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(1));
        Observer.Expect('1', 'grp=1 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('2', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(2));
        Observer.Expect('2', 'grp=2 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('7', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(7));
        Observer.Expect('7', 'grp=7 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('10', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(10));
        Observer.Expect('10', 'grp=10 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('254', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(254));
        Observer.Expect('254', 'grp=254 count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('255', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(255));
        Observer.Expect('255', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Observe('256', Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(256));
        Observer.Expect('256', 'grp=high count=3 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=123 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_EveryGroup_EndsInGroup0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m300', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(-300));
        Observer.Expect('m300', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('m2', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(-2));
        Observer.Expect('m2', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('m1', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(-1));
        Observer.Expect('m1', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('2', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(2));
        Observer.Expect('2', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('7', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(7));
        Observer.Expect('7', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('10', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(10));
        Observer.Expect('10', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('254', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(254));
        Observer.Expect('254', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('255', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(255));
        Observer.Expect('255', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Observe('256', Do_SetSelectionFilter_EveryGroup_EndsInGroup0(256));
        Observer.Expect('256', 'grp=0 count=1 empty=false has=true filters=[PK: 2] view=VERSION(1) SORTING(Field1) WHERE(Field1=1(2)) ids=2 g0=[PK: 2];');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetTableView_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_PageSetTableView_Past255_ShowsEveryRow(-2));
        Observer.Expect('m2', '20|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Observe('m300', Do_PageSetTableView_Past255_ShowsEveryRow(-300));
        Observer.Expect('m300', '20|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetTableView_NegativeGroup_AppliesWithTheGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_PageSetTableView_Past255_KeepsTheGroup0Filter(-2));
        Observer.Expect('m2', '20|grp=0 count=1 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2..3)) ids=2 g0=[Int: 2..3];');
        Observer.Observe('m300', Do_PageSetTableView_Past255_KeepsTheGroup0Filter(-300));
        Observer.Expect('m300', '20|grp=0 count=1 empty=false has=true filters=[Int: 2..3] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2..3)) ids=2 g0=[Int: 2..3];');
        Observer.Verify();
    end;

    [Test]
    procedure PageRunWithRecord_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_PageRunWithRecord_Past255_ShowsEveryRow(-2));
        Observer.Expect('m2', '20');
        Observer.Observe('m300', Do_PageRunWithRecord_Past255_ShowsEveryRow(-300));
        Observer.Expect('m300', '20');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_OnOpenPage_Past255_ShowsEveryRow(-2));
        Observer.Expect('m2', '2|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Observe('m300', Do_OnOpenPage_Past255_ShowsEveryRow(-300));
        Observer.Expect('m300', '2|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_Stays_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_OnOpenPage_StaysPast255_ShowsEveryRow(-2));
        Observer.Expect('m2', '2|grp=-2 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[];');
        Observer.Observe('m300', Do_OnOpenPage_StaysPast255_ShowsEveryRow(-300));
        Observer.Expect('m300', '2|grp=-300 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure PageAction_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_PageAction_Past255_ShowsEveryRow(-2));
        Observer.Expect('m2', '2|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Observe('m300', Do_PageAction_Past255_ShowsEveryRow(-300));
        Observer.Expect('m300', '2|grp=0 count=1 empty=false has=false filters=[] view=VERSION(1) SORTING(Field1) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure ReportSetTableView_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_ReportSetTableView_Past255_ReadsEveryRow(-2));
        Observer.Expect('m2', '2;filters=Int: 2;');
        Observer.Observe('m300', Do_ReportSetTableView_Past255_ReadsEveryRow(-300));
        Observer.Expect('m300', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure ReportRunWithRecord_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_ReportRunWithRecord_Past255_ReadsEveryRow(-2));
        Observer.Expect('m2', '2;filters=Int: 2;');
        Observer.Observe('m300', Do_ReportRunWithRecord_Past255_ReadsEveryRow(-300));
        Observer.Expect('m300', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure OnPreDataItem_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_OnPreDataItem_Past255_ReadsEveryRow(-2));
        Observer.Expect('m2', '2;filters=;');
        Observer.Observe('m300', Do_OnPreDataItem_Past255_ReadsEveryRow(-300));
        Observer.Expect('m300', '2;filters=;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortSetTableView_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_XmlPortSetTableView_Past255_ExportsEveryRow(-2));
        Observer.Expect('m2', '2;filters=Int: 2;');
        Observer.Observe('m300', Do_XmlPortSetTableView_Past255_ExportsEveryRow(-300));
        Observer.Expect('m300', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortExportWithRecord_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_XmlPortExportWithRecord_Past255_ExportsEveryRow(-2));
        Observer.Expect('m2', '2;filters=Int: 2;');
        Observer.Observe('m300', Do_XmlPortExportWithRecord_Past255_ExportsEveryRow(-300));
        Observer.Expect('m300', '2;filters=Int: 2;');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRunWithRecord_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_CodeunitRunWithRecord_Past255_SeesEveryRow(-2));
        Observer.Expect('m2', 'grp=-2 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[];');
        Observer.Observe('m300', Do_CodeunitRunWithRecord_Past255_SeesEveryRow(-300));
        Observer.Expect('m300', 'grp=-300 count=1 empty=false has=true filters=[Int: 2] view=VERSION(1) SORTING(Field1) WHERE(Field10=1(2)) ids=2 g0=[];');
        Observer.Verify();
    end;

    [Test]
    procedure FilterPageBuilderAddRecord_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FilterPageBuilderAddRecord_Past255_HoldsNoFilter(-2));
        Observer.Expect('m2', 'VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Observe('m300', Do_FilterPageBuilderAddRecord_Past255_HoldsNoFilter(-300));
        Observer.Expect('m300', 'VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    [Test]
    procedure FilterPageBuilderAddField_NegativeGroup_Filters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('m2', Do_FilterPageBuilderAddField_RecordPast255_HoldsNoFilter(-2));
        Observer.Expect('m2', 'VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Observe('m300', Do_FilterPageBuilderAddField_RecordPast255_HoldsNoFilter(-300));
        Observer.Expect('m300', 'VERSION(1) SORTING(Field1) WHERE(Field10=1(2))');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Lib.Clean();
    end;

    local procedure Do_PageSetTableView_Past255_ShowsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        P: Page "REC FGO List";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        P.SetTableView(R2);
        TP.Trap();
        P.Run();
        if TP.First() then
            repeat
                V += TP.PK.Value();
            until not TP.Next();
        TP.Info.Invoke();
        TP.Close();
        V += '|' + Log.Got();
    end;

    local procedure Do_PageSetTableView_Past255_KeepsTheGroup0Filter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        P: Page "REC FGO List";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.SetRange(Int, 2, 3);
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        P.SetTableView(R2);
        TP.Trap();
        P.Run();
        if TP.First() then
            repeat
                V += TP.PK.Value();
            until not TP.Next();
        TP.Info.Invoke();
        TP.Close();
        V += '|' + Log.Got();
    end;

    local procedure Do_PageRunWithRecord_Past255_ShowsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        TP.Trap();
        Page.Run(Page::"REC FGO List", R2);
        if TP.First() then
            repeat
                V += TP.PK.Value();
            until not TP.Next();
        TP.Close();
    end;

    local procedure Do_OnOpenPage_Past255_ShowsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, 'open');
        TP.OpenView();
        if TP.First() then
            repeat
                V += TP.PK.Value();
            until not TP.Next();
        TP.Info.Invoke();
        TP.Close();
        V += '|' + Log.Got();
    end;

    local procedure Do_OnOpenPage_StaysPast255_ShowsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, 'openkeep');
        TP.OpenView();
        if TP.First() then
            repeat
                V += TP.PK.Value();
            until not TP.Next();
        TP.Info.Invoke();
        TP.Close();
        V += '|' + Log.Got();
    end;

    local procedure Do_PageAction_Past255_ShowsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, '');
        TP.OpenView();
        TP.SetIt.Invoke();
        if TP.First() then
            repeat
                V += TP.PK.Value();
            until not TP.Next();
        TP.Info.Invoke();
        TP.Close();
        V += '|' + Log.Got();
    end;

    local procedure Do_SetSelectionFilter_Past255_EndsInGroup0(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, '');
        TP.OpenView();
        TP.GoToKey(2);
        TP.Selection.Invoke();
        TP.Close();
        V := Log.Got();
    end;

    local procedure Do_SetSelectionFilter_Group255_EndsInGroup0(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, '');
        TP.OpenView();
        TP.GoToKey(2);
        TP.Selection.Invoke();
        TP.Close();
        V := Log.Got();
    end;

    local procedure Do_ReportSetTableView_Past255_ReadsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        Rep: Report "REC FGO Rep";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        Rep.SetTableView(R2);
        Rep.Run();
        V := Log.Got();
    end;

    local procedure Do_ReportRunWithRecord_Past255_ReadsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        Rep: Report "REC FGO Rep";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        Report.Run(Report::"REC FGO Rep", false, false, R2);
        V := Log.Got();
    end;

    local procedure Do_OnPreDataItem_Past255_ReadsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        Rep: Report "REC FGO Rep";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, 'pre');
        Rep.Run();
        V := Log.Got();
    end;

    local procedure Do_XmlPortSetTableView_Past255_ExportsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        Port: XmlPort "REC FGO Port";
        TB: Codeunit "Temp Blob";
        OS: OutStream;
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        Port.SetTableView(R2);
        TB.CreateOutStream(OS);
        Port.SetDestination(OS);
        Port.Export();
        V := Log.Got();
    end;

    local procedure Do_XmlPortExportWithRecord_Past255_ExportsEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        Port: XmlPort "REC FGO Port";
        TB: Codeunit "Temp Blob";
        OS: OutStream;
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        TB.CreateOutStream(OS);
        Xmlport.Export(Xmlport::"REC FGO Port", OS, R2);
        V := Log.Got();
    end;

    local procedure Do_CodeunitRunWithRecord_Past255_SeesEveryRow(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        Codeunit.Run(Codeunit::"REC FGO Run", R2);
        V := Log.Got();
    end;

    local procedure Do_FilterPageBuilderAddRecord_Past255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        FPB: FilterPageBuilder;
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        R2.SetRange(Int, 2);
        FPB.AddRecord('x', R2);
        V := FPB.GetView('x', false);
    end;

    local procedure Do_FilterPageBuilderAddField_RecordPast255_HoldsNoFilter(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        FPB: FilterPageBuilder;
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        FPB.AddRecord('x', R2);
        FPB.AddField('x', R2.Int, '2');
        V := FPB.GetView('x', false);
    end;

    local procedure Do_SetSelectionFilter_EveryGroup_TargetWithFilters_EndsInGroup0(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, 'filters');
        TP.OpenView();
        TP.GoToKey(2);
        TP.Selection.Invoke();
        TP.Close();
        V := Log.Got();
    end;

    local procedure Do_PageRunWithRecord_EveryGroup_ThePageStandsInTheGroup(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        R2: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        R2.FilterGroup(G);
        TP.Trap();
        Page.Run(Page::"REC FGO List", R2);
        TP.Info.Invoke();
        TP.Close();
        V := Log.Got();
    end;

    local procedure Do_SetSelectionFilter_EveryGroup_EndsInGroup0(G: Integer) V: Text
    var
        R: Record "REC FGO Row";
        TP: TestPage "REC FGO List";
    begin
        Log.Start(G, '');
        Lib.Fill(R);
        Commit();
        Log.Start(G, '');
        TP.OpenView();
        TP.GoToKey(2);
        TP.Selection.Invoke();
        TP.Close();
        V := Log.Got();
    end;
}
