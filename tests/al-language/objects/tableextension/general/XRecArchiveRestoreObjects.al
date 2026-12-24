// Objects of the archive restore xRec probe (XRecArchiveRestoreTests.Codeunit.al, al-runner issue 6924): a table with an OnInsert and a table
// extension with the three insert triggers. A restore codeunit fills a line from an archive table and calls Insert(true); one of the triggers
// then inserts a second line of the same table on a local record, directly or through procedures of the extension, codeunits and a procedure
// of another table. Every trigger hands Rec and xRec by var to the codeunit that logs them.
// BC versions: 27, 28, 29
// local object: the table both statements write; no shared fixture has a table extension that hands xRec by var to a codeunit.
table 80933 "LT XAR Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "From Archive"; Text[30]) { }
        field(3; "From Inner"; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XAR Log";
            begin
                Log.Read('Validate B', Rec, xRec);
            end;
        }
        field(4; "From Trigger"; Text[30]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XAR Log";
        Setup: Codeunit "LT XAR Setup";
        Handle: Codeunit "LT XAR Handle";
        Create: Codeunit "LT XAR Create";
        Tax: Record "LT XAR Tax";
        N: Record "LT XAR Line";
    begin
        Log.Read('TI', Rec, xRec);
        if Setup.LocksTable() then
            LockTable();
        Rec."From Trigger" := 'trg';
        if not Setup.IsHost('TI') then
            exit;
        if Setup.Runs(Rec) then begin
            Log.Enter();
            case Setup.Route() of
                1, 2, 4, 6:
                    Rec.HandleTableLine(xRec);
                3:
                    Handle.HandleLine(Rec, xRec);
                5:
                    Tax.InsertLine(Rec);
                7:
                    begin
                        Create.Fill(N, Rec);
                        N.Insert(true);
                    end;
                8:
                    Create.CreateLine(Rec);
            end;
            Log.Leave();
        end;
        Log.Read('TI after', Rec, xRec);
    end;

    // The table cannot see the procedure of its extension: its own procedure stands in for it.
    procedure HandleTableLine(var xLine: Record "LT XAR Line")
    var
        Handle: Codeunit "LT XAR Handle";
    begin
        Handle.HandleLine(Rec, xLine);
    end;
}

// local object: the source of the restore; it has no "From Inner" and no "From Trigger", so TransferFields leaves those two fields alone.
table 80934 "LT XAR Archive"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "From Archive"; Text[30]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

// local object: another table whose procedures stand between the trigger and the inner statement.
table 80935 "LT XAR Tax"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
    }

    procedure CreateLine(var L: Record "LT XAR Line")
    var
        Create: Codeunit "LT XAR Create";
    begin
        Create.CreateLine(L);
    end;

    procedure InsertLine(var L: Record "LT XAR Line")
    var
        N: Record "LT XAR Line";
        Create: Codeunit "LT XAR Create";
    begin
        Create.Fill(N, L);
        N.Insert(true);
    end;
}

// local object: the triggers that hand Rec and xRec on, and the extension procedure of the partner shape.
tableextension 80936 "LT XAR Line Ext" extends "LT XAR Line"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XAR Log";
        Setup: Codeunit "LT XAR Setup";
        Handle: Codeunit "LT XAR Handle";
        Create: Codeunit "LT XAR Create";
        Tax: Record "LT XAR Tax";
        N: Record "LT XAR Line";
    begin
        Log.Read('EBI', Rec, xRec);
        if not Setup.IsHost('EBI') then
            exit;
        if Setup.Runs(Rec) then begin
            Log.Enter();
            case Setup.Route() of
                1, 2, 4, 6:
                    Rec.HandleLine(xRec);
                3:
                    Handle.HandleLine(Rec, xRec);
                5:
                    Tax.InsertLine(Rec);
                7:
                    begin
                        Create.Fill(N, Rec);
                        N.Insert(true);
                    end;
                8:
                    Create.CreateLine(Rec);
            end;
            Log.Leave();
        end;
        Log.Read('EBI after', Rec, xRec);
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XAR Log";
        Setup: Codeunit "LT XAR Setup";
        Handle: Codeunit "LT XAR Handle";
        Create: Codeunit "LT XAR Create";
        Tax: Record "LT XAR Tax";
        N: Record "LT XAR Line";
    begin
        Log.Read('EI', Rec, xRec);
        if not Setup.IsHost('EI') then
            exit;
        if Setup.Runs(Rec) then begin
            Log.Enter();
            case Setup.Route() of
                1, 2, 4, 6:
                    Rec.HandleLine(xRec);
                3:
                    Handle.HandleLine(Rec, xRec);
                5:
                    Tax.InsertLine(Rec);
                7:
                    begin
                        Create.Fill(N, Rec);
                        N.Insert(true);
                    end;
                8:
                    Create.CreateLine(Rec);
            end;
            Log.Leave();
        end;
        Log.Read('EI after', Rec, xRec);
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XAR Log";
        Setup: Codeunit "LT XAR Setup";
        Handle: Codeunit "LT XAR Handle";
        Create: Codeunit "LT XAR Create";
        Tax: Record "LT XAR Tax";
        N: Record "LT XAR Line";
    begin
        Log.Read('EAI', Rec, xRec);
        if not Setup.IsHost('EAI') then
            exit;
        if Setup.Runs(Rec) then begin
            Log.Enter();
            case Setup.Route() of
                1, 2, 4, 6:
                    Rec.HandleLine(xRec);
                3:
                    Handle.HandleLine(Rec, xRec);
                5:
                    Tax.InsertLine(Rec);
                7:
                    begin
                        Create.Fill(N, Rec);
                        N.Insert(true);
                    end;
                8:
                    Create.CreateLine(Rec);
            end;
            Log.Leave();
        end;
        Log.Read('EAI after', Rec, xRec);
    end;

    procedure HandleLine(var xLine: Record "LT XAR Line")
    var
        Setup: Codeunit "LT XAR Setup";
        Handle: Codeunit "LT XAR Handle";
        Create: Codeunit "LT XAR Create";
        Tax: Record "LT XAR Tax";
        N: Record "LT XAR Line";
    begin
        case Setup.Route() of
            1:
                Handle.HandleLine(Rec, xLine);
            2:
                Create.CreateLine(Rec);
            4:
                Tax.CreateLine(Rec);
            6:
                begin
                    Create.Fill(N, Rec);
                    N.Insert(true);
                end;
        end;
    end;
}

