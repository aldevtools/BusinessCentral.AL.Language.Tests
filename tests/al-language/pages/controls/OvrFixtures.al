// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/triggers-auto/pagefield/devenv-onvalidate-pagefield-trigger
// Scope: which TestPage SetValue runs the OnValidate chain a second time, when a trigger writes the value the control
// held before SetValue.
// Fixtures used: OVR Ctl (log, and the choice of what a trigger writes), OVR Row, OVR Enum.
// Every trigger logs '<who>:<type>=<value>(x<xRec value>)' and then writes what OVR Ctl.Pick says.
// Who: c = page control, t = table field, eb/ea = page extension, sb/sa = page event subscriber.
codeunit 60800 "OVR Ctl"
{
    SingleInstance = true;
    var
        L: Text;
        Mode: Text;
        Writer: Text;
        N: Integer;
        Preset: Integer;

    procedure Reset(NewMode: Text; NewWriter: Text; NewPreset: Integer)
    begin
        L := ''; Mode := NewMode; Writer := NewWriter; N := 0; Preset := NewPreset;
    end;

    procedure IsPreset(): Boolean
    begin
        exit(Preset > 0);
    end;

    procedure PresetW(): Integer
    begin
        exit(Preset);
    end;

    procedure Log(S: Text)
    begin
        L += S + ';';
    end;

    procedure Get(): Text
    begin
        exit(L);
    end;

    procedure Restore(Wr: Integer): Boolean
    begin
        exit((Mode = 'restore') and (Wr = 2));
    end;

    procedure Pick(Site: Text): Integer
    begin
        if Site <> Writer then
            exit(0);
        N += 1;
        if N > 5 then
            exit(0);
        case Mode of
            'set': exit(1);
            'other', 'restore': exit(2);
            'init': exit(3);
            'case': exit(4);
            'first': if N = 1 then exit(2);
            'alt': if (N mod 2) = 1 then exit(2) else exit(1);
            'incr': exit(100 + N);
            'error2': if N = 1 then exit(2) else exit(-1);
            'error1': exit(-1);
            'otherctl': exit(90);
            'valsame': exit(91);
            'valother': exit(92);
        end;
        exit(0);
    end;
    procedure VBool(W: Integer): Boolean
    begin
        case W of 1: exit(true); 2, 3: exit(false); 4: exit(true); else exit((W mod 2) = 0); end;
    end;

    procedure VInt(W: Integer): Integer
    begin
        case W of 1, 4: exit(5); 2: exit(7); 3: exit(0); else exit(W); end;
    end;

    procedure VDec(W: Integer): Decimal
    begin
        case W of 1, 4: exit(1.5); 2: exit(2.25); 3: exit(0); else exit(W + 0.5); end;
    end;

    procedure VCode(W: Integer): Code[20]
    begin
        case W of 1: exit('ABC'); 2: exit('XYZ'); 3: exit(''); 4: exit('abc'); else exit('N' + Format(W)); end;
    end;

    procedure VText(W: Integer): Text[50]
    begin
        case W of 1: exit('abc'); 2: exit('xyz'); 3: exit(''); 4: exit('ABC'); else exit('n' + Format(W)); end;
    end;

    procedure VOpt(W: Integer): Integer
    begin
        case W of 1, 4: exit(1); 2: exit(2); 3: exit(0); else exit(((W mod 2) * 2) + 1); end;
    end;

    procedure VEnum(W: Integer): Enum "OVR Enum"
    begin
        case W of 1, 4: exit("OVR Enum"::B); 2: exit("OVR Enum"::C); 3: exit("OVR Enum"::A); else if (W mod 2) = 1 then exit("OVR Enum"::D) else exit("OVR Enum"::B); end;
    end;

    procedure VDate(W: Integer): Date
    begin
        case W of 1, 4: exit(DMY2Date(15, 1, 2026)); 2: exit(DMY2Date(20, 2, 2026)); 3: exit(0D); else exit(DMY2Date(1, 3, 2026) + W - 100); end;
    end;
}

enum 60800 "OVR Enum"
{
    value(0; A) { }
    value(1; B) { }
    value(2; C) { }
    value(3; D) { }
}

table 60800 "OVR Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; ID; Integer) { }
        field(2; FBool; Boolean)
        {
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Bool=' + Format(FBool, 0, 9) + '(x' + Format(xRec.FBool, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FBool := Ctl.VBool(Wr);
            if Ctl.Restore(Wr) then
                FBool := Ctl.VBool(1);
            end;
        }
        field(3; FInt; Integer)
        {
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Int=' + Format(FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FInt := Ctl.VInt(Wr);
            if Ctl.Restore(Wr) then
                FInt := Ctl.VInt(1);
            end;
        }
        field(4; FDec; Decimal)
        {
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Dec=' + Format(FDec, 0, 9) + '(x' + Format(xRec.FDec, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FDec := Ctl.VDec(Wr);
            if Ctl.Restore(Wr) then
                FDec := Ctl.VDec(1);
            end;
        }
        field(5; FCode; Code[20])
        {
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Code=' + Format(FCode, 0, 9) + '(x' + Format(xRec.FCode, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FCode := Ctl.VCode(Wr);
            if Ctl.Restore(Wr) then
                FCode := Ctl.VCode(1);
            end;
        }
        field(6; FText; Text[50])
        {
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Text=' + Format(FText, 0, 9) + '(x' + Format(xRec.FText, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FText := Ctl.VText(Wr);
            if Ctl.Restore(Wr) then
                FText := Ctl.VText(1);
            end;
        }
        field(7; FOpt; Option)
        {
            OptionMembers = A,B,C,D;
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Opt=' + Format(FOpt, 0, 9) + '(x' + Format(xRec.FOpt, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FOpt := Ctl.VOpt(Wr);
            if Ctl.Restore(Wr) then
                FOpt := Ctl.VOpt(1);
            end;
        }
        field(8; FEnum; Enum "OVR Enum")
        {
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Enum=' + Format(FEnum, 0, 9) + '(x' + Format(xRec.FEnum, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FEnum := Ctl.VEnum(Wr);
            if Ctl.Restore(Wr) then
                FEnum := Ctl.VEnum(1);
            end;
        }
        field(9; FDate; Date)
        {
            trigger OnValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('t:Date=' + Format(FDate, 0, 9) + '(x' + Format(xRec.FDate, 0, 9) + ')');
            Wr := Ctl.Pick('t');
            if Wr = -1 then
                Error('second');
            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                FDate := Ctl.VDate(Wr);
            if Ctl.Restore(Wr) then
                FDate := Ctl.VDate(1);
            end;
        }
        field(20; FL; Integer) { }
        field(21; FR; Code[20]) { }
    }
    keys
    {
        key(PK; ID) { }
    }
    trigger OnModify()
    var
        Ctl: Codeunit "OVR Ctl";
    begin
        Ctl.Log('modify');
    end;

    var
        Ctl: Codeunit "OVR Ctl";
}
