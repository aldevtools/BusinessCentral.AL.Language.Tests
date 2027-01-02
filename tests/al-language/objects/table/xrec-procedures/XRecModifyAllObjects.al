// al-runner issue 6924: which xRec the readers get in ModifyAll(true), in a DeleteAll(true) row whose nested
// OnValidate writes xRec, and in an extension's OnAfterInsert with a nested Validate.
// Log: <tag> x=xNo/xName/xInfo r=No/Name/Info. Tags: own = the trigger's own call, rec = Rec.LogX(), cu = a
// codeunit calling R.LogX(), V = inside OnValidate, sb/sa = OnBefore/OnAfterModifyEvent (e = the event's xRec).
codeunit 89046 "LT XMA Log"
{
    SingleInstance = true;

    var
        T: Text;
        M: Text;

    procedure Reset(NewMode: Text)
    begin
        T := '';
        M := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(M);
    end;

    procedure Add(S: Text)
    begin
        T += S + ';';
    end;

    procedure Take(): Text
    begin
        exit(T);
    end;
}

codeunit 89047 "LT XMA Help"
{
    procedure Val(var R: Record "LT XMA Row")
    begin
        R.Validate(Info, 5);
    end;

    procedure Check(var R: Record "LT XMA Row"; W: Text)
    begin
        R.LogX(W);
    end;

    procedure ModAll(var R: Record "LT XMA Row"; NewName: Text[20])
    begin
        R.ModifyAll(Name, NewName, true);
    end;
}

codeunit 89048 "LT XMA Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XMA Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "LT XMA Row"; var xRec: Record "LT XMA Row")
    var
        L: Codeunit "LT XMA Log";
    begin
        if L.Mode() = 'MSUB' then begin
            L.Add('sb e=' + xRec.Name + '/' + Format(xRec.Info));
            Rec.LogX('sb');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XMA Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "LT XMA Row"; var xRec: Record "LT XMA Row")
    var
        L: Codeunit "LT XMA Log";
    begin
        if L.Mode() = 'MSUB' then begin
            L.Add('sa e=' + xRec.Name + '/' + Format(xRec.Info));
            Rec.LogX('sa');
        end;
    end;
}

table 89049 "LT XMA Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[20]) { }
        field(3; Info; Integer)
        {
            trigger OnValidate()
            var
                L: Codeunit "LT XMA Log";
            begin
                LogX('V');
                if L.Mode() = 'DWRITE' then
                    xRec.Name := 'W';
            end;
        }
    }

    keys
    {
        key(PK; "No.") { }
    }

    trigger OnModify()
    var
        L: Codeunit "LT XMA Log";
        H: Codeunit "LT XMA Help";
    begin
        case L.Mode() of
            'MOWN':
                LogX('own');
            'MREC':
                Rec.LogX('rec');
            'MCU':
                H.Check(Rec, 'cu');
            'MVAL':
                Rec.Validate(Info, 6);
            'MCUVAL':
                H.Val(Rec);
            'MRECVAL':
                Rec.ValProc();
            'MSET':
                begin
                    Rec.Name := 'T';
                    LogX('own');
                    Rec.LogX('rec');
                    H.Check(Rec, 'cu');
                end;
            'MSETVAL':
                begin
                    Rec.Name := 'T';
                    Rec.Validate(Info, 6);
                    Rec.LogX('rec');
                    H.Check(Rec, 'cu');
                end;
            'MSETCUVAL':
                begin
                    Rec.Name := 'T';
                    H.Val(Rec);
                    Rec.LogX('rec');
                    H.Check(Rec, 'cu');
                end;
            'MSETRECVAL':
                begin
                    Rec.Name := 'T';
                    Rec.ValProc();
                    Rec.LogX('rec');
                end;
        end;
    end;

    trigger OnDelete()
    var
        L: Codeunit "LT XMA Log";
        H: Codeunit "LT XMA Help";
    begin
        if L.Mode() = 'DWRITE' then begin
            Rec.Name := 'T';
            Rec.Validate(Info, 7);
            Rec.LogX('rec');
            H.Check(Rec, 'cu');
        end;
    end;

    procedure LogX(W: Text)
    var
        L: Codeunit "LT XMA Log";
    begin
        L.Add(W + ' x=' + xRec."No." + '/' + xRec.Name + '/' + Format(xRec.Info) + ' r=' + Rec."No." + '/' + Rec.Name + '/' + Format(Rec.Info));
    end;

    procedure ValProc()
    begin
        Rec.Validate(Info, 8);
    end;
}

tableextension 89050 "LT XMA Row Ext" extends "LT XMA Row"
{
    trigger OnAfterInsert()
    var
        L: Codeunit "LT XMA Log";
        H: Codeunit "LT XMA Help";
    begin
        case L.Mode() of
            'ECUVAL':
                begin
                    Rec.Name := 'T';
                    H.Val(Rec);
                end;
            'ECUVALSAME':
                H.Val(Rec);
            'EVAL':
                begin
                    Rec.Name := 'T';
                    Rec.Validate(Info, 9);
                end;
        end;
    end;
}
