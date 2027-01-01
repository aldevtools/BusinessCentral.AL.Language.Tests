// Fixtures of codeunit 69151 "RRA AutoCalc Handoff Tests".

table 69145 "RRA Head"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Blob) { }
        field(4; Note2; Blob) { }
        field(5; Entries; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("RRA Child" where(Head = field("No.")));
        }
        field(6; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("RRA Child".Qty where(Head = field("No.")));
        }
    }
    keys
    {
        key(PK; "No.") { }
        key(K2; Name) { }
    }
}

table 69146 "RRA Child"
{
    fields
    {
        field(1; Head; Code[10]) { }
        field(2; LineNo; Integer) { }
        field(3; Qty; Integer) { }
    }
    keys
    {
        key(PK; Head, LineNo) { }
    }
}

codeunit 69147 "RRA Log"
{
    SingleInstance = true;

    var
        Value: Text;

    procedure Set(NewValue: Text)
    begin
        Value := NewValue;
    end;

    procedure Get(): Text
    begin
        exit(Value);
    end;
}

// Obs writes [No h=HasValue(Note)/HasValue(Note2) t=Note/Note2 e=Entries s=Total] without calculating.
// Walk writes the record as received, its filters and view, then the records FindFirst and Next read.
codeunit 69148 "RRA Export"
{
    procedure Obs(var Head: Record "RRA Head"): Text
    var
        InS: InStream;
        T1: Text;
        T2: Text;
        H1: Boolean;
        H2: Boolean;
    begin
        H1 := Head.Note.HasValue();
        H2 := Head.Note2.HasValue();
        Head.Note.CreateInStream(InS);
        InS.ReadText(T1);
        Head.Note2.CreateInStream(InS);
        InS.ReadText(T2);
        exit(StrSubstNo('[%1 h=%2/%3 t=%4/%5 e=%6 s=%7]', Head."No.", Format(H1, 0, 2), Format(H2, 0, 2), T1, T2, Head.Entries, Head.Total));
    end;

    procedure Walk(var Head: Record "RRA Head") Result: Text
    begin
        Result := Obs(Head);
        Result += 'F=' + Head.GetFilters() + ' V=' + Head.GetView(false);
        if Head.FindFirst() then;
        Result += ' first' + Obs(Head);
        if Head.Next() <> 0 then;
        Result += ' next' + Obs(Head);
    end;

    procedure OneHop(Head: Record "RRA Head"): Text
    begin
        exit(Walk(Head));
    end;

    procedure ThreeHops(Head: Record "RRA Head"): Text
    begin
        exit(Mid(Head));
    end;

    local procedure Mid(Head: Record "RRA Head"): Text
    begin
        exit(OneHop(Head));
    end;

    procedure VarSetTable(Source: Variant): Text
    var
        Head: Record "RRA Head";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Source);
        RecRef.SetTable(Head);
        exit(Walk(Head));
    end;

    procedure ThreeHopsVariant(Head: Record "RRA Head"): Text
    begin
        exit(MidVariant(Head));
    end;

    local procedure MidVariant(Head: Record "RRA Head"): Text
    begin
        exit(LastVariant(Head));
    end;

    local procedure LastVariant(Head: Record "RRA Head"): Text
    begin
        exit(VarSetTable(Head));
    end;

    procedure VarRecRef(Source: Variant): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Source);
        exit(WalkRef(RecRef));
    end;

    local procedure WalkRef(var RecRef: RecordRef) Result: Text
    begin
        Result := ObsRef(RecRef);
        Result += 'F=' + RecRef.GetFilters() + ' V=' + RecRef.GetView(false);
        if RecRef.FindFirst() then;
        Result += ' first' + ObsRef(RecRef);
        if RecRef.Next() <> 0 then;
        Result += ' next' + ObsRef(RecRef);
    end;

    local procedure ObsRef(var RecRef: RecordRef): Text
    var
        EntriesRef: FieldRef;
    begin
        EntriesRef := RecRef.Field(5);
        exit(StrSubstNo('[%1 h=%2 e=%3]', RecRef.Field(1).Value, Format(RecRef.Field(3).Length > 0, 0, 2), EntriesRef.Value));
    end;

    procedure ByValueThenSetTable(Head: Record "RRA Head"): Text
    begin
        exit(ByGetTable(Head));
    end;

    procedure ByGetTable(var Head: Record "RRA Head"): Text
    var
        Target: Record "RRA Head";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Head);
        RecRef.SetTable(Target);
        exit(Walk(Target));
    end;

    procedure IntoUsedTarget(var Head: Record "RRA Head"): Text
    var
        Target: Record "RRA Head";
        RecRef: RecordRef;
    begin
        Target.SetAutoCalcFields(Note2);
        Target.SetRange("No.", 'A', 'B');
        RecRef.GetTable(Head);
        RecRef.SetTable(Target);
        exit(Walk(Target));
    end;
}

