// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope
// Fixtures used: own objects: tables 87680..87681, codeunits 87682..87684, reports 87604..87610 and 87612..87613
// local object: a record that reached a RecordRef as a by-value copy and leaves it through SetTable is what is under test.
// The chain (AL Runner issue 12371): a report's data item record is handed by value to a local procedure of the report,
//   which hands it to a Variant parameter of a codeunit, which does RecordRef.GetTable on the Variant (what
//   "Data Type Management".GetRecordRef does for a record) and RecordRef.SetTable into its own local record.
//   Readings of the filled record: AreFieldsLoaded of a field no code names, the fields, GetFilters, FilterGroup,
//   MarkedOnly, Count, CurrentKey and Ascending. The cells differ in what the data item's record holds at the hand-off.
table 87680 "BVS Header"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Kind"; Integer) { }
        field(3; "Customer No."; Code[20]) { }
        field(4; "Note"; Text[30]) { }
        field(6; "Work"; Blob) { }
        field(7; "Day Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
        field(5; "Entries"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("BVRS Line" where("Header No." = field("No.")));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByKind; Kind, "No.") { }
    }
}

table 87681 "BVRS Line"
{
    fields
    {
        field(1; "Header No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
    }
    keys
    {
        key(PK; "Header No.", "Line No.") { Clustered = true; }
    }
}

codeunit 87685 "BVRS Log"
{
    SingleInstance = true;

    var
        Text: Text;
        View: Boolean;
        State: Text;

    procedure UseState(Value: Text)
    begin
        State := Value;
    end;

    procedure StateInUse(): Text
    begin
        exit(State);
    end;

    procedure WantView(Wanted: Boolean)
    begin
        View := Wanted;
    end;

    procedure ViewWanted(): Boolean
    begin
        exit(View);
    end;

    procedure Set(Value: Text)
    begin
        Text += Value;
    end;

    procedure Take() Result: Text
    begin
        Result := Text;
        Text := '';
    end;
}

codeunit 87683 "BVRS Reader"
{
    procedure Read(RecVariant: Variant)
    var
        Header: Record "BVS Header";
        Log: Codeunit "BVRS Log";
        RecRef: RecordRef;
        NoteLoaded: Boolean;
    begin
        RecRef.GetTable(RecVariant);
        RecRef.SetTable(Header);
        NoteLoaded := Header.AreFieldsLoaded(Note);
        Log.Set(StrSubstNo('loaded=%1 no=%2 cust=%3 ent=%4;', NoteLoaded, Header."No.", Header."Customer No.", Header.Entries));
        if not Log.ViewWanted() then
            exit;
        Log.Set(StrSubstNo(' f={%1} grp=%2 mo=%3', Header.GetFilters(), Header.FilterGroup(), Header.MarkedOnly()));
        Log.Set(StrSubstNo(' n=%1 key=%2 asc=%3;', Header.Count(), Header.CurrentKey(), Header.Ascending()));
    end;
}

report 87604 "BVS Plain"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            trigger OnAfterGetRecord()
            begin
                ByValue(Header);
            end;
        }
    }

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

report 87605 "BVS Nested View"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            DataItemTableView = sorting(Kind, "No.") where(Kind = filter(1 ..));

            trigger OnAfterGetRecord()
            begin
                Outer();
            end;
        }
    }

    local procedure Outer()
    begin
        ByValue(Header);
    end;

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

report 87606 "BVS Set Ascending"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            trigger OnPreDataItem()
            begin
                SetCurrentKey(Kind);
                SetAscending(Kind, false);
            end;

            trigger OnAfterGetRecord()
            begin
                ByValue(Header);
            end;
        }
    }

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

report 87607 "BVS Auto Calc"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            trigger OnPreDataItem()
            begin
                SetAutoCalcFields(Entries);
            end;

            trigger OnAfterGetRecord()
            begin
                ByValue(Header);
            end;
        }
    }

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

report 87608 "BVS Load Fields"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            trigger OnPreDataItem()
            begin
                SetLoadFields("Customer No.");
            end;

            trigger OnAfterGetRecord()
            begin
                ByValue(Header);
            end;
        }
    }

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

