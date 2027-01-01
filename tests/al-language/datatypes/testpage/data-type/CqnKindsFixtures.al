// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-addin-object
// Scope: in-scope
// Fixtures for codeunit 90232 "LT CQN Tests" (CqnAddIn.al): one card with one usercontrol per kind of character a quoted
// name can hold. i01-i40 hold one character inside the name, f01-f40 the same character first: the Unicode general
// categories Lu Ll Lt Lm Lo Mn Mc Me Nd Nl No Pc Pd Ps Pe Pi Pf Po Sm Sc Sk So Zs Cf, in the basic plane and outside it.
// The others start with two kinds in a row, hold only such characters, or convert to a long name. Not a test file.
// BC versions: 27, 28, 29

page 90233 "LT CQN Kinds Card"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            usercontrol("i01Øz"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i02𝐀z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i03éz"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i04𝐚z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i05ǅz"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i06ʰz"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i07𖭀z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i08中z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i09𠀀z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i10̇z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i11𐇽z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i12ाz"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i13𑀀z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i14⃝z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i15٣z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i16𝟎z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i17Ⅻz"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i18𐅀z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i19²z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i20𐄇z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i21‿z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i22–z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i23𐺭z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i24（z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i25）z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i26«z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i27»z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i28·z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i29𐄀z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i30±z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i31𝛁z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i32€z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i33𑿝z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i34˄z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i35🏻z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i36©z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i37😀z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i38　z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i39­z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("i40𝅳z"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("Øf01"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𝐀f02"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("éf03"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𝐚f04"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("ǅf05"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("ʰf06"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𖭀f07"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("中f08"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𠀀f09"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("̇f10"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𐇽f11"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("ाf12"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𑀀f13"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("⃝f14"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("٣f15"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𝟎f16"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("Ⅻf17"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𐅀f18"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("²f19"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𐄇f20"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("‿f21"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("–f22"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𐺭f23"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("（f24"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("）f25"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("«f26"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("»f27"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("·f28"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𐄀f29"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("±f30"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𝛁f31"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("€f32"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𑿝f33"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("˄f34"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("🏻f35"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("©f36"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("😀f37"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("　f38"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("­f39"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𝅳f40"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol(" x01"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("_x02"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("7x03"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("-x04"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("""x05"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("5-x06"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("-5x07"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol(" 5x08"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("_5x09"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("€5x10"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("٣5x11"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("²5x12"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("  x13"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("Ⅻ5x14"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("-_x15"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("7"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("-"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("€"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("__"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("𝐀"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("٣"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol(" "; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("-€"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("5 5"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("̇"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("²"; "LT CQN Addin") { ApplicationArea = All; }
            usercontrol("L----------------------------------------------------------------------------------------------------z"; "LT CQN Addin") { ApplicationArea = All; }
        }
    }

    procedure Call(Which: Integer)
    begin
        case Which of
            1: currpage."i01Øz".Ping();
            2: currpage."i02𝐀z".Ping();
            3: currpage."i03éz".Ping();
            4: currpage."i04𝐚z".Ping();
            5: currpage."i05ǅz".Ping();
            6: currpage."i06ʰz".Ping();
            7: currpage."i07𖭀z".Ping();
            8: currpage."i08中z".Ping();
            9: currpage."i09𠀀z".Ping();
            10: currpage."i10̇z".Ping();
            11: currpage."i11𐇽z".Ping();
            12: currpage."i12ाz".Ping();
            13: currpage."i13𑀀z".Ping();
            14: currpage."i14⃝z".Ping();
            15: currpage."i15٣z".Ping();
            16: currpage."i16𝟎z".Ping();
            17: currpage."i17Ⅻz".Ping();
            18: currpage."i18𐅀z".Ping();
            19: currpage."i19²z".Ping();
            20: currpage."i20𐄇z".Ping();
            21: currpage."i21‿z".Ping();
            22: currpage."i22–z".Ping();
            23: currpage."i23𐺭z".Ping();
            24: currpage."i24（z".Ping();
            25: currpage."i25）z".Ping();
            26: currpage."i26«z".Ping();
            27: currpage."i27»z".Ping();
            28: currpage."i28·z".Ping();
            29: currpage."i29𐄀z".Ping();
            30: currpage."i30±z".Ping();
            31: currpage."i31𝛁z".Ping();
            32: currpage."i32€z".Ping();
            33: currpage."i33𑿝z".Ping();
            34: currpage."i34˄z".Ping();
            35: currpage."i35🏻z".Ping();
            36: currpage."i36©z".Ping();
            37: currpage."i37😀z".Ping();
            38: currpage."i38　z".Ping();
            39: currpage."i39­z".Ping();
            40: currpage."i40𝅳z".Ping();
            41: currpage."Øf01".Ping();
            42: currpage."𝐀f02".Ping();
            43: currpage."éf03".Ping();
            44: currpage."𝐚f04".Ping();
            45: currpage."ǅf05".Ping();
            46: currpage."ʰf06".Ping();
            47: currpage."𖭀f07".Ping();
            48: currpage."中f08".Ping();
            49: currpage."𠀀f09".Ping();
            50: currpage."̇f10".Ping();
            51: currpage."𐇽f11".Ping();
            52: currpage."ाf12".Ping();
            53: currpage."𑀀f13".Ping();
            54: currpage."⃝f14".Ping();
            55: currpage."٣f15".Ping();
            56: currpage."𝟎f16".Ping();
            57: currpage."Ⅻf17".Ping();
            58: currpage."𐅀f18".Ping();
            59: currpage."²f19".Ping();
            60: currpage."𐄇f20".Ping();
            61: currpage."‿f21".Ping();
            62: currpage."–f22".Ping();
            63: currpage."𐺭f23".Ping();
            64: currpage."（f24".Ping();
            65: currpage."）f25".Ping();
            66: currpage."«f26".Ping();
            67: currpage."»f27".Ping();
            68: currpage."·f28".Ping();
            69: currpage."𐄀f29".Ping();
            70: currpage."±f30".Ping();
            71: currpage."𝛁f31".Ping();
            72: currpage."€f32".Ping();
            73: currpage."𑿝f33".Ping();
            74: currpage."˄f34".Ping();
            75: currpage."🏻f35".Ping();
            76: currpage."©f36".Ping();
            77: currpage."😀f37".Ping();
            78: currpage."　f38".Ping();
            79: currpage."­f39".Ping();
            80: currpage."𝅳f40".Ping();
            81: currpage." x01".Ping();
            82: currpage."_x02".Ping();
            83: currpage."7x03".Ping();
            84: currpage."-x04".Ping();
            85: currpage."""x05".Ping();
            86: currpage."5-x06".Ping();
            87: currpage."-5x07".Ping();
            88: currpage." 5x08".Ping();
            89: currpage."_5x09".Ping();
            90: currpage."€5x10".Ping();
            91: currpage."٣5x11".Ping();
            92: currpage."²5x12".Ping();
            93: currpage."  x13".Ping();
            94: currpage."Ⅻ5x14".Ping();
            95: currpage."-_x15".Ping();
            96: currpage."7".Ping();
            97: currpage."-".Ping();
            98: currpage."€".Ping();
            99: currpage."__".Ping();
            100: currpage."𝐀".Ping();
            101: currpage."٣".Ping();
            102: currpage." ".Ping();
            103: currpage."-€".Ping();
            104: currpage."5 5".Ping();
            105: currpage."̇".Ping();
            106: currpage."²".Ping();
            107: currpage."L----------------------------------------------------------------------------------------------------z".Ping();
        end;
    end;
}
