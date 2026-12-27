// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 74385..74391 (BVR Row, BVR Log, BVR Reader, BVR Report, BVR Report View,
//   BVR Tests, BVR Report Dataset)
// local object: objects of the cells of ByValueReportCaller.al (al-runner issue 10586): the same matrix as the cells with a codeunit,
//   test or page caller (ByValueHandOnTableProcedure.al, ByValueHandOnView.al), with a report as the caller.
// Probe (al-runner issue 10586, runner pull request 10505): the OnValidate of the field Code of BVR Row hands Rec on by value to a procedure
//   of its own table (Take(R: Record; Tag: Text)) and then reads its own Rec. BVR Report holds a data item Row and the code that starts
//   the Validate, chosen by Setup(Caller, Shape): the report's own procedures ValidateLocal and ValidateGlobal (a local and a global
//   record, shaped by ApplyShape), the triggers OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem and OnPostReport (each
//   calling ValidateLocal or ValidateGlobal), and Row, the data item's own record. BVR Report View has a DataItemTableView on the data
//   item; BVR Report Dataset has a dataset column, so that Report.SaveAs can render it. Take and Describe record what they see in
//   BVR Log (SingleInstance, used by the test codeunits BVR Tests, BVX Item Tests and BVX Request Tests).
// singleinstance-shared-on-purpose: BVR Log only collects one test's observations; every test starts with Log.Reset() in Seed.
table 74385 "BVR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
        field(6; Code; Code[10])
        {
            trigger OnValidate()
            var
                Reader: Codeunit "BVR Reader";
            begin
                Take(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    procedure Take(R: Record "BVR Row"; Tag: Text)
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record(Tag, R);
        Reader.Finds(R);
    end;
}

codeunit 74386 "BVR Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];
        StaticCaller: Integer;
        StaticShape: Integer;

    procedure SetStatic(Caller: Integer; Shape: Integer)
    begin
        StaticCaller := Caller;
        StaticShape := Shape;
    end;

    procedure GetStatic(var Caller: Integer; var Shape: Integer)
    begin
        Caller := StaticCaller;
        Shape := StaticShape;
    end;

    procedure Put(Slot: Text; Value: Text)
    var
        Old: Text;
    begin
        if Entries.Get(Slot, Old) then
            Entries.Set(Slot, Old + ' | ' + Value)
        else
            Entries.Add(Slot, Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not raised)');
        Entries.Remove(Slot);
        exit(Value);
    end;

    procedure Reset()
    begin
        Clear(Entries);
        StaticCaller := 0;
        StaticShape := 0;
    end;
}

codeunit 74387 "BVR Reader"
{
    procedure Describe(var R: Record "BVR Row"): Text
    var
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result := 'loaded=' + Format(R.AreFieldsLoaded(Name), 0, 9) + '/' + Format(R.AreFieldsLoaded(Amount), 0, 9);
        if R.IsTemporary() then
            Result += ' temporary';
        Result += ' filters={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' group=' + Format(Group) + ' count=' + Format(R.Count()) + ' key=' + R.CurrentKey();
        if not R.Ascending() then
            Result += ' descending';
        if WasMarkedOnly then
            Result += ' markedonly';
        Result += ' id=' + Format(R.Id) + ' code=' + R.Code;
        exit(Result);
    end;

    procedure Compact(var R: Record "BVR Row"): Text
    begin
        exit('gs={' + Groups(R) + '} n=' + Format(R.Count()));
    end;

    local procedure Groups(var R: Record "BVR Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if (R.GetFilters() <> '') and (R.GetFilters() <> 'Marked: Yes') then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVR Row")
    var
        Log: Codeunit "BVR Log";
    begin
        Log.Put(Slot, Describe(R));
    end;

    procedure Finds(R: Record "BVR Row")
    var
        Log: Codeunit "BVR Log";
        Result: Text;
        N: Integer;
    begin
        if R.FindFirst() then
            Result := 'first=' + Format(R.Id)
        else
            Result := 'first=none';
        if R.FindLast() then
            Result += ' last=' + Format(R.Id)
        else
            Result += ' last=none';
        if R.FindSet() then
            repeat
                N += 1;
            until R.Next() = 0;
        Result += ' set=' + Format(N);
        Log.Put('copy find', Result);
    end;
}

