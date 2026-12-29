// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own tables 97702 and 97703
// Rows of the field caption tests: one table field per source of its own caption (Caption, CaptionML, none) and kind of CaptionClass
// Field name: C = Caption, M = CaptionML (ENU and DEU), N = no caption. Plain = no CaptionClass, L* = literal CaptionClass,
// X* = CaptionClass from an expression; 3 = `3,text`, 3e = `3,`, Empty = empty, 2 = `2,0,text`, Sub = a subscriber answers,
// SubE = the subscriber answers '', None = no subscriber answers, Text = no comma.
// local object: the field shapes are what the tests check.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

table 97702 "LT CapSrc Target"
{
    Caption = 'CapSrc Target';

    fields
    {
        field(1; "Code"; Code[20]) { Caption = 'CapSrc Code'; }
    }
}

table 97703 "LT CapSrc Row"
{
    Caption = 'CapSrc Row';

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'CapSrc No'; }
        field(10; CPlain; Code[20]) { Caption = 'CPlain cap'; TableRelation = "LT CapSrc Target"; }
        field(11; CL3; Code[20]) { Caption = 'CL3 cap'; CaptionClass = '3,CL3 three'; TableRelation = "LT CapSrc Target"; }
        field(12; CL3e; Code[20]) { Caption = 'CL3e cap'; CaptionClass = '3,'; TableRelation = "LT CapSrc Target"; }
        field(13; CLEmpty; Code[20]) { Caption = 'CLEmpty cap'; CaptionClass = ''; TableRelation = "LT CapSrc Target"; }
        field(14; CL2; Code[20]) { Caption = 'CL2 cap'; CaptionClass = '2,0,CL2 two'; TableRelation = "LT CapSrc Target"; }
        field(15; CLSub; Code[20]) { Caption = 'CLSub cap'; CaptionClass = 'LTCSS,CLSub'; TableRelation = "LT CapSrc Target"; }
        field(16; CLSubE; Code[20]) { Caption = 'CLSubE cap'; CaptionClass = 'LTCSE,CLSubE'; TableRelation = "LT CapSrc Target"; }
        field(17; CLNone; Code[20]) { Caption = 'CLNone cap'; CaptionClass = 'LTCSQ,CLNone'; TableRelation = "LT CapSrc Target"; }
        field(18; CLText; Code[20]) { Caption = 'CLText cap'; CaptionClass = 'CLText nocomma'; TableRelation = "LT CapSrc Target"; }
        field(19; CX3; Code[20]) { Caption = 'CX3 cap'; CaptionClass = ClsCX3(); TableRelation = "LT CapSrc Target"; }
        field(20; CX3e; Code[20]) { Caption = 'CX3e cap'; CaptionClass = ClsCX3e(); TableRelation = "LT CapSrc Target"; }
        field(21; CXEmpty; Code[20]) { Caption = 'CXEmpty cap'; CaptionClass = ClsCXEmpty(); TableRelation = "LT CapSrc Target"; }
        field(22; CX2; Code[20]) { Caption = 'CX2 cap'; CaptionClass = ClsCX2(); TableRelation = "LT CapSrc Target"; }
        field(23; CXSub; Code[20]) { Caption = 'CXSub cap'; CaptionClass = ClsCXSub(); TableRelation = "LT CapSrc Target"; }
        field(24; CXSubE; Code[20]) { Caption = 'CXSubE cap'; CaptionClass = ClsCXSubE(); TableRelation = "LT CapSrc Target"; }
        field(25; CXNone; Code[20]) { Caption = 'CXNone cap'; CaptionClass = ClsCXNone(); TableRelation = "LT CapSrc Target"; }
        field(26; CXText; Code[20]) { Caption = 'CXText cap'; CaptionClass = ClsCXText(); TableRelation = "LT CapSrc Target"; }
        field(27; MPlain; Code[20]) { CaptionML = ENU = 'MPlain enu', DEU = 'MPlain deu'; TableRelation = "LT CapSrc Target"; }
        field(28; ML3; Code[20]) { CaptionML = ENU = 'ML3 enu', DEU = 'ML3 deu'; CaptionClass = '3,ML3 three'; TableRelation = "LT CapSrc Target"; }
        field(29; ML3e; Code[20]) { CaptionML = ENU = 'ML3e enu', DEU = 'ML3e deu'; CaptionClass = '3,'; TableRelation = "LT CapSrc Target"; }
        field(30; MLEmpty; Code[20]) { CaptionML = ENU = 'MLEmpty enu', DEU = 'MLEmpty deu'; CaptionClass = ''; TableRelation = "LT CapSrc Target"; }
        field(31; ML2; Code[20]) { CaptionML = ENU = 'ML2 enu', DEU = 'ML2 deu'; CaptionClass = '2,0,ML2 two'; TableRelation = "LT CapSrc Target"; }
        field(32; MLSub; Code[20]) { CaptionML = ENU = 'MLSub enu', DEU = 'MLSub deu'; CaptionClass = 'LTCSS,MLSub'; TableRelation = "LT CapSrc Target"; }
        field(33; MLSubE; Code[20]) { CaptionML = ENU = 'MLSubE enu', DEU = 'MLSubE deu'; CaptionClass = 'LTCSE,MLSubE'; TableRelation = "LT CapSrc Target"; }
        field(34; MLNone; Code[20]) { CaptionML = ENU = 'MLNone enu', DEU = 'MLNone deu'; CaptionClass = 'LTCSQ,MLNone'; TableRelation = "LT CapSrc Target"; }
        field(35; MLText; Code[20]) { CaptionML = ENU = 'MLText enu', DEU = 'MLText deu'; CaptionClass = 'MLText nocomma'; TableRelation = "LT CapSrc Target"; }
        field(36; MX3; Code[20]) { CaptionML = ENU = 'MX3 enu', DEU = 'MX3 deu'; CaptionClass = ClsMX3(); TableRelation = "LT CapSrc Target"; }
        field(37; MX3e; Code[20]) { CaptionML = ENU = 'MX3e enu', DEU = 'MX3e deu'; CaptionClass = ClsMX3e(); TableRelation = "LT CapSrc Target"; }
        field(38; MXEmpty; Code[20]) { CaptionML = ENU = 'MXEmpty enu', DEU = 'MXEmpty deu'; CaptionClass = ClsMXEmpty(); TableRelation = "LT CapSrc Target"; }
        field(39; MX2; Code[20]) { CaptionML = ENU = 'MX2 enu', DEU = 'MX2 deu'; CaptionClass = ClsMX2(); TableRelation = "LT CapSrc Target"; }
        field(40; MXSub; Code[20]) { CaptionML = ENU = 'MXSub enu', DEU = 'MXSub deu'; CaptionClass = ClsMXSub(); TableRelation = "LT CapSrc Target"; }
        field(41; MXSubE; Code[20]) { CaptionML = ENU = 'MXSubE enu', DEU = 'MXSubE deu'; CaptionClass = ClsMXSubE(); TableRelation = "LT CapSrc Target"; }
        field(42; MXNone; Code[20]) { CaptionML = ENU = 'MXNone enu', DEU = 'MXNone deu'; CaptionClass = ClsMXNone(); TableRelation = "LT CapSrc Target"; }
        field(43; MXText; Code[20]) { CaptionML = ENU = 'MXText enu', DEU = 'MXText deu'; CaptionClass = ClsMXText(); TableRelation = "LT CapSrc Target"; }
        field(44; NPlain; Code[20]) {  TableRelation = "LT CapSrc Target"; }
        field(45; NL3e; Code[20]) { CaptionClass = '3,'; TableRelation = "LT CapSrc Target"; }
        field(46; NLEmpty; Code[20]) { CaptionClass = ''; TableRelation = "LT CapSrc Target"; }
        field(47; NLSubE; Code[20]) { CaptionClass = 'LTCSE,NLSubE'; TableRelation = "LT CapSrc Target"; }
        field(48; NX3e; Code[20]) { CaptionClass = ClsNX3e(); TableRelation = "LT CapSrc Target"; }
        field(49; NXEmpty; Code[20]) { CaptionClass = ClsNXEmpty(); TableRelation = "LT CapSrc Target"; }
        field(50; NXSubE; Code[20]) { CaptionClass = ClsNXSubE(); TableRelation = "LT CapSrc Target"; }
    }

    local procedure ClsCX3(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CX3');
        exit('3,CX3 three');
    end;

    local procedure ClsCX3e(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CX3e');
        exit('3,');
    end;

    local procedure ClsCXEmpty(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CXEmpty');
        exit('');
    end;

    local procedure ClsCX2(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CX2');
        exit('2,0,CX2 two');
    end;

    local procedure ClsCXSub(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CXSub');
        exit('LTCSS,CXSub');
    end;

    local procedure ClsCXSubE(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CXSubE');
        exit('LTCSE,CXSubE');
    end;

    local procedure ClsCXNone(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CXNone');
        exit('LTCSQ,CXNone');
    end;

    local procedure ClsCXText(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run CXText');
        exit('CXText nocomma');
    end;

    local procedure ClsMX3(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MX3');
        exit('3,MX3 three');
    end;

    local procedure ClsMX3e(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MX3e');
        exit('3,');
    end;

    local procedure ClsMXEmpty(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MXEmpty');
        exit('');
    end;

    local procedure ClsMX2(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MX2');
        exit('2,0,MX2 two');
    end;

    local procedure ClsMXSub(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MXSub');
        exit('LTCSS,MXSub');
    end;

    local procedure ClsMXSubE(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MXSubE');
        exit('LTCSE,MXSubE');
    end;

    local procedure ClsMXNone(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MXNone');
        exit('LTCSQ,MXNone');
    end;

    local procedure ClsMXText(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run MXText');
        exit('MXText nocomma');
    end;

    local procedure ClsNX3e(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run NX3e');
        exit('3,');
    end;

    local procedure ClsNXEmpty(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run NXEmpty');
        exit('');
    end;

    local procedure ClsNXSubE(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run NXSubE');
        exit('LTCSE,NXSubE');
    end;
}
