// Fixtures of CrHeldTests.al: tables whose OnModify (in the table or in a table extension) writes the trace,
// the SingleInstance trace log, and the work codeunit that the control triggers call with the current mode.
table 79008 "LT CRH Row" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } key(S; Status) { } }
    trigger OnModify() var L: Codeunit "LT CRH Log"; begin L.Add('TM' + Format("No.") + '=' + Status); end;
}
table 79009 "LT CRH Blob Row" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } field(3; Data; Blob) { } } keys { key(PK; "No.") { } }
    trigger OnModify() var L: Codeunit "LT CRH Log"; begin L.Add('TM' + Format("No.") + '=' + Status); end;
}
table 79010 "LT CRH Plain" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } } }
table 79011 "LT CRH X1" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } } }
table 79012 "LT CRH X2" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } } }
table 79013 "LT CRH X3" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } } }
tableextension 79002 "LT CRH X1 Ext" extends "LT CRH X1" { trigger OnModify() var L: Codeunit "LT CRH Log"; begin L.Add('XM' + Format("No.") + '=' + Status); end; }
tableextension 79003 "LT CRH X2 Ext" extends "LT CRH X2" { trigger OnBeforeModify() var L: Codeunit "LT CRH Log"; begin L.Add('XB' + Format("No.") + '=' + Status); end; }
tableextension 79004 "LT CRH X3 Ext" extends "LT CRH X3" { trigger OnAfterModify() var L: Codeunit "LT CRH Log"; begin L.Add('XA' + Format("No.") + '=' + Status); end; }

codeunit 79026 "LT CRH Log"
{
    SingleInstance = true;
    var
        T: Text;
        M: Text;
    procedure Start(NewMode: Text) begin T := ''; M := NewMode; ClearLastError(); end;
    procedure Add(Line: Text) begin T += Line + '|'; end;
    procedure Err() begin if GetLastErrorText() <> '' then Add('E ' + GetLastErrorCode() + ': ' + GetLastErrorText()); ClearLastError(); end;
    procedure Trace(): Text begin exit(T); end;
    procedure Mode(): Text begin exit(M); end;
}

codeunit 79027 "LT CRH Work"
{
    var
        L: Codeunit "LT CRH Log";

    procedure Go(var Rec: Record "LT CRH Row")
    var
        O: Record "LT CRH Row";
        TO_: Record "LT CRH Row" temporary;
        RR: RecordRef;
    begin
        L.Add('t');
        case L.Mode() of
            'M', 'MR': begin Rec.Status := 'changed'; Rec.Modify(true); end;
            'MF': begin Rec.Status := 'changed'; Rec.Modify(false); end;
            'S', 'SR': Rec.Status := 'changed';
            'OA', 'OG':
                begin
                    if Rec.IsTemporary() then begin
                        TO_.Copy(Rec, true); TO_.Get(Rec."No."); TO_.Status := 'other'; TO_.Modify(true);
                    end else begin
                        O.Get(Rec."No."); O.Status := 'other'; O.Modify(true);
                    end;
                    if L.Mode() = 'OA' then Rec.Status := 'changed' else Rec.Get(Rec."No.");
                end;
            'RR':
                begin
                    O.Get(Rec."No."); RR.GetTable(O); RR.Field(2).Value := 'other'; RR.Modify(true);
                end;
            'AD': begin Rec.Status := 'changed'; Rec.Delete(true); end;
        end;
    end;

    procedure GoBlob(var Rec: Record "LT CRH Blob Row")
    var
        S: OutStream;
    begin
        L.Add('t');
        case L.Mode() of
            'M': begin Rec.Status := 'changed'; Rec.Modify(true); end;
            'BC', 'BCS': begin Rec.CalcFields(Data); Rec.Status := 'changed'; Rec.Modify(true); end;
            'B': begin Rec.Data.CreateOutStream(S); S.WriteText('by trigger'); Rec.Modify(true); end;
        end;
    end;

    procedure GoPlain(var Rec: Record "LT CRH Plain")
    begin
        L.Add('t'); Rec.Status := 'changed'; if L.Mode() = 'M' then Rec.Modify(true);
    end;

    procedure GoX1(var Rec: Record "LT CRH X1")
    begin
        L.Add('t'); Rec.Status := 'changed'; if L.Mode() = 'M' then Rec.Modify(true); if L.Mode() = 'MF' then Rec.Modify(false);
    end;

    procedure GoX2(var Rec: Record "LT CRH X2")
    begin
        L.Add('t'); Rec.Status := 'changed'; if L.Mode() = 'M' then Rec.Modify(true);
    end;

    procedure GoX3(var Rec: Record "LT CRH X3")
    begin
        L.Add('t'); Rec.Status := 'changed'; if L.Mode() = 'M' then Rec.Modify(true);
    end;
}