report 74388 "BVR Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "BVR Row")
        {
            
            
            trigger OnPreDataItem()
            begin
                case CallerKind of
                    4: ValidateLocal(ShapeNo);
                    11: ValidateRow();
                    13: ValidateGlobal(ShapeNo);
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                if Row.Id <> 3 then
                    exit;
                case CallerKind of
                    5: ValidateLocal(ShapeNo);
                    9: ValidateLocal(ShapeNo);
                    10: ValidateRow();
                    14: ValidateGlobal(ShapeNo);
                    16: ValidateRowInProc();
                    19: ValidateTemp(ShapeNo);
                    20: ValidateTempGlobal(ShapeNo);
                end;
            end;

            trigger OnPostDataItem()
            begin
                case CallerKind of
                    6: ValidateLocal(ShapeNo);
                    12: ValidateRow();
                end;
            end;
        }
    }

    requestpage
    {
        layout
        {
        }
    }

    var
        G: Record "BVR Row";
        TempG: Record "BVR Row" temporary;
        CallerKind: Integer;
        ShapeNo: Integer;

    trigger OnInitReport()
    var
        Log: Codeunit "BVR Log";
    begin
        if CallerKind = 0 then
            Log.GetStatic(CallerKind, ShapeNo);
    end;

    trigger OnPreReport()
    begin
        case CallerKind of
            17: ValidateTemp(ShapeNo);
            21: ValidateTempSubset(ShapeNo);
            18: ValidateTempGlobal(ShapeNo);
            3: ValidateLocal(ShapeNo);
            8: ValidateLocal(ShapeNo);
            15: ValidateGlobal(ShapeNo);
        end;
    end;

    trigger OnPostReport()
    begin
        case CallerKind of
            7: ValidateLocal(ShapeNo);
        end;
    end;

    procedure Setup(Caller: Integer; Shape: Integer)
    begin
        CallerKind := Caller;
        ShapeNo := Shape;
    end;

    procedure ValidateLocal(Shape: Integer)
    var
        R: Record "BVR Row";
        Reader: Codeunit "BVR Reader";
    begin
        R.Reset();
        ApplyShape(R, Shape);
        Reader.Record('caller before', R);
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;

    procedure ValidateGlobal(Shape: Integer)
    var
        Reader: Codeunit "BVR Reader";
    begin
        Clear(G);
        ApplyShape(G, Shape);
        Reader.Record('caller before', G);
        G.Validate(Code, 'X');
        Reader.Record('caller after', G);
    end;

    procedure ValidateTemp(Shape: Integer)
    var
        R: Record "BVR Row" temporary;
        Reader: Codeunit "BVR Reader";
    begin
        FillTemp(R);
        ApplyShape(R, Shape);
        Reader.Record('caller before', R);
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;

    procedure ValidateTempSubset(Shape: Integer)
    var
        R: Record "BVR Row" temporary;
        Reader: Codeunit "BVR Reader";
    begin
        FillTemp(R);
        R.SetRange(Id, 1, 2);
        R.DeleteAll();
        R.Reset();
        ApplyShape(R, Shape);
        Reader.Record('caller before', R);
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;

    procedure ValidateTempGlobal(Shape: Integer)
    var
        Reader: Codeunit "BVR Reader";
    begin
        FillTemp(TempG);
        ApplyShape(TempG, Shape);
        Reader.Record('caller before', TempG);
        TempG.Validate(Code, 'X');
        Reader.Record('caller after', TempG);
    end;

    local procedure FillTemp(var T: Record "BVR Row" temporary)
    var
        Real: Record "BVR Row";
    begin
        T.Reset();
        T.DeleteAll();
        Real.Reset();
        Real.FindSet();
        repeat
            T := Real;
            T.Insert();
        until Real.Next() = 0;
    end;

    procedure ValidateRowInProc()
    begin
        ValidateRow();
    end;

    local procedure ValidateRow()
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record('caller before', Row);
        Row.Validate(Code, 'X');
        Reader.Record('caller after', Row);
    end;

    local procedure ApplyShape(var R: Record "BVR Row"; Shape: Integer)
    begin
        case Shape of
            1:
                begin
                    R.Get(3);
                end;
            2:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            3:
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            4:
                begin
                    R.FilterGroup(2);
                    R.SetFilter(Name, '<>D');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            5:
                begin
                    R.FilterGroup(4);
                    R.SetFilter(Id, '<>5');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            6:
                begin
                    R.FilterGroup(-1);
                    R.SetFilter(Id, '3|4');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            7:
                begin
                    R.FilterGroup(3);
                    R.SetFilter(Id, '<>1');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            8:
                begin
                    R.FilterGroup(5);
                    R.SetFilter(Id, '<>1');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            9:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 5);
                    R.FilterGroup(2);
                    R.SetFilter(Name, '<>E');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            10:
                begin
                    R.SetCurrentKey(Name);
                    R.Get(3);
                end;
            11:
                begin
                    R.SetCurrentKey(Name);
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            12:
                begin
                    R.SetAscending(Id, false);
                    R.Get(3);
                end;
            13:
                begin
                    R.SetLoadFields(Name);
                    R.Get(3);
                end;
            14:
                begin
                    R.SetLoadFields(Name);
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            15:
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.Get(3);
                end;
            16:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FilterGroup(2);
                    R.Get(3);
                end;
            17:
                begin
                    R.Get(3);
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
            18:
                begin
                    R.Init();
                    R.Id := 3;
                    R.SetRange(Status, R.Status::Open);
                end;
            19:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.SetFilter(Id, '3..');
                    R.FindFirst();
                end;
            21:
                begin
                    R.SetLoadFields(Name);
                    R.FindFirst();
                end;
            22:
                begin
                    R.SetLoadFields(Name);
                    R.SetRange(Status, R.Status::Posted);
                    R.FindFirst();
                end;
            20:
                begin
                    R.FilterGroup(4);
                    R.SetFilter(Id, '<>5');
                    R.Get(3);
                end;
        end;
    end;
}

