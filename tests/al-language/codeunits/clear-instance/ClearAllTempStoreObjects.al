// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 88020 to 88028 (stores and helpers of the ClearAllTempStore* files)
// Probe: written against BC 27.5, 28.5 and 29.0 (al-runner issues 6924 and 9913), observed first, then asserted.
// Shape: Microsoft's "Change Global Dim. Log Mgt." is a manual subscriber whose only global is one temporary record.
//   The stores here: "CTO Temp Store" (one temporary record only, a manual subscriber), "CTO Two Temp Store" (temporary
//   records of two tables), "CTO Mixed Store" (a temporary record plus an Integer, a Code and a List), "CTO Same Temp
//   Store" (two temporary records of one table). Owners hold one store and an Integer: TableNo owners ("CTO TN ...") and
//   plain owners ("CTO Plain ..."). Each store fills its records with rows (or none), marks the first row, sets a second
//   key, descending order and a filter, and leaves a value in the record buffer. State text per record: rows (Count as it
//   is), all (Count of the table), filt, marked, key, asc, buf (field values in the buffer).
// Facts (the same on 27.5, 28.5 and 29.0):
//   - ClearAll in the owner keeps the store instance and the rows of every temporary record (a store with rows keeps
//     them, an empty one stays empty, and an insert after the ClearAll adds to the kept rows). Each temporary record
//     loses its filters, marks, current key, descending order and buffer values (filt empty, marked=0, primary key,
//     asc=Yes, buffer at the field defaults). The store's Integer, Code and List and the owner's Integer go back to
//     their defaults. This is the same for one temporary record alone, two of two tables, two of one table, and a
//     temporary record with other globals; for TableNo and plain owners.
//   - The same when ClearAll runs in OnRun (static Codeunit.Run of the TableNo owner, Run of an owner variable), in a
//     procedure called directly, in a TryFunction, in a plain helper codeunit that holds the TableNo owner (two levels),
//     in the store itself, and in a test codeunit that holds the stores as globals (in the test or in a local procedure).
//   - A bound store stays bound through the ClearAll: its subscriber runs on the kept rows without the filter (M:3),
//     a second BindSubscription raises "already been bound", and UnbindSubscription after a ClearAll in the test
//     succeeds. After a static Codeunit.Run whose OnRun bound the store, a Ping reaches no subscriber; after the Run of
//     a plain owner variable, the subscriber still runs.
// Not measured: a SingleInstance store or owner, a store shared with another variable (other files of this folder),
//   owners of other kinds (page, report, table, Subtype Normal with OnRun only), temporary records with a
//   SourceTableTemporary page.
// BC versions: 27, 28, 29

table 88020 "CTO Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Mode; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByTxt; Txt) { }
    }
}

table 88021 "CTO Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Qty; Integer) { }
        field(3; Txt; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByQty; Qty) { }
    }
}

table 88022 "CTO Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Seq; Integer) { AutoIncrement = true; }
        field(2; Line; Text[2048]) { }
    }

    keys
    {
        key(PK; Seq) { Clustered = true; }
    }
}