report 87609 "BVS Group Three"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            trigger OnPreDataItem()
            begin
                FilterGroup(3);
                SetRange(Kind, 1);
                FilterGroup(0);
            end;

            trigger OnAfterGetRecord()
            begin
                ByValue(Header);
            end;
        }
    }

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

report 87610 "BVS Marks"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            trigger OnPreDataItem()
            begin
                Get('A');
                Mark(true);
                MarkedOnly(true);
                SetAscending("No.", false);
            end;

            trigger OnAfterGetRecord()
            begin
                ByValue(Header);
            end;
        }
    }

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

report 87612 "BVS Saved Document"
{
    dataset
    {
        dataitem(Header; "BVS Header")
        {
            CalcFields = Work;
            DataItemTableView = sorting("No.") where(Kind = const(1));

            column(No; "No.") { }

            trigger OnAfterGetRecord()
            begin
                CurrReport.Language(1033);
                CurrReport.FormatRegion('en-US');
                ByValue(Header);
            end;
        }
    }

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Header: Record "BVS Header";
        Log: Codeunit "BVRS Log";
        RecRef: RecordRef;
    begin
        Log.Set(StrSubstNo('p f={%1} grp=%2 mo=%3', Rec.GetFilters(), Rec.FilterGroup(), Rec.MarkedOnly()));
        Log.Set(StrSubstNo(' n=%1 key=%2 asc=%3;', Rec.Count(), Rec.CurrentKey(), Rec.Ascending()));
        RecRef.GetTable(Rec);
        RecRef.SetTable(Header);
        Log.Set(StrSubstNo('s no=%1 f={%2} grp=%3 mo=%4', Header."No.", Header.GetFilters(), Header.FilterGroup(), Header.MarkedOnly()));
        Log.Set(StrSubstNo(' n=%1 key=%2 asc=%3;', Header.Count(), Header.CurrentKey(), Header.Ascending()));
    end;
}

// The further states a report's record can hold when the report hands it by value to its own procedure: the data item's
// record, or a local record of the report (the states named local-...). BVRS Log names the state.
report 87613 "BVS State"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Header; "BVS Header")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "BVRS Log";
            begin
                if not (Log.StateInUse() in ['local-all', 'local-loadpending']) then
                    Apply(Header, Log.StateInUse());
                if Log.StateInUse() = 'autocalc-loadfields' then begin
                    SetLoadFields("Customer No.");
                    SetAutoCalcFields(Entries);
                end;
            end;

            trigger OnAfterGetRecord()
            var
                Other: Record "BVS Header";
                Log: Codeunit "BVRS Log";
            begin
                case Log.StateInUse() of
                    'local-all':
                        begin
                            Apply(Other, 'all');
                            Other.FindFirst();
                            ByValue(Other);
                        end;
                    'local-loadpending':
                        begin
                            Other.SetLoadFields("Customer No.");
                            ByValue(Other);
                        end;
                    'loadpending':
                        begin
                            SetLoadFields("Customer No.");
                            ByValue(Header);
                        end;
                    'group2stand':
                        begin
                            FilterGroup(2);
                            ByValue(Header);
                            FilterGroup(0);
                        end;
                    else
                        ByValue(Header);
                end;
            end;
        }
    }

    local procedure Apply(var Target: Record "BVS Header"; Which: Text)
    begin
        if Which in ['marks', 'all'] then begin
            Target.Get('A');
            Target.Mark(true);
        end;
        if Which in ['adhoc', 'all'] then
            Target.SetCurrentKey("Customer No.");
        if Which = 'all' then
            Target.SetAscending("Customer No.", false);
        if Which in ['group-1', 'all'] then begin
            Target.FilterGroup(-1);
            Target.SetRange(Kind, 1);
            Target.SetRange("Customer No.", 'C1');
            Target.FilterGroup(0);
        end;
        if Which in ['group4', 'all'] then begin
            Target.FilterGroup(4);
            Target.SetRange(Kind, 1);
            Target.FilterGroup(0);
        end;
        if Which = 'group2stand' then begin
            Target.FilterGroup(2);
            Target.SetRange(Kind, 1);
            Target.FilterGroup(0);
        end;
        if Which in ['flowfilter', 'all'] then
            Target.SetRange("Day Filter", DMY2Date(1, 1, 2026));
        if Which in ['flowfield', 'all'] then
            Target.SetRange(Entries, 2);
        if Which in ['ascendingfalse', 'isolation'] then
            Target.SetRange(Kind, 1);
        if Which in ['ascendingfalse', 'all'] then
            Target.Ascending(false);
        if Which in ['isolation', 'all'] then
            Target.ReadIsolation := IsolationLevel::UpdLock;
    end;

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;
}