report 74389 "BVR Report View"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "BVR Row")
        {
            DataItemTableView = sorting(Name) where(Status = const(Open));
            
            trigger OnPreDataItem()
            begin
                case CallerKind of
                    4: ValidateLocal(ShapeNo);
                    11: ValidateRow();
                    13: ValidateGlobal(ShapeNo);
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                if Row.Id <> 3 then
                    exit;
                case CallerKind of
                    5: ValidateLocal(ShapeNo);
                    9: ValidateLocal(ShapeNo);
                    10: ValidateRow();
                    14: ValidateGlobal(ShapeNo);
                    16: ValidateRowInProc();
                end;
            end;

            trigger OnPostDataItem()
            begin
                case CallerKind of
                    6: ValidateLocal(ShapeNo);
                    12: ValidateRow();
                end;
            end;
        }
    }

    requestpage
    {
        layout
        {
        }
    }

    var
        G: Record "BVR Row";
        CallerKind: Integer;
        ShapeNo: Integer;

    trigger OnPreReport()
    begin
        case CallerKind of
            3: ValidateLocal(ShapeNo);
            8: ValidateLocal(ShapeNo);
            15: ValidateGlobal(ShapeNo);
        end;
    end;

    trigger OnPostReport()
    begin
        case CallerKind of
            7: ValidateLocal(ShapeNo);
        end;
    end;

    procedure Setup(Caller: Integer; Shape: Integer)
    begin
        CallerKind := Caller;
        ShapeNo := Shape;
    end;

    procedure ValidateLocal(Shape: Integer)
    var
        R: Record "BVR Row";
        Reader: Codeunit "BVR Reader";
    begin
        R.Reset();
        ApplyShape(R, Shape);
        Reader.Record('caller before', R);
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;

    procedure ValidateGlobal(Shape: Integer)
    var
        Reader: Codeunit "BVR Reader";
    begin
        Clear(G);
        ApplyShape(G, Shape);
        Reader.Record('caller before', G);
        G.Validate(Code, 'X');
        Reader.Record('caller after', G);
    end;

    procedure ValidateRowInProc()
    begin
        ValidateRow();
    end;

    local procedure ValidateRow()
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record('caller before', Row);
        Row.Validate(Code, 'X');
        Reader.Record('caller after', Row);
    end;

    local procedure ApplyShape(var R: Record "BVR Row"; Shape: Integer)
    begin
        case Shape of
            1:
                begin
                    R.Get(3);
                end;
            2:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            3:
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            4:
                begin
                    R.FilterGroup(2);
                    R.SetFilter(Name, '<>D');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            5:
                begin
                    R.FilterGroup(4);
                    R.SetFilter(Id, '<>5');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            6:
                begin
                    R.FilterGroup(-1);
                    R.SetFilter(Id, '3|4');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            7:
                begin
                    R.FilterGroup(3);
                    R.SetFilter(Id, '<>1');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            8:
                begin
                    R.FilterGroup(5);
                    R.SetFilter(Id, '<>1');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            9:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 5);
                    R.FilterGroup(2);
                    R.SetFilter(Name, '<>E');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            10:
                begin
                    R.SetCurrentKey(Name);
                    R.Get(3);
                end;
            11:
                begin
                    R.SetCurrentKey(Name);
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            12:
                begin
                    R.SetAscending(Id, false);
                    R.Get(3);
                end;
            13:
                begin
                    R.SetLoadFields(Name);
                    R.Get(3);
                end;
            14:
                begin
                    R.SetLoadFields(Name);
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            15:
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.Get(3);
                end;
            16:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FilterGroup(2);
                    R.Get(3);
                end;
            17:
                begin
                    R.Get(3);
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
            18:
                begin
                    R.Init();
                    R.Id := 3;
                    R.SetRange(Status, R.Status::Open);
                end;
            19:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.SetFilter(Id, '3..');
                    R.FindFirst();
                end;
            21:
                begin
                    R.SetLoadFields(Name);
                    R.FindFirst();
                end;
            22:
                begin
                    R.SetLoadFields(Name);
                    R.SetRange(Status, R.Status::Posted);
                    R.FindFirst();
                end;
            20:
                begin
                    R.FilterGroup(4);
                    R.SetFilter(Id, '<>5');
                    R.Get(3);
                end;
        end;
    end;
}