report 69149 "RRA Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Header; "RRA Head")
        {
            DataItemTableView = sorting("No.");

            trigger OnPreDataItem()
            var
                Log: Codeunit "RRA Log";
            begin
                case Log.Get() of
                    '1':
                        SetAutoCalcFields(Note);
                    '2':
                        SetAutoCalcFields(Entries);
                    '3':
                        SetAutoCalcFields(Note, Entries);
                    '4':
                        SetAutoCalcFields(Note, Note2, Entries, Total);
                end;
                SetFilter(Name, '<>first');
            end;

            trigger OnAfterGetRecord()
            var
                Export: Codeunit "RRA Export";
            begin
                if "No." = 'B' then
                    Out := 'direct' + Export.OneHop(Header) + ' var' + Export.VarSetTable(Header);
            end;
        }
    }

    trigger OnPostReport()
    var
        Log: Codeunit "RRA Log";
    begin
        Log.Set(Out);
    end;

    var
        Out: Text;
}

// The report's own procedure takes the record by value. Setup(AutoSet, State): State 0 no filter,
// 1 Name<>first in filter group 3, 2 Name<>first, 3 Name<>first with the found record marked and
// MarkedOnly.
report 69151 "RRA Own Proc"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Child; "RRA Child")
        {
            DataItemTableView = where(Head = const('NONE'));
        }
    }

    trigger OnPostReport()
    var
        Head: Record "RRA Head";
        Log: Codeunit "RRA Log";
    begin
        if State = 1 then begin
            Head.FilterGroup(3);
            Head.SetFilter(Name, '<>first');
            Head.FilterGroup(0);
        end;
        if State in [2, 3] then
            Head.SetFilter(Name, '<>first');
        case AutoSet of
            1:
                Head.SetAutoCalcFields(Note);
            2:
                Head.SetAutoCalcFields(Entries);
            4:
                Head.SetAutoCalcFields(Note, Note2, Entries, Total);
        end;
        Head.FindFirst();
        if State = 3 then begin
            Head.Mark(true);
            Head.MarkedOnly(true);
        end;
        Log.Set(Own(Head));
    end;

    local procedure Own(Head: Record "RRA Head"): Text
    var
        Export: Codeunit "RRA Export";
    begin
        exit(Export.Walk(Head));
    end;

    procedure Setup(NewAutoSet: Integer; NewState: Integer)
    begin
        AutoSet := NewAutoSet;
        State := NewState;
    end;

    var
        AutoSet: Integer;
        State: Integer;
}

