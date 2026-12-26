// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 88029 to 88035 (owners; stores in ClearAllTempStoreObjects.al)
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

// Owner: a TableNo codeunit whose globals are the store "CTO Temp Store" and an Integer.
codeunit 88029 "CTO TN Temp"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTO Temp Store";
        Cnt: Integer;

    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
        Pub: Codeunit "CTO Pub";
    begin
        case Rec.Mode of
            1, 2:
                begin
                    Prepare(Rec.Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
            3:
                begin
                    PrepareBound();
                    Pub.Ping();
                    ClearAll();
                    Fmt.Log('after ' + State());
                    Pub.Ping();
                    if TryBind() then
                        Fmt.Log('rebind ok')
                    else
                        Fmt.Log('rebind err ' + GetLastErrorText());
                    Pub.Ping();
                end;
        end;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure PrepareBound()
    begin
        Prepare(true);
        BindSubscription(Store);
    end;

    [TryFunction]
    procedure TryReset()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryBind()
    begin
        BindSubscription(Store);
    end;
}

// Owner: a TableNo codeunit whose globals are the store "CTO Two Temp Store" and an Integer.
codeunit 88030 "CTO TN Two Temp"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTO Two Temp Store";
        Cnt: Integer;

    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        case Rec.Mode of
            1, 2:
                begin
                    Prepare(Rec.Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
        end;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;
}

// Owner: a TableNo codeunit whose globals are the store "CTO Mixed Store" and an Integer.
codeunit 88031 "CTO TN Mixed"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTO Mixed Store";
        Cnt: Integer;

    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        case Rec.Mode of
            1, 2:
                begin
                    Prepare(Rec.Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
        end;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;
}

// Owner: a TableNo codeunit whose globals are the store "CTO Same Temp Store" and an Integer.
codeunit 88032 "CTO TN Same Temp"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTO Same Temp Store";
        Cnt: Integer;

    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        case Rec.Mode of
            1, 2:
                begin
                    Prepare(Rec.Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
        end;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;
}

// Owner: a plain codeunit whose globals are the store "CTO Temp Store" and an Integer (and the Mode of its next Run).
codeunit 88033 "CTO Plain Temp"
{
    var
        Store: Codeunit "CTO Temp Store";
        Cnt: Integer;
        Mode: Integer;

    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
        Pub: Codeunit "CTO Pub";
    begin
        case Mode of
            1, 2:
                begin
                    Prepare(Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
            3:
                begin
                    PrepareBound();
                    Pub.Ping();
                    ClearAll();
                    Fmt.Log('after ' + State());
                    Pub.Ping();
                    if TryBind() then
                        Fmt.Log('rebind ok')
                    else
                        Fmt.Log('rebind err ' + GetLastErrorText());
                    Pub.Ping();
                end;
        end;
    end;

    procedure SetMode(M: Integer)
    begin
        Mode := M;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure PrepareBound()
    begin
        Prepare(true);
        BindSubscription(Store);
    end;

    [TryFunction]
    procedure TryReset()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryBind()
    begin
        BindSubscription(Store);
    end;
}

// Owner: a plain codeunit whose globals are the store "CTO Two Temp Store" and an Integer (and the Mode of its next Run).
codeunit 88034 "CTO Plain Two Temp"
{
    var
        Store: Codeunit "CTO Two Temp Store";
        Cnt: Integer;
        Mode: Integer;

    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        case Mode of
            1, 2:
                begin
                    Prepare(Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
        end;
    end;

    procedure SetMode(M: Integer)
    begin
        Mode := M;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;
}

// Owner: a plain codeunit whose globals are the store "CTO Mixed Store" and an Integer (and the Mode of its next Run).
codeunit 88035 "CTO Plain Mixed"
{
    var
        Store: Codeunit "CTO Mixed Store";
        Cnt: Integer;
        Mode: Integer;

    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        case Mode of
            1, 2:
                begin
                    Prepare(Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
        end;
    end;

    procedure SetMode(M: Integer)
    begin
        Mode := M;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;
}