report 74391 "BVR Report Dataset"
{
    
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "BVR Row")
        {
            
            column(IdCol; Row.Id) { }
            trigger OnPreDataItem()
            begin
                case CallerKind of
                    4: ValidateLocal(ShapeNo);
                    11: ValidateRow();
                    13: ValidateGlobal(ShapeNo);
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                if Row.Id <> 3 then
                    exit;
                case CallerKind of
                    5: ValidateLocal(ShapeNo);
                    9: ValidateLocal(ShapeNo);
                    10: ValidateRow();
                    14: ValidateGlobal(ShapeNo);
                    16: ValidateRowInProc();
                end;
            end;

            trigger OnPostDataItem()
            begin
                case CallerKind of
                    6: ValidateLocal(ShapeNo);
                    12: ValidateRow();
                end;
            end;
        }
    }

    requestpage
    {
        layout
        {
        }
    }

    var
        G: Record "BVR Row";
        CallerKind: Integer;
        ShapeNo: Integer;

    trigger OnPreReport()
    begin
        case CallerKind of
            3: ValidateLocal(ShapeNo);
            8: ValidateLocal(ShapeNo);
            15: ValidateGlobal(ShapeNo);
        end;
    end;

    trigger OnPostReport()
    begin
        case CallerKind of
            7: ValidateLocal(ShapeNo);
        end;
    end;

    procedure Setup(Caller: Integer; Shape: Integer)
    begin
        CallerKind := Caller;
        ShapeNo := Shape;
    end;

    procedure ValidateLocal(Shape: Integer)
    var
        R: Record "BVR Row";
        Reader: Codeunit "BVR Reader";
    begin
        R.Reset();
        ApplyShape(R, Shape);
        Reader.Record('caller before', R);
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;

    procedure ValidateGlobal(Shape: Integer)
    var
        Reader: Codeunit "BVR Reader";
    begin
        Clear(G);
        ApplyShape(G, Shape);
        Reader.Record('caller before', G);
        G.Validate(Code, 'X');
        Reader.Record('caller after', G);
    end;

    procedure ValidateRowInProc()
    begin
        ValidateRow();
    end;

    local procedure ValidateRow()
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record('caller before', Row);
        Row.Validate(Code, 'X');
        Reader.Record('caller after', Row);
    end;

    local procedure ApplyShape(var R: Record "BVR Row"; Shape: Integer)
    begin
        case Shape of
            1:
                begin
                    R.Get(3);
                end;
            2:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            3:
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            4:
                begin
                    R.FilterGroup(2);
                    R.SetFilter(Name, '<>D');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            5:
                begin
                    R.FilterGroup(4);
                    R.SetFilter(Id, '<>5');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            6:
                begin
                    R.FilterGroup(-1);
                    R.SetFilter(Id, '3|4');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            7:
                begin
                    R.FilterGroup(3);
                    R.SetFilter(Id, '<>1');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            8:
                begin
                    R.FilterGroup(5);
                    R.SetFilter(Id, '<>1');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            9:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 5);
                    R.FilterGroup(2);
                    R.SetFilter(Name, '<>E');
                    R.FilterGroup(0);
                    R.Get(3);
                end;
            10:
                begin
                    R.SetCurrentKey(Name);
                    R.Get(3);
                end;
            11:
                begin
                    R.SetCurrentKey(Name);
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            12:
                begin
                    R.SetAscending(Id, false);
                    R.Get(3);
                end;
            13:
                begin
                    R.SetLoadFields(Name);
                    R.Get(3);
                end;
            14:
                begin
                    R.SetLoadFields(Name);
                    R.SetRange(Status, R.Status::Open);
                    R.Get(3);
                end;
            15:
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.Get(3);
                end;
            16:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FilterGroup(2);
                    R.Get(3);
                end;
            17:
                begin
                    R.Get(3);
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
            18:
                begin
                    R.Init();
                    R.Id := 3;
                    R.SetRange(Status, R.Status::Open);
                end;
            19:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.SetFilter(Id, '3..');
                    R.FindFirst();
                end;
            21:
                begin
                    R.SetLoadFields(Name);
                    R.FindFirst();
                end;
            22:
                begin
                    R.SetLoadFields(Name);
                    R.SetRange(Status, R.Status::Posted);
                    R.FindFirst();
                end;
            20:
                begin
                    R.FilterGroup(4);
                    R.SetFilter(Id, '<>5');
                    R.Get(3);
                end;
        end;
    end;
}