// Formatting and filling of the temporary records, and the log. Only local variables: no state of its own.
codeunit 88023 "CTO Fmt"
{
    procedure FillEntry(var T: Record "CTO Entry" temporary; N: Integer)
    var
        I: Integer;
    begin
        for I := 1 to N do begin
            T.Init();
            T."Entry No." := I;
            T.Txt := 'R' + Format(I);
            if I = N then
                T.Mode := 9
            else
                T.Mode := 0;
            T.Insert();
        end;
    end;

    // Marks the first row, sets a second key, descending order, a filter, and leaves a value in the record buffer.
    procedure DirtyEntry(var T: Record "CTO Entry" temporary)
    begin
        T.Reset();
        if T.FindFirst() then
            T.Mark(true);
        T.SetCurrentKey(Txt);
        T.Ascending(false);
        T.SetRange(Mode, 0);
        if not T.FindFirst() then
            T."Entry No." := 77;
        T.Txt := 'BUF';
    end;

    procedure EntryState(var T: Record "CTO Entry" temporary): Text
    var
        C: Record "CTO Entry" temporary;
        Rows: Integer;
        Marked: Integer;
        Cur: Text;
        Filt: Text;
        Buf: Text;
        Asc: Boolean;
    begin
        Cur := T.CurrentKey();
        Asc := T.Ascending();
        Filt := T.GetFilters();
        Buf := Format(T."Entry No.") + '/' + T.Txt;
        Rows := T.Count();
        T.MarkedOnly(true);
        Marked := T.Count();
        T.MarkedOnly(false);
        C.Copy(T, true);
        C.Reset();
        exit('rows=' + Format(Rows) + ' all=' + Format(C.Count()) + ' filt=' + Filt + ' marked=' + Format(Marked) +
            ' key=' + Cur + ' asc=' + Format(Asc) + ' buf=' + Buf);
    end;

    procedure AddEntry(var T: Record "CTO Entry" temporary)
    begin
        T.Init();
        T."Entry No." := 10;
        T.Txt := 'NEW';
        T.Insert();
    end;

    procedure FillLine(var T: Record "CTO Line" temporary; N: Integer)
    var
        I: Integer;
    begin
        for I := 1 to N do begin
            T.Init();
            T."Code" := 'L' + Format(I);
            T.Qty := I * 10;
            T.Insert();
        end;
    end;

    procedure DirtyLine(var T: Record "CTO Line" temporary)
    begin
        T.Reset();
        if T.FindFirst() then
            T.Mark(true);
        T.SetCurrentKey(Qty);
        T.Ascending(false);
        T.SetFilter(Qty, '>%1', 10);
        if not T.FindFirst() then
            T."Code" := 'X';
        T.Txt := 'BUF';
    end;

    procedure LineState(var T: Record "CTO Line" temporary): Text
    var
        C: Record "CTO Line" temporary;
        Rows: Integer;
        Marked: Integer;
        Cur: Text;
        Filt: Text;
        Buf: Text;
        Asc: Boolean;
    begin
        Cur := T.CurrentKey();
        Asc := T.Ascending();
        Filt := T.GetFilters();
        Buf := T."Code" + '/' + T.Txt;
        Rows := T.Count();
        T.MarkedOnly(true);
        Marked := T.Count();
        T.MarkedOnly(false);
        C.Copy(T, true);
        C.Reset();
        exit('rows=' + Format(Rows) + ' all=' + Format(C.Count()) + ' filt=' + Filt + ' marked=' + Format(Marked) +
            ' key=' + Cur + ' asc=' + Format(Asc) + ' buf=' + Buf);
    end;

    procedure AddLine(var T: Record "CTO Line" temporary)
    begin
        T.Init();
        T."Code" := 'NEW';
        T.Txt := 'NEW';
        T.Insert();
    end;

    procedure Log(Line: Text)
    var
        L: Record "CTO Log";
    begin
        L.Init();
        L.Line := CopyStr(Line, 1, MaxStrLen(L.Line));
        L.Insert();
    end;

    procedure Take(): Text
    var
        L: Record "CTO Log";
        T: Text;
    begin
        if L.FindSet() then
            repeat
                if T <> '' then
                    T += '|';
                T += L.Line;
            until L.Next() = 0;
        L.DeleteAll();
        exit(T);
    end;
}

codeunit 88024 "CTO Pub"
{
    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

// The shape of Microsoft's "Change Global Dim. Log Mgt.": a manual subscriber whose only global is one temporary record.
codeunit 88025 "CTO Temp Store"
{
    EventSubscriberInstance = Manual;

    var
        TempEntry: Record "CTO Entry" temporary;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']');
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CTO Pub", 'OnPing', '', false, false)]
    local procedure HandlePing()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.Log('M:' + Format(TempEntry.Count()) + ' filt=' + TempEntry.GetFilters());
    end;
}

// Two temporary records of two tables, nothing else.
codeunit 88026 "CTO Two Temp Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        TempLine: Record "CTO Line" temporary;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        TempLine.Reset();
        TempLine.DeleteAll();
        if Rows then begin
            Fmt.FillEntry(TempEntry, 3);
            Fmt.FillLine(TempLine, 2);
        end;
        Fmt.DirtyEntry(TempEntry);
        Fmt.DirtyLine(TempLine);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
        Fmt.AddLine(TempLine);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + '] l[' + Fmt.LineState(TempLine) + ']');
    end;
}

// A temporary record plus an Integer, a Code and a List.
codeunit 88027 "CTO Mixed Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Num: Integer;
        Cde: Code[20];
        Names: List of [Text];

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Num := 5;
        Cde := 'ABC';
        Names.Add('x');
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + '] num=' + Format(Num) + ' cde=' + Cde + ' names=' + Format(Names.Count()));
    end;
}

// Two temporary records of the same table (two separate temporary tables).
codeunit 88028 "CTO Same Temp Store"
{
    var
        TempA: Record "CTO Entry" temporary;
        TempB: Record "CTO Entry" temporary;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        TempB.Reset();
        TempB.DeleteAll();
        if Rows then begin
            Fmt.FillEntry(TempA, 3);
            Fmt.FillEntry(TempB, 2);
        end;
        Fmt.DirtyEntry(TempA);
        Fmt.DirtyEntry(TempB);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempA);
        Fmt.AddEntry(TempB);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('a[' + Fmt.EntryState(TempA) + '] b[' + Fmt.EntryState(TempB) + ']');
    end;
}