// Run(AutoSet, Path). AutoSet: the SetAutoCalcFields of the source record. 0 none, 1 Note (Blob),
// 2 Entries (FlowField), 3 Note and Entries, 4 Note, Note2, Entries, Total.
// Path: how the record is handed over (the case list below).
codeunit 69149 "RRA Calls"
{
    procedure Run(AutoSet: Integer; Path: Integer): Text
    var
        Head: Record "RRA Head";
        Copy2: Record "RRA Head";
        TempHead: Record "RRA Head" temporary;
        Export: Codeunit "RRA Export";
        Log: Codeunit "RRA Log";
        SourceVariant: Variant;
    begin
        Data();
        if Path = 9 then begin
            Log.Set(Format(AutoSet));
            Report.Execute(Report::"RRA Report", '');
            exit(Log.Get());
        end;
        // Path 19 and 20 filter in group 2 or 10 instead of group 0 and hand over by value.
        case Path of
            19:
                Head.FilterGroup(2);
            20:
                Head.FilterGroup(10);
        end;
        Head.SetFilter(Name, '<>first');
        if Path = 20 then
            Head.FilterGroup(0);
        if Path in [10, 11] then begin
            Head.SetCurrentKey(Name);
            Head.Ascending(false);
        end;
        case AutoSet of
            1:
                Head.SetAutoCalcFields(Note);
            2:
                Head.SetAutoCalcFields(Entries);
            3:
                Head.SetAutoCalcFields(Note, Entries);
            4:
                Head.SetAutoCalcFields(Note, Note2, Entries, Total);
        end;
        Head.FindFirst();
        if Path in [12, 13] then
            Change(Head);
        case Path of
            0:
                exit(Export.Walk(Head));
            1, 10, 12, 19, 20:
                exit(Export.OneHop(Head));
            2:
                exit(Export.ThreeHops(Head));
            3, 11, 13:
                exit(Export.VarSetTable(Head));
            4:
                exit(Export.ThreeHopsVariant(Head));
            5:
                exit(Export.VarRecRef(Head));
            6:
                exit(Export.ByGetTable(Head));
            7:
                begin
                    Copy2 := Head;
                    exit(Export.Walk(Copy2));
                end;
            8:
                begin
                    Copy2.Copy(Head);
                    exit(Export.Walk(Copy2));
                end;
            14:
                begin
                    Head.Mark(true);
                    Head.MarkedOnly(true);
                    exit(Export.OneHop(Head));
                end;
            15:
                begin
                    SourceVariant := Head;
                    Copy2 := SourceVariant;
                    exit(Export.Walk(Copy2));
                end;
            16:
                exit(Export.ByValueThenSetTable(Head));
            17:
                exit(Export.IntoUsedTarget(Head));
            18:
                begin
                    TempHead := Head;
                    TempHead.Insert();
                    TempHead.SetAutoCalcFields(Note, Note2, Entries, Total);
                    TempHead.FindFirst();
                    exit(Export.OneHop(TempHead));
                end;
        end;
    end;

    procedure OwnProc(AutoSet: Integer; State: Integer): Text
    var
        Log: Codeunit "RRA Log";
        Own: Report "RRA Own Proc";
    begin
        Data();
        Log.Set('');
        Own.UseRequestPage(false);
        Own.Setup(AutoSet, State);
        Own.Run();
        exit(Log.Get());
    end;

    // Side: 1 temporary source, 2 temporary target, 3 both. OwnAutoCalc: the target had
    // SetAutoCalcFields(Note2) before SetTable.
    procedure SetTableTemporary(Side: Integer; AutoSet: Integer; OwnAutoCalc: Boolean): Text
    var
        Source: Record "RRA Head";
        TempSource: Record "RRA Head" temporary;
        Target: Record "RRA Head";
        TempTarget: Record "RRA Head" temporary;
        Export: Codeunit "RRA Export";
        RecRef: RecordRef;
    begin
        Data();
        if Side in [1, 3] then begin
            FillTemp(TempSource);
            Auto(TempSource, AutoSet);
            TempSource.FindFirst();
            RecRef.GetTable(TempSource);
        end else begin
            Auto(Source, AutoSet);
            Source.FindFirst();
            RecRef.GetTable(Source);
        end;
        if Side in [2, 3] then begin
            FillTemp(TempTarget);
            if OwnAutoCalc then
                TempTarget.SetAutoCalcFields(Note2);
            RecRef.SetTable(TempTarget);
            exit(Export.Walk(TempTarget));
        end;
        if OwnAutoCalc then
            Target.SetAutoCalcFields(Note2);
        RecRef.SetTable(Target);
        exit(Export.Walk(Target));
    end;

    // RecordRef.SetTable(Target, true) between two temporary records.
    procedure SetTableShared(AutoSet: Integer; OwnAutoCalc: Boolean): Text
    var
        TempSource: Record "RRA Head" temporary;
        TempTarget: Record "RRA Head" temporary;
        Export: Codeunit "RRA Export";
        RecRef: RecordRef;
    begin
        Data();
        FillTemp(TempSource);
        Auto(TempSource, AutoSet);
        TempSource.FindFirst();
        RecRef.GetTable(TempSource);
        FillTemp(TempTarget);
        if OwnAutoCalc then
            TempTarget.SetAutoCalcFields(Note2);
        RecRef.SetTable(TempTarget, true);
        exit(Export.Walk(TempTarget));
    end;

    // A temporary caller by value without MarkedOnly and without a filter or direction.
    // Kind: 1 the found record is marked, 2 SetLoadFields(Name).
    procedure TemporaryByValue(AutoSet: Integer; Kind: Integer): Text
    var
        TempHead: Record "RRA Head" temporary;
        Export: Codeunit "RRA Export";
    begin
        Data();
        FillTemp(TempHead);
        if Kind = 2 then
            TempHead.SetLoadFields(Name);
        Auto(TempHead, AutoSet);
        TempHead.FindFirst();
        if Kind = 1 then
            TempHead.Mark(true);
        exit(Export.OneHop(TempHead));
    end;

    // A temporary caller with a filter, a descending field, the found record marked and MarkedOnly.
    procedure TemporaryMarkedByValue(AutoSet: Integer): Text
    var
        TempHead: Record "RRA Head" temporary;
        Export: Codeunit "RRA Export";
    begin
        Data();
        FillTemp(TempHead);
        TempHead.SetFilter(Name, '<>first');
        TempHead.SetCurrentKey(Name);
        TempHead.SetAscending(Name, false);
        Auto(TempHead, AutoSet);
        TempHead.FindFirst();
        TempHead.Mark(true);
        TempHead.MarkedOnly(true);
        exit(Export.OneHop(TempHead));
    end;

    local procedure Auto(var Head: Record "RRA Head"; AutoSet: Integer)
    begin
        case AutoSet of
            1:
                Head.SetAutoCalcFields(Note);
            2:
                Head.SetAutoCalcFields(Entries);
            4:
                Head.SetAutoCalcFields(Note, Note2, Entries, Total);
        end;
    end;

    local procedure FillTemp(var TempHead: Record "RRA Head" temporary)
    var
        Head: Record "RRA Head";
    begin
        Head.FindSet();
        repeat
            Head.CalcFields(Note, Note2);
            TempHead := Head;
            TempHead.Insert();
        until Head.Next() = 0;
        TempHead.Reset();
    end;

    local procedure Change(var Head: Record "RRA Head")
    var
        OutS: OutStream;
    begin
        Head.Note.CreateOutStream(OutS);
        OutS.WriteText('unsaved');
    end;

    local procedure Data()
    var
        Head: Record "RRA Head";
        Child: Record "RRA Child";
    begin
        Head.DeleteAll();
        Child.DeleteAll();
        Ins('A', 'first', 1);
        Ins('B', 'second', 2);
        Ins('C', 'third', 3);
    end;

    local procedure Ins(NewNo: Code[10]; NewName: Text; ChildCount: Integer)
    var
        Head: Record "RRA Head";
        Child: Record "RRA Child";
        OutS: OutStream;
        OutS2: OutStream;
        i: Integer;
    begin
        Head."No." := NewNo;
        Head.Name := CopyStr(NewName, 1, 30);
        Head.Note.CreateOutStream(OutS);
        OutS.WriteText('note ' + NewNo);
        Head.Note2.CreateOutStream(OutS2);
        OutS2.WriteText('two ' + NewNo);
        Head.Insert();
        for i := 1 to ChildCount do begin
            Child.Head := NewNo;
            Child.LineNo := i;
            Child.Qty := 10;
            Child.Insert();
        end;
    end;
}
