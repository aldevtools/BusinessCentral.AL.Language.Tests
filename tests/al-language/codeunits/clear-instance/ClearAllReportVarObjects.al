// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Objects of ClearAllReportVarTests.al: a report with a temporary record, a bound-subscriber codeunit, an interface and a
// data item, and two stores that hold a temporary record and a report variable (one alone, one in an array of two).

table 62030 "CTRVRow"
{
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 62031 "CTRVLog"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Msg; Text[250]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 62030 "CTRVLog Mgt"
{
    procedure Add(Msg: Text)
    var
        L: Record "CTRVLog";
    begin
        L.Msg := CopyStr(Msg, 1, 250);
        L.Insert();
    end;

    procedure Reset()
    var
        L: Record "CTRVLog";
    begin
        L.DeleteAll();
    end;

    procedure Read(): Text
    var
        L: Record "CTRVLog";
        T: Text;
    begin
        if L.FindSet() then
            repeat
                T += L.Msg + ';';
            until L.Next() = 0;
        exit(T);
    end;
}

interface "CTRVClearer"
{
    procedure DoClear();
}

codeunit 62031 "CTRVPublisher"
{
    procedure Raise()
    begin
        OnHit();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnHit()
    begin
    end;
}

codeunit 62032 "CTRVSubscriber"
{
    EventSubscriberInstance = Manual;

    var
        Calls: Integer;

    procedure Hits(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CTRVPublisher", OnHit, '', false, false)]
    local procedure HandleHit()
    var
        Log: Codeunit "CTRVLog Mgt";
    begin
        Calls += 1;
        Log.Add('hit' + Format(Calls));
    end;
}

report 62030 "CTRVReport"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "CTRVRow")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "CTRVLog Mgt";
            begin
                Log.Add('filter[' + Row.GetFilters() + ']');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Num += 100;
    end;

    var
        TempOwn: Record "CTRVRow" temporary;
        Sub: Codeunit "CTRVSubscriber";
        Num: Integer;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;

    procedure AddRow(NewNo: Integer)
    begin
        TempOwn."No." := NewNo;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;

    procedure Give(var Outside: Record "CTRVRow" temporary)
    begin
        Outside.Copy(TempOwn, true);
    end;

    procedure Bind()
    begin
        BindSubscription(Sub);
    end;

    procedure TryBind(): Boolean
    begin
        exit(BindSubscription(Sub));
    end;

    procedure Hits(): Integer
    begin
        exit(Sub.Hits());
    end;

    procedure CallBack(Clearer: Interface "CTRVClearer")
    var
        Log: Codeunit "CTRVLog Mgt";
    begin
        Num := 7;
        Clearer.DoClear();
        Log.Add('inproc[' + Format(Num) + ']');
        Num += 1;
        Log.Add('inproc+1[' + Format(Num) + ']');
    end;
}

codeunit 62033 "CTRVStore"
{
    var
        TempRow: Record "CTRVRow" temporary;
        Rep: Report "CTRVReport";
        Num: Integer;

    procedure Prime(WithRows: Boolean)
    begin
        Num := 3;
        TempRow.Reset();
        TempRow.DeleteAll();
        if WithRows then begin
            TempRow."No." := 1;
            TempRow.Insert();
            TempRow."No." := 2;
            TempRow.Insert();
        end;
    end;

    // Kind: '' leaves the report unused, else 'proc', 'view', 'reqpage' or 'run'.
    procedure Use(Kind: Text)
    var
        Row: Record "CTRVRow";
    begin
        if Kind = '' then
            exit;
        Rep.SetNum(5);
        Rep.AddRow(1);
        case Kind of
            'view':
                begin
                    Row.SetRange("No.", 1, 5);
                    Rep.SetTableView(Row);
                end;
            'reqpage':
                Rep.UseRequestPage(false);
            'run':
                Rep.Run();
        end;
    end;

    procedure RunReport()
    begin
        Rep.Run();
    end;

    procedure Give(var Outside: Record "CTRVRow" temporary)
    begin
        Rep.Give(Outside);
    end;

    procedure Bind()
    begin
        Rep.Bind();
    end;

    procedure Hits(): Text
    begin
        exit(StrSubstNo('h1=%1', Rep.Hits()));
    end;

    procedure Rebind(): Text
    begin
        exit(StrSubstNo('b1=%1', Rep.TryBind()));
    end;

    procedure CallBack(Clearer: Interface "CTRVClearer")
    var
        Log: Codeunit "CTRVLog Mgt";
    begin
        Use('proc');
        Rep.CallBack(Clearer);
        Log.Add('store[' + Nums() + ']');
    end;

    procedure Nums(): Text
    begin
        exit(StrSubstNo('num=%1 rows=%2 n1=%3', Num, TempRow.Count(), Rep.GetNum()));
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('num=%1 rows=%2 r1=%3', Num, TempRow.Count(), Rep.State()));
    end;
}

codeunit 62034 "CTRVArray Store"
{
    var
        TempRow: Record "CTRVRow" temporary;
        Reps: array[2] of Report "CTRVReport";
        Num: Integer;

    procedure Prime(WithRows: Boolean)
    begin
        Num := 3;
        TempRow.Reset();
        TempRow.DeleteAll();
        if WithRows then begin
            TempRow."No." := 1;
            TempRow.Insert();
            TempRow."No." := 2;
            TempRow.Insert();
        end;
    end;

    procedure Use(Kind: Text)
    var
        Row: Record "CTRVRow";
        i: Integer;
    begin
        if Kind = '' then
            exit;
        Row.SetRange("No.", 1, 5);
        for i := 1 to 2 do begin
            Reps[i].SetNum(i + 4);
            Reps[i].AddRow(i);
        end;
        for i := 1 to 2 do
            case Kind of
                'view':
                    Reps[i].SetTableView(Row);
                'reqpage':
                    Reps[i].UseRequestPage(false);
                'run':
                    Reps[i].Run();
            end;
    end;

    procedure RunReport()
    begin
        Reps[1].Run();
        Reps[2].Run();
    end;

    procedure Give(var Outside: Record "CTRVRow" temporary)
    begin
        Reps[1].Give(Outside);
    end;

    procedure Bind()
    begin
        Reps[1].Bind();
        Reps[2].Bind();
    end;

    procedure Hits(): Text
    begin
        exit(StrSubstNo('h1=%1 h2=%2', Reps[1].Hits(), Reps[2].Hits()));
    end;

    procedure Rebind(): Text
    begin
        exit(StrSubstNo('b1=%1 b2=%2', Reps[1].TryBind(), Reps[2].TryBind()));
    end;

    procedure CallBack(Clearer: Interface "CTRVClearer")
    var
        Log: Codeunit "CTRVLog Mgt";
    begin
        Use('proc');
        Reps[1].CallBack(Clearer);
        Log.Add('store[' + Nums() + ']');
    end;

    procedure Nums(): Text
    begin
        exit(StrSubstNo('num=%1 rows=%2 n1=%3 n2=%4', Num, TempRow.Count(), Reps[1].GetNum(), Reps[2].GetNum()));
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('num=%1 rows=%2 r1=%3 r2=%4', Num, TempRow.Count(), Reps[1].State(), Reps[2].State()));
    end;
}
