// al-runner issue 6924: xRec in a table procedure when a second operation is nested in a running one.
// Each operation logs the field S of the xRec it reads: NEW is the value the variable had before the outer operation,
// MID the value the outer trigger assigned before the nested call, SET the value the nested trigger wrote to its xRec.
// Modes name the code between the outer trigger and the nested Validate: the variable's own procedure, a procedure of
// another variable of the table, a codeunit, a procedure of the table extension.
codeunit 89232 "LT XNO Log" { SingleInstance = true; var M: Text; L: Text;
    procedure Set(V: Text) begin M := V; L := ''; end; procedure Mode(): Text begin exit(M); end; procedure Add(V: Text) begin L += V + ';'; end; procedure Take(): Text begin exit(L); end; }
table 89203 "LT XNO Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Code[10]) { trigger OnValidate() begin Log.Add('A=' + xRec.S); S := 'MID'; Nest(); Log.Add('A after=' + xRec.S); Rec.Read('PA'); end; }
        field(3; B; Code[10]) { trigger OnValidate() begin Log.Add('B=' + xRec.S); Rec.Read('P'); H.Read(Rec); S := 'THR'; if B = 'deep' then Validate(C, 'x'); xRec.S := 'SET'; end; }
        field(4; C; Code[10]) { trigger OnValidate() begin Log.Add('C=' + xRec.S); Rec.Read('PC'); end; }
        field(5; S; Code[10]) { }
        field(6; W; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    var Log: Codeunit "LT XNO Log"; H: Codeunit "LT XNO Helper"; Val: Code[10];
    trigger OnInsert() begin if W then begin Log.Add('I=' + xRec.S); S := 'MID'; Nest(); Log.Add('I after=' + xRec.S); end; end;
    trigger OnModify() begin if W then begin Log.Add('M=' + xRec.S); S := 'MID'; Nest(); Log.Add('M after=' + xRec.S); end; end;
    trigger OnDelete() begin if W then begin Log.Add('D=' + xRec.S); S := 'MID'; Nest(); Log.Add('D after=' + xRec.S); end; end;
    procedure Nest() var Peer: Record "LT XNO Row"; begin
        case Log.Mode() of
            'own': Update();
            'selfvar': Rec.On(Rec);
            'selfvarunq': On(Rec);
            'peer': Peer.On(Rec);
            'peerown': Peer.CallUpdate(Rec);
            'cu': H.On(Rec);
            'cuown': H.CallUpdate(Rec);
            'cuext': H.CallExtUpdate(Rec);
            'cupeer': H.PeerOn(Rec);
            'deeppeer': Peer.OnDeep(Rec);
            'deepown': Validate(B, 'deep');
        end;
    end;
    procedure Update() begin Validate(B, 'x'); end;
    procedure On(var Target: Record "LT XNO Row") begin Target.Validate(B, 'x'); end;
    procedure OnDeep(var Target: Record "LT XNO Row") begin Target.Validate(B, 'deep'); end;
    procedure CallUpdate(var Target: Record "LT XNO Row") begin Target.Update(); end;
    procedure Read(Tag: Text) begin Log.Add(Tag + '=' + xRec.S); end;
}
tableextension 89204 "LT XNO Ext" extends "LT XNO Row"
{
    fields { modify(C) { trigger OnAfterValidate() begin if Log2.Mode() = 'extafter' then begin Log2.Add('CA=' + xRec.S); S := 'MID'; Validate(B, 'x'); end; end; }
        field(89204; E; Code[10]) { trigger OnValidate() begin Log2.Add('E=' + xRec.S); S := 'MID'; ExtNest(); Log2.Add('E after=' + xRec.S); end; } }
    var Log2: Codeunit "LT XNO Log";
    procedure ExtNest() var Peer: Record "LT XNO Row"; begin case Log2.Mode() of 'recext': Rec.ExtUpdate(); 'recextvar': Rec.ExtOn(Rec); 'peerext': Peer.ExtOn(Rec); else Nest(); end; end;
    procedure ExtUpdate() begin Validate(B, 'x'); end;
    procedure ExtOn(var Target: Record "LT XNO Row") begin Target.Validate(B, 'x'); end;
}
codeunit 89233 "LT XNO Helper"
{
    procedure On(var R: Record "LT XNO Row") begin R.Validate(B, 'x'); end;
    procedure PeerOn(var R: Record "LT XNO Row") var Peer: Record "LT XNO Row"; begin Peer.On(R); end;
    procedure CallUpdate(var R: Record "LT XNO Row") begin R.Update(); end;
    procedure CallExtUpdate(var R: Record "LT XNO Row") begin R.ExtUpdate(); end;
    procedure Read(var R: Record "LT XNO Row") begin R.Read('C'); end;
}
