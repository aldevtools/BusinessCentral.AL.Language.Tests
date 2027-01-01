// Objects of the var-transfer xRec probe (XRecVarTransferTests.Codeunit.al, al-runner issue 6924 / pull request 10933): a table with its own
// OnInsert, OnModify, OnDelete and OnRename and a table extension with the before, on and after triggers of the four operations. Every trigger
// logs Rec and xRec, then runs the armed nested act on a record that reaches the codeunit procedure by var (or by value as a neighbor):
// a local record of the calling procedure, the trigger's own Rec, either one handed through a second procedure. The act runs once.
// BC versions: 27, 28, 29
// local object: the row the outer and the nested statements write; no shared fixture has a table with a table extension that logs Rec and xRec.
table 86470 "LT XRV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('T.OnInsert', Rec, xRec);
        case Setup.Route('TI') of
            1:
                Nest.RunLocal('TI', Rec);
            2:
                Nest.RunRecVar('TI', Rec);
            3:
                Nest.RunRecVal('TI', Rec);
        end;
        Log.Add('T.OnInsert after', Rec, xRec);
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('T.OnModify', Rec, xRec);
        case Setup.Route('TM') of
            1:
                Nest.RunLocal('TM', Rec);
            2:
                Nest.RunRecVar('TM', Rec);
            3:
                Nest.RunRecVal('TM', Rec);
        end;
        Log.Add('T.OnModify after', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('T.OnDelete', Rec, xRec);
        case Setup.Route('TD') of
            1:
                Nest.RunLocal('TD', Rec);
            2:
                Nest.RunRecVar('TD', Rec);
            3:
                Nest.RunRecVal('TD', Rec);
        end;
        Log.Add('T.OnDelete after', Rec, xRec);
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('T.OnRename', Rec, xRec);
        case Setup.Route('TR') of
            1:
                Nest.RunLocal('TR', Rec);
            2:
                Nest.RunRecVar('TR', Rec);
            3:
                Nest.RunRecVal('TR', Rec);
        end;
        Log.Add('T.OnRename after', Rec, xRec);
    end;
}