codeunit 87684 "BVRS Tests"
{
    Subtype = Test;

    // Started by Report.SaveAs with a RecordRef that holds SetRecFilter, the data item filtering in its DataItemTableView:
    // the by-value parameter (p) and the record SetTable fills from it (s).
    [Test]
    procedure View_SaveAsRecordRefDataItemView()
    var
        Header: Record "BVS Header";
        Target: Record "BVS Header" temporary;
        RecRef: RecordRef;
        OutStr: OutStream;
    begin
        Seed();
        Header.Get('A');
        Header.SetRecFilter();
        RecRef.GetTable(Header);
        Target.Work.CreateOutStream(OutStr);
        Report.SaveAs(Report::"BVS Saved Document", '', ReportFormat::Xml, OutStr, RecRef);
        Expect('p f={} grp=0 mo=No n=2 key=No. asc=Yes;s no=A f={} grp=0 mo=No n=2 key=No. asc=Yes;');
    end;

    local procedure Seed()
    var
        Header: Record "BVS Header";
        Line: Record "BVRS Line";
        Log: Codeunit "BVRS Log";
    begin
        Header.DeleteAll();
        Line.DeleteAll();
        Header.Init();
        Header."No." := 'A';
        Header.Kind := 1;
        Header."Customer No." := 'C1';
        Header.Insert();
        Header."No." := 'B';
        Header.Kind := 2;
        Header."Customer No." := 'C2';
        Header.Insert();
        Line."Header No." := 'A';
        Line."Line No." := 1;
        Line.Insert();
        Line."Line No." := 2;
        Line.Insert();
        Log.Take();
    end;

    local procedure Expect(Expected: Text)
    var
        Log: Codeunit "BVRS Log";
        Got: Text;
    begin
        Got := Log.Take();
        if Got <> Expected then
            Error('Expected <%1>, got <%2>', Expected, Got);
    end;

    local procedure RunReport(ReportId: Integer)
    var
        Header: Record "BVS Header";
    begin
        Seed();
        Header.SetRange("No.", 'A');
        Report.RunModal(ReportId, false, false, Header);
    end;

    [Test]
    procedure DataItem_Plain()
    begin
        RunReport(Report::"BVS Plain");
        Expect('loaded=Yes no=A cust=C1 ent=0;');
    end;

    [Test]
    procedure DataItem_NestedView()
    begin
        RunReport(Report::"BVS Nested View");
        Expect('loaded=Yes no=A cust=C1 ent=0;');
    end;

    [Test]
    procedure DataItem_SetAscending()
    begin
        RunReport(Report::"BVS Set Ascending");
        Expect('loaded=Yes no=A cust=C1 ent=0;');
    end;

    [Test]
    procedure DataItem_SetAutoCalcFields()
    begin
        RunReport(Report::"BVS Auto Calc");
        Expect('loaded=Yes no=A cust=C1 ent=2;');
    end;

    [Test]
    procedure DataItem_SetLoadFields()
    begin
        RunReport(Report::"BVS Load Fields");
        Expect('loaded=No no=A cust=C1 ent=0;');
    end;

    [Test]
    procedure DataItem_FilterGroupThree()
    begin
        RunReport(Report::"BVS Group Three");
        Expect('loaded=Yes no=A cust=C1 ent=0;');
    end;

    [Test]
    procedure DataItem_MarkedOnly()
    begin
        RunReport(Report::"BVS Marks");
        Expect('loaded=Yes no=A cust=C1 ent=0;');
    end;

    [Test]
    procedure CodeunitProcedure_SetAscending()
    var
        Header: Record "BVS Header";
    begin
        Seed();
        Header.SetCurrentKey(Kind);
        Header.SetAscending(Kind, false);
        Header.SetRange("No.", 'A');
        Header.FindFirst();
        ByValue(Header);
        Expect('loaded=Yes no=A cust=C1 ent=0;');
    end;

    local procedure RunView(ReportId: Integer; Loaded: Text; Entries: Integer)
    var
        Header: Record "BVS Header";
        Log: Codeunit "BVRS Log";
    begin
        Seed();
        Header.SetRange("No.", 'A');
        Log.WantView(true);
        Report.RunModal(ReportId, false, false, Header);
        Log.WantView(false);
        Expect(StrSubstNo('loaded=%1 no=A cust=C1 ent=%2; f={} grp=0 mo=No n=2 key=No. asc=Yes;', Loaded, Entries));
    end;

    [Test]
    procedure View_Plain()
    begin
        RunView(Report::"BVS Plain", 'Yes', 0);
    end;

    [Test]
    procedure View_NestedView()
    begin
        RunView(Report::"BVS Nested View", 'Yes', 0);
    end;

    [Test]
    procedure View_SetAscending()
    begin
        RunView(Report::"BVS Set Ascending", 'Yes', 0);
    end;

    [Test]
    procedure View_SetAutoCalcFields()
    begin
        RunView(Report::"BVS Auto Calc", 'Yes', 2);
    end;

    [Test]
    procedure View_SetLoadFields()
    begin
        RunView(Report::"BVS Load Fields", 'No', 0);
    end;

    [Test]
    procedure View_FilterGroupThree()
    begin
        RunView(Report::"BVS Group Three", 'Yes', 0);
    end;

    [Test]
    procedure View_MarkedOnly()
    begin
        RunView(Report::"BVS Marks", 'Yes', 0);
    end;

    local procedure ByValue(Rec: Record "BVS Header")
    var
        Reader: Codeunit "BVRS Reader";
    begin
        Reader.Read(Rec);
    end;

    local procedure RunState(Which: Text; Found: Text)
    var
        Header: Record "BVS Header";
        Log: Codeunit "BVRS Log";
    begin
        Seed();
        Header.SetRange("No.", 'A');
        Log.WantView(true);
        Log.UseState(Which);
        Report.RunModal(Report::"BVS State", false, false, Header);
        Log.UseState('');
        Log.WantView(false);
        Expect(Found + ' ent=0; f={} grp=0 mo=No n=2 key=No. asc=Yes;');
    end;

    [Test]
    procedure State_FilterGroupMinusOne()
    begin
        RunState('group-1', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_FilterGroupFour()
    begin
        RunState('group4', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_CallerStandsInGroupTwo()
    begin
        RunState('group2stand', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_FlowFilter()
    begin
        RunState('flowfilter', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_FlowFieldFilter()
    begin
        RunState('flowfield', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_AdHocKey()
    begin
        RunState('adhoc', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_AscendingFalse()
    begin
        RunState('ascendingfalse', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_ReadIsolation()
    begin
        RunState('isolation', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_Marks()
    begin
        RunState('marks', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_LoadFieldsAfterTheRead()
    begin
        RunState('loadpending', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_AllAtOnce()
    begin
        RunState('all', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_LocalRecordAllAtOnce()
    begin
        RunState('local-all', 'loaded=Yes no=A cust=C1');
    end;

    [Test]
    procedure State_LocalRecordLoadFieldsNoRead()
    begin
        RunState('local-loadpending', 'loaded=No no= cust=');
    end;

    [Test]
    procedure State_AutoCalcAndLoadFields()
    var
        Header: Record "BVS Header";
        Log: Codeunit "BVRS Log";
    begin
        Seed();
        Header.SetRange("No.", 'A');
        Log.WantView(true);
        Log.UseState('autocalc-loadfields');
        Report.RunModal(Report::"BVS State", false, false, Header);
        Log.UseState('');
        Log.WantView(false);
        Expect('loaded=No no=A cust=C1 ent=2; f={} grp=0 mo=No n=2 key=No. asc=Yes;');
    end;
}
