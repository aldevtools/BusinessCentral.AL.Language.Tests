// Objects of the nested-insert xRec probe (XRecNestedInsertTests.Codeunit.al, al-runner issue 6924): a table with its own OnInsert and OnDelete
// and a table extension with the six insert and delete triggers. Every trigger logs Rec and xRec, then runs the armed nested act
// (another row of the same table, on a local variable) and logs Rec and xRec again.
// BC versions: 27, 28, 29
table 89151 "LT XRN Row"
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
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('T.OnInsert', Rec, xRec);
        Nest.Run('TO', Rec);
        Log.Add('T.OnInsert after', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('T.OnDelete', Rec, xRec);
        Nest.Run('TD', Rec);
        Log.Add('T.OnDelete after', Rec, xRec);
    end;
}

tableextension 89152 "LT XRN Row Ext" extends "LT XRN Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('E.OnBeforeInsert', Rec, xRec);
        Nest.Run('EBI', Rec);
        Log.Add('E.OnBeforeInsert after', Rec, xRec);
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('E.OnInsert', Rec, xRec);
        Nest.Run('EI', Rec);
        Log.Add('E.OnInsert after', Rec, xRec);
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('E.OnAfterInsert', Rec, xRec);
        Nest.Run('EAI', Rec);
        Log.Add('E.OnAfterInsert after', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('E.OnBeforeDelete', Rec, xRec);
        Nest.Run('EBD', Rec);
        Log.Add('E.OnBeforeDelete after', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('E.OnDelete', Rec, xRec);
        Nest.Run('ED', Rec);
        Log.Add('E.OnDelete after', Rec, xRec);
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XRN Log";
        Nest: Codeunit "LT XRN Nest";
    begin
        Log.Add('E.OnAfterDelete', Rec, xRec);
        Nest.Run('EAD', Rec);
        Log.Add('E.OnAfterDelete after', Rec, xRec);
    end;
}

codeunit 89153 "LT XRN Log"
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

    procedure Add(Where: Text; R: Record "LT XRN Row"; X: Record "LT XRN Row")
    begin
        Lines.Add(StrSubstNo('d%1 %2 R=%3/%4 X=%5/%6', Depth, Where, R.K, R.V, X.K, X.V));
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

// Which trigger runs the nested act (once) and which act.
codeunit 89154 "LT XRN Setup"
{
    SingleInstance = true;

    var
        ArmedWhere: Text;
        ArmedAct: Integer;

    procedure Arm(Where: Text; Act: Integer)
    begin
        ArmedWhere := Where;
        ArmedAct := Act;
    end;

    procedure Take(Where: Text): Boolean
    begin
        if ArmedWhere <> Where then
            exit(false);
        ArmedWhere := '';
        exit(true);
    end;

    procedure Act(): Integer
    begin
        exit(ArmedAct);
    end;
}

// The nested act. Acts 1 to 6 run inline in this procedure (a codeunit procedure called from the trigger), acts 11 to 16 call the
// same statements one procedure deeper.
codeunit 89155 "LT XRN Nest"
{
    procedure Run(Where: Text; R: Record "LT XRN Row")
    var
        Setup: Codeunit "LT XRN Setup";
        Log: Codeunit "LT XRN Log";
    begin
        if not Setup.Take(Where) then
            exit;
        Log.Enter();
        if Setup.Act() > 10 then
            RunDeeper(Setup.Act() - 10, R)
        else
            Act(Setup.Act(), R);
        Log.Leave();
    end;

    local procedure RunDeeper(Which: Integer; R: Record "LT XRN Row")
    begin
        Act(Which, R);
    end;

    local procedure Act(Which: Integer; R: Record "LT XRN Row")
    var
        N: Record "LT XRN Row";
    begin
        case Which of
            1: begin N.Init(); N.K := 'IN'; N.V := 'inner'; N.Insert(true); end;
            2: begin N := R; N.K := 'IN'; N.V := 'inner'; N.Insert(true); end;
            3: begin N.Get('OLD2'); N.K := 'IN'; N.V := 'inner'; N.Insert(true); end;
            4: begin N.Init(); N.K := 'IN'; N.V := 'inner'; N.Insert(false); end;
            5: begin N.Get('OLD2'); N.Delete(true); end;
            6: begin N.Init(); N.K := 'OLD2'; N.Delete(true); end;
        end;
    end;
}