// local object: gets Rec and xRec by var and keeps them as lines, in order; every test resets it first.
codeunit 80937 "LT XAR Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Depth: Integer;

    procedure Reset()
    begin
        Clear(Lines);
        Depth := 0;
    end;

    procedure Enter()
    begin
        Depth += 1;
    end;

    procedure Leave()
    begin
        Depth -= 1;
    end;

    procedure Read(Where: Text; var R: Record "LT XAR Line"; var X: Record "LT XAR Line")
    begin
        Lines.Add(StrSubstNo('d%1 %2 R=%3 X=%4', Depth, Where, Show(R), Show(X)));
    end;

    procedure Show(var R: Record "LT XAR Line"): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4', Format(R."Line No.", 0, 9), R."From Archive", R."From Inner", R."From Trigger"));
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;
}

// local object: which trigger runs the inner statement, by which route, and how the two records are filled; every test sets it first.
codeunit 80938 "LT XAR Setup"
{
    SingleInstance = true;

    var
        HostTrigger: Text;
        RouteNo: Integer;
        InnerFillNo: Integer;
        LockTableOn: Boolean;

    procedure Set(NewHost: Text; NewRoute: Integer; NewInnerFill: Integer; NewLockTable: Boolean)
    begin
        HostTrigger := NewHost;
        RouteNo := NewRoute;
        InnerFillNo := NewInnerFill;
        LockTableOn := NewLockTable;
    end;

    procedure IsHost(Where: Text): Boolean
    begin
        exit(HostTrigger = Where);
    end;

    // Only a restored line (10000, 20000) gets an inner line, not the inner line itself (10001, 20001).
    procedure Runs(var L: Record "LT XAR Line"): Boolean
    begin
        exit(L."Line No." mod 10000 = 0);
    end;

    procedure Route(): Integer
    begin
        exit(RouteNo);
    end;

    procedure LocksTable(): Boolean
    begin
        exit(LockTableOn);
    end;

    procedure InnerFill(): Integer
    begin
        exit(InnerFillNo);
    end;
}

// local object: the codeunit between the extension procedure and the procedure of the other table.
codeunit 80939 "LT XAR Handle"
{
    procedure HandleLine(var L: Record "LT XAR Line"; xLine: Record "LT XAR Line")
    var
        Tax: Record "LT XAR Tax";
        Log: Codeunit "LT XAR Log";
    begin
        Log.Read('Handle', L, xLine);
        Tax.CreateLine(L);
    end;
}

// local object: fills a local record of the same table and inserts it with its triggers.
codeunit 80940 "LT XAR Create"
{
    procedure CreateLine(var L: Record "LT XAR Line")
    var
        N: Record "LT XAR Line";
    begin
        Fill(N, L);
        N.Insert(true);
    end;

    procedure Fill(var N: Record "LT XAR Line"; var L: Record "LT XAR Line")
    var
        Setup: Codeunit "LT XAR Setup";
    begin
        case Setup.InnerFill() of
            1:
                begin
                    N.Init();
                    N.Validate("Line No.", L."Line No." + 1);
                    N.Validate("From Inner", 'tax');
                end;
            2:
                begin
                    N.Init();
                    N."Line No." := L."Line No." + 1;
                    N."From Inner" := 'tax';
                end;
            3:
                begin
                    N := L;
                    N."Line No." := L."Line No." + 1;
                    N."From Inner" := 'tax';
                end;
        end;
    end;
}

// local object: the outer statement, as a restore from an archive runs it.
codeunit 80941 "LT XAR Restore"
{
    procedure Restore(FillNo: Integer)
    var
        Arch: Record "LT XAR Archive";
        L: Record "LT XAR Line";
    begin
        Arch.FindSet();
        repeat
            case FillNo of
                1:
                    begin
                        L.Init();
                        L.TransferFields(Arch);
                        L.Insert(true);
                    end;
                2:
                    begin
                        L.TransferFields(Arch);
                        L.Insert(true);
                    end;
                3:
                    begin
                        L.Init();
                        L."Line No." := Arch."Line No.";
                        L."From Archive" := Arch."From Archive";
                        L.Insert(true);
                    end;
                4:
                    RestoreOne(Arch);
            end;
        until Arch.Next() = 0;
    end;

    local procedure RestoreOne(var Arch: Record "LT XAR Archive")
    var
        L: Record "LT XAR Line";
    begin
        L.Init();
        L.TransferFields(Arch);
        L.Insert(true);
    end;
}