report 74392 "BVR Report Temp"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "BVR Row")
        {
            UseTemporary = true;

            trigger OnPreDataItem()
            begin
                if ShapeNo = 2 then
                    Row.SetRange(Status, Row.Status::Open);
            end;

            trigger OnAfterGetRecord()
            var
                Reader: Codeunit "BVR Reader";
            begin
                if Row.Id <> 3 then
                    exit;
                Reader.Record('caller before', Row);
                Row.Validate(Code, 'X');
                Reader.Record('caller after', Row);
            end;
        }
    }

    requestpage
    {
        layout
        {
        }
    }

    var
        ShapeNo: Integer;

    trigger OnPreReport()
    var
        Real: Record "BVR Row";
    begin
        Real.Reset();
        Real.FindSet();
        repeat
            if (ShapeNo <> 3) or (Real.Id >= 3) then begin
                Row := Real;
                Row.Insert();
            end;
        until Real.Next() = 0;
    end;

    procedure Setup(Shape: Integer)
    begin
        ShapeNo := Shape;
    end;
}

codeunit 74393 "BVR Caller"
{
    procedure CallLocal(var Rep: Report "BVR Report"; Shape: Integer)
    begin
        Rep.ValidateLocal(Shape);
    end;

    procedure CallGlobal(var Rep: Report "BVR Report"; Shape: Integer)
    begin
        Rep.ValidateGlobal(Shape);
    end;

    procedure CallOwnLocal(Shape: Integer)
    var
        Rep: Report "BVR Report";
    begin
        Rep.ValidateLocal(Shape);
    end;
}
