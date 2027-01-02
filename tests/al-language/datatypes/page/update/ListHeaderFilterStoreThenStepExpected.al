// The observed texts of the ListHeaderFilterStoreThenStep*Tests.al files, one numbered text per step. A test lists the
// numbers of what it saw: the store, the state after the other steps, each move, the triggers of Close and the database
// (row count and last key). A text is: control values or the result of the move, then the triggers that ran
// (R = OnAfterGetRecord, C = OnAfterGetCurrRecord, N = OnNewRecord). "a / b" = a on BC 28, b on BC 27 and 29.
codeunit 53104 "NLS Expected"
{
    procedure Text(Ids: Text) Result: Text
    var
        Alternatives: List of [Text];
        Wanted: Text;
        Id: Text;
        Number: Integer;
        First: Boolean;
    begin
        Alternatives := Ids.Split(' / ');
        Wanted := Alternatives.Get(1);
#if not BC28PLUS or BC29PLUS
        if Alternatives.Count() > 1 then
            Wanted := Alternatives.Get(2);
#endif
        First := true;
        foreach Id in Wanted.Split(' ') do begin
            Evaluate(Number, Id);
            if not First then
                Result += '|';
            Result += Segment(Number);
            First := false;
        end;
    end;

    local procedure Segment(Number: Integer): Text
    begin
        case Number of
            1: exit('store=Z9/x:R_Y9..Z9*2;');
            2: exit('after=Z9/x:');
            3: exit('F=true,K001/:R_K001..K001*2;C_K001;');
            4: exit('N=true,K002/:R_K002..K002*2;C_K002;');
            5: exit('N=true,K003/:R_K003..K003*2;C_K003;');
            6: exit('close=');
            7: exit('db=4,Z9');
            8: exit('L=true,Z9/x:N;C_Y9;R_Z9..Z9*2;C_Z9;');
            9: exit('P=true,K003/:R_K003..K003*2;C_K003;');
            10: exit('P=true,K002/:R_K002..K002*2;C_K002;');
            11: exit('N=true,Y9/:N;C_Y9;');
            12: exit('P=true,Z9/x:R_Z9..Z9*2;C_Z9;');
            13: exit('P=true,K001/:R_K001..K001*2;C_K001;');
            14: exit('P=false,K001/:');
            15: exit('F=true,K001/:R_K005..K001*6;C_K001;');
            16: exit('db=46,Z9');
            17: exit('P=true,K045/:R_K045..K045*2;C_K045;');
            18: exit('P=true,K044/:R_K044..K044*2;C_K044;');
            19: exit('P=true,K043/:R_K043..K043*2;C_K043;');
            20: exit('P=true,K042/:R_K042..K042*2;C_K042;');
            21: exit('store=Y9/x:R_Y9..Y9*2;');
            22: exit('after=Y9/x:');
            23: exit('db=4,Y9');
            24: exit('L=true,Y9/x:N;C_Y9;R_Y9;C_Y9;');
            25: exit('P=true,Y9/x:R_Y9;C_Y9;');
            26: exit('N=true,K002/m:R_K002..K002*2;C_K002;');
            27: exit('P=true,K002/m:R_K002..K002*2;C_K002;');
            28: exit('N=true,K001/:R_K001;C_K001;R_K001;C_K001;');
            29: exit('db=3,Z9');
            30: exit('N=true,K001/:R_K001;C_K001;R_K001..K001*5;C_K001;');
            31: exit('P=true,K001/:R_K003;C_K003;R_K001..K001*2;C_K001;');
            32: exit('P=true,K003/:R_K003;C_K003;R_K003..K003*6;C_K003;');
            33: exit('db=3,K003');
            34: exit('F=true,K001/:R_K082..K001*83;C_K001;');
            35: exit('db=123,Y9');
            36: exit('db=123,Z9');
            37: exit('db=5,Y9');
            38: exit('db=5,Z99');
            39: exit('db=5,Z9');
            40: exit('N=true,K001/:R_K001;C_K001;R_K001..K001*6;C_K001;');
            41: exit('N=true,K0025/:R_K0025..K0025*2;C_K0025;');
            42: exit('P=true,K003/:R_K003;C_K003;R_K003..K003*7;C_K003;');
            43: exit('P=true,K0025/:R_K0025..K0025*2;C_K0025;');
            44: exit('db=3,Y9');
            45: exit('F=true,K002/:R_Y9;C_Y9;R_K002..K002*2;C_K002;');
            46: exit('N=true,Y9/x:R_Y9..Y9*2;C_Y9;');
            47: exit('F=true,Y9/x:R_Y9;C_Y9;R_Y9..Y9*5;C_Y9;');
            48: exit('N=false,Y9/:');
            49: exit('P=true,K002/:R_K002;C_K002;R_K002;C_K002;');
            50: exit('P=false,K002/:');
            51: exit('P=true,K002/:R_K002;C_K002;R_K002..K002*5;C_K002;');
            52: exit('N=true,K002/:R_K002;C_K002;R_K002;C_K002;');
            53: exit('N=true,K002/:R_K002;C_K002;R_K002..K002*6;C_K002;');
            54: exit('P=true,K002/:R_Y9;C_Y9;R_K002..K002*2;C_K002;');
            55: exit('P=true,Y9/x:R_Y9;C_Y9;R_Y9..Y9*5;C_Y9;');
            56: exit('N=true,K001/:R_K002..K001*3;C_K001;');
            57: exit('N=true,K003/:R_K002..K003*7;C_K003;');
            58: exit('P=true,K001/:R_K002..K001*3;C_K001;');
            59: exit('P=true,K003/:R_K002..K003*7;C_K003;');
            60: exit('after=Y9/x:R_Y9..Y9*2;');
            61: exit('L=true,K003/:N;C_Y9;R_K003..K003*2;C_K003;');
            62: exit('L=true,K003/:N;C_Y9;R_K003..K003*5;C_K003;');
            63: exit('P=true,K003/:R_K003..K003*5;C_K003;');
        end;
        Error('No observed text %1', Number);
    end;
}