// local object: the before, on and after triggers of the outer statement log Rec and xRec; no shared fixture carries them.
tableextension 86471 "LT XRV Row Ext" extends "LT XRV Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnBeforeInsert', Rec, xRec);
        case Setup.Route('EBI') of
            1:
                Nest.RunLocal('EBI', Rec);
            2:
                Nest.RunRecVar('EBI', Rec);
            3:
                Nest.RunRecVal('EBI', Rec);
        end;
        Log.Add('E.OnBeforeInsert after', Rec, xRec);
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnInsert', Rec, xRec);
        case Setup.Route('EI') of
            1:
                Nest.RunLocal('EI', Rec);
            2:
                Nest.RunRecVar('EI', Rec);
            3:
                Nest.RunRecVal('EI', Rec);
        end;
        Log.Add('E.OnInsert after', Rec, xRec);
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnAfterInsert', Rec, xRec);
        case Setup.Route('EAI') of
            1:
                Nest.RunLocal('EAI', Rec);
            2:
                Nest.RunRecVar('EAI', Rec);
            3:
                Nest.RunRecVal('EAI', Rec);
        end;
        Log.Add('E.OnAfterInsert after', Rec, xRec);
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnBeforeModify', Rec, xRec);
        case Setup.Route('EBM') of
            1:
                Nest.RunLocal('EBM', Rec);
            2:
                Nest.RunRecVar('EBM', Rec);
            3:
                Nest.RunRecVal('EBM', Rec);
        end;
        Log.Add('E.OnBeforeModify after', Rec, xRec);
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnModify', Rec, xRec);
        case Setup.Route('EM') of
            1:
                Nest.RunLocal('EM', Rec);
            2:
                Nest.RunRecVar('EM', Rec);
            3:
                Nest.RunRecVal('EM', Rec);
        end;
        Log.Add('E.OnModify after', Rec, xRec);
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnAfterModify', Rec, xRec);
        case Setup.Route('EAM') of
            1:
                Nest.RunLocal('EAM', Rec);
            2:
                Nest.RunRecVar('EAM', Rec);
            3:
                Nest.RunRecVal('EAM', Rec);
        end;
        Log.Add('E.OnAfterModify after', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnBeforeDelete', Rec, xRec);
        case Setup.Route('EBD') of
            1:
                Nest.RunLocal('EBD', Rec);
            2:
                Nest.RunRecVar('EBD', Rec);
            3:
                Nest.RunRecVal('EBD', Rec);
        end;
        Log.Add('E.OnBeforeDelete after', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnDelete', Rec, xRec);
        case Setup.Route('ED') of
            1:
                Nest.RunLocal('ED', Rec);
            2:
                Nest.RunRecVar('ED', Rec);
            3:
                Nest.RunRecVal('ED', Rec);
        end;
        Log.Add('E.OnDelete after', Rec, xRec);
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnAfterDelete', Rec, xRec);
        case Setup.Route('EAD') of
            1:
                Nest.RunLocal('EAD', Rec);
            2:
                Nest.RunRecVar('EAD', Rec);
            3:
                Nest.RunRecVal('EAD', Rec);
        end;
        Log.Add('E.OnAfterDelete after', Rec, xRec);
    end;

    trigger OnBeforeRename()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnBeforeRename', Rec, xRec);
        case Setup.Route('EBR') of
            1:
                Nest.RunLocal('EBR', Rec);
            2:
                Nest.RunRecVar('EBR', Rec);
            3:
                Nest.RunRecVal('EBR', Rec);
        end;
        Log.Add('E.OnBeforeRename after', Rec, xRec);
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnRename', Rec, xRec);
        case Setup.Route('ER') of
            1:
                Nest.RunLocal('ER', Rec);
            2:
                Nest.RunRecVar('ER', Rec);
            3:
                Nest.RunRecVal('ER', Rec);
        end;
        Log.Add('E.OnRename after', Rec, xRec);
    end;

    trigger OnAfterRename()
    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";
        Nest: Codeunit "LT XRV Nest";
    begin
        Log.Add('E.OnAfterRename', Rec, xRec);
        case Setup.Route('EAR') of
            1:
                Nest.RunLocal('EAR', Rec);
            2:
                Nest.RunRecVar('EAR', Rec);
            3:
                Nest.RunRecVal('EAR', Rec);
        end;
        Log.Add('E.OnAfterRename after', Rec, xRec);
    end;
}

// local object: collects the lines the triggers write, in order, for the tests to compare.
codeunit 86472 "LT XRV Log"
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

    procedure Add(Where: Text; R: Record "LT XRV Row"; X: Record "LT XRV Row")
    begin
        Lines.Add(StrSubstNo('d%1 %2 R=%3/%4 X=%5/%6', Depth, Where, R.K, R.V, X.K, X.V));
    end;

    procedure AddRow(Where: Text; R: Record "LT XRV Row")
    begin
        Lines.Add(StrSubstNo('d%1 %2 %3/%4', Depth, Where, R.K, R.V));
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

// What the next test runs: the trigger that hosts the nested act (once), the outer statement, where the record comes from, how it is
// handed on, how many procedures it passes, the nested statement, the row it targets and its RunTrigger value.
// local object: arms one nested statement for one trigger, one use per arm.
codeunit 86473 "LT XRV Setup"
{
    SingleInstance = true;

    var
        ArmedWhere: Text;
        OuterOp: Integer;
        IsRec: Boolean;
        IsVar: Boolean;
        HopCount: Integer;
        Stmt: Integer;
        OtherRow: Boolean;
        RunTrig: Boolean;
        OuterKeyText: Text;

    procedure Arm(Where: Text; NewOuter: Integer; NewIsRec: Boolean; NewIsVar: Boolean; NewHops: Integer; NewStmt: Integer; NewOther: Boolean; NewRunTrig: Boolean; NewOuterKey: Text)
    begin
        ArmedWhere := Where;
        OuterOp := NewOuter;
        IsRec := NewIsRec;
        IsVar := NewIsVar;
        HopCount := NewHops;
        Stmt := NewStmt;
        OtherRow := NewOther;
        RunTrig := NewRunTrig;
        OuterKeyText := NewOuterKey;
    end;

    // 0 = not armed here, 1 = local record, 2 = Rec by var, 3 = Rec by value
    procedure Route(Where: Text): Integer
    begin
        if ArmedWhere <> Where then
            exit(0);
        if not IsRec then
            exit(1);
        if IsVar then
            exit(2);
        exit(3);
    end;

    procedure Take(Where: Text): Boolean
    begin
        if ArmedWhere <> Where then
            exit(false);
        ArmedWhere := '';
        exit(true);
    end;

    procedure Outer(): Integer
    begin
        exit(OuterOp);
    end;

    procedure ByVar(): Boolean
    begin
        exit(IsVar);
    end;

    procedure Hops(): Integer
    begin
        exit(HopCount);
    end;

    procedure Statement(): Integer
    begin
        exit(Stmt);
    end;

    procedure Other(): Boolean
    begin
        exit(OtherRow);
    end;

    procedure Flag(): Boolean
    begin
        exit(RunTrig);
    end;

    procedure TargetKey(): Text
    begin
        if not OtherRow then
            exit(OuterKeyText);
        if Stmt = 1 then
            exit('IN');
        exit('OLD2');
    end;
}

// local object: the procedures that receive the record by var or by value and run the nested statement.
codeunit 86474 "LT XRV Nest"
{
    procedure RunLocal(Where: Text; R: Record "LT XRV Row")
    var
        Setup: Codeunit "LT XRV Setup";
        Log: Codeunit "LT XRV Log";
        N: Record "LT XRV Row";
    begin
        if not Setup.Take(Where) then
            exit;
        Log.Enter();
        case Setup.Statement() of
            1:
                begin
                    N.Init();
                    N.K := Setup.TargetKey();
                    N.V := 'inner';
                end;
            else begin
                if not N.Get(Setup.TargetKey()) then
                    N.K := Setup.TargetKey();
                if Setup.Statement() = 2 then
                    N.V := 'inner';
            end;
        end;
        Log.AddRow('N before', N);
        if Setup.ByVar() then begin
            if Setup.Hops() = 1 then
                PutVar(N)
            else
                Hop1Var(N);
        end else begin
            if Setup.Hops() = 1 then
                PutVal(N)
            else
                Hop1Val(N);
        end;
        Log.AddRow('N after', N);
        Log.Leave();
    end;

    procedure RunRecVar(Where: Text; var R: Record "LT XRV Row")
    var
        Setup: Codeunit "LT XRV Setup";
        Log: Codeunit "LT XRV Log";
    begin
        if not Setup.Take(Where) then
            exit;
        Log.Enter();
        if Setup.Other() then
            case Setup.Statement() of
                1:
                    begin
                        R.K := 'IN';
                        R.V := 'inner';
                    end;
                else
                    R.Get('OLD2');
            end;
        if Setup.Statement() in [1, 2] then
            R.V := 'inner';
        Log.AddRow('R before', R);
        if Setup.ByVar() then begin
            if Setup.Hops() = 1 then
                PutVar(R)
            else
                Hop1Var(R);
        end else begin
            if Setup.Hops() = 1 then
                PutVal(R)
            else
                Hop1Val(R);
        end;
        Log.AddRow('R after', R);
        Log.Leave();
    end;

    procedure RunRecVal(Where: Text; R: Record "LT XRV Row")
    var
        Setup: Codeunit "LT XRV Setup";
        Log: Codeunit "LT XRV Log";
    begin
        if not Setup.Take(Where) then
            exit;
        Log.Enter();
        if Setup.Other() then
            case Setup.Statement() of
                1:
                    begin
                        R.K := 'IN';
                        R.V := 'inner';
                    end;
                else
                    R.Get('OLD2');
            end;
        if Setup.Statement() in [1, 2] then
            R.V := 'inner';
        Log.AddRow('R before', R);
        if Setup.ByVar() then begin
            if Setup.Hops() = 1 then
                PutVar(R)
            else
                Hop1Var(R);
        end else begin
            if Setup.Hops() = 1 then
                PutVal(R)
            else
                Hop1Val(R);
        end;
        Log.AddRow('R after', R);
        Log.Leave();
    end;

    local procedure PutVar(var M: Record "LT XRV Row")
    var
        Setup: Codeunit "LT XRV Setup";
        Log: Codeunit "LT XRV Log";
    begin
        Log.AddRow('M in', M);
        M.V := 'put';
        case Setup.Statement() of
            1:
                M.Insert(Setup.Flag());
            2:
                M.Modify(Setup.Flag());
            3:
                M.Delete(Setup.Flag());
            4:
                M.Rename('IN');
        end;
        Log.AddRow('M out', M);
    end;

    local procedure Hop1Var(var M: Record "LT XRV Row")
    begin
        PutVar(M);
    end;

    local procedure PutVal(M: Record "LT XRV Row")
    var
        Setup: Codeunit "LT XRV Setup";
        Log: Codeunit "LT XRV Log";
    begin
        Log.AddRow('M in', M);
        M.V := 'put';
        case Setup.Statement() of
            1:
                M.Insert(Setup.Flag());
            2:
                M.Modify(Setup.Flag());
            3:
                M.Delete(Setup.Flag());
            4:
                M.Rename('IN');
        end;
        Log.AddRow('M out', M);
    end;

    local procedure Hop1Val(M: Record "LT XRV Row")
    begin
        PutVal(M);
    end;
}

// local object: runs the outer statement as a codeunit, so an error is caught by Codeunit.Run.
codeunit 86475 "LT XRV Outer"
{
    trigger OnRun()
    var
        Setup: Codeunit "LT XRV Setup";
        T: Record "LT XRV Row";
    begin
        case Setup.Outer() of
            1:
                begin
                    T.Init();
                    T.K := 'NEW';
                    T.V := 'buf';
                    T.Insert(true);
                end;
            2:
                begin
                    T.Get('OLD');
                    T.V := 'buf';
                    T.Modify(true);
                end;
            3:
                begin
                    T.Get('OLD');
                    T.V := 'buf';
                    T.Delete(true);
                end;
            4:
                begin
                    T.Get('OLD');
                    T.Rename('REN');
                end;
        end;
    end;
}
