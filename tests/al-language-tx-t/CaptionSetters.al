// Fixture of tests/al-language/objects/query/general/LTQFECaptionSetters.Codeunit.al (query column captions, al-runner issue 7401).

table 62026 "LT TX QFE Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "S Key"; Integer) { }
        field(10; "O Q S1"; Text[50])
        {
            Caption = 'O Q S1 T';
        }
        field(11; "O R S1"; Text[50])
        {
            Caption = 'O R S1 T';
        }
        field(12; "O R Q"; Text[50])
        {
            Caption = 'O R Q T';
        }
        field(13; "O S1 S2"; Text[50])
        {
            Caption = 'O S1 S2 T';
        }
        field(14; "O S2 R"; Text[50])
        {
            Caption = 'O S2 R T';
        }
        field(15; "O XM R"; Text[50])
        {
            Caption = 'O XM R T';
        }
        field(16; "O XM S1"; Text[50])
        {
            Caption = 'O XM S1 T';
        }
        field(17; "O XM S2"; Text[50])
        {
            Caption = 'O XM S2 T';
        }
        field(18; "O All"; Text[50])
        {
            Caption = 'O All T';
        }
        field(19; "O ML"; Text[50])
        {
            CaptionML = ENU = 'O ML T ENU', ENG = 'O ML T ENG', DEU = 'O ML T DEU', DES = 'O ML T DES';
        }
        field(20; "A Unit"; Text[50])
        {
            Caption = 'A Unit T';
        }
        field(21; "A Dan"; Text[50])
        {
            Caption = 'A Dan T';
        }
        field(22; "A Base"; Text[50])
        {
            Caption = 'A Base T';
        }
        field(23; "A Two"; Text[50])
        {
            Caption = 'A Two T';
        }
        field(24; "F English"; Text[50])
        {
            Caption = 'F English T';
        }
        field(25; "F German"; Text[50])
        {
            Caption = 'F German T';
        }
        field(26; "F Austrian"; Text[50])
        {
            Caption = 'F Austrian T';
        }
        field(27; "F Both German"; Text[50])
        {
            Caption = 'F Both German T';
        }
        field(28; "F Spanish"; Text[50])
        {
            Caption = 'F Spanish T';
        }
        field(29; "F Engl German"; Text[50])
        {
            Caption = 'F Engl German T';
        }
        field(30; "F Engl None"; Text[50]) { }
        field(31; "F Engl ML"; Text[50])
        {
            CaptionML = ENU = 'F Engl ML T ENU', FRA = 'F Engl ML T FRA';
        }
        // Translation units whose <source> is, or is not, the Caption (files of this app in en-US, da-DK, de-DE and de-AT).
        field(32; "W Good"; Text[50])
        {
            Caption = 'W Good T';
        }
        field(33; "W Old"; Text[50])
        {
            Caption = 'W Old T';
        }
        field(34; "W Case"; Text[50])
        {
            Caption = 'W Case T';
        }
        field(35; "W Space"; Text[50])
        {
            Caption = 'W Space T';
        }
        field(36; "W Name"; Text[50])
        {
            Caption = 'W Name T';
        }
        field(37; "W Missing"; Text[50])
        {
            Caption = 'W Missing T';
        }
        field(38; "W None"; Text[50]) { }
        field(39; "W Empty"; Text[50])
        {
            Caption = '';
        }
        field(40; "W Old Dan"; Text[50])
        {
            Caption = 'W Old Dan T';
        }
        field(41; "W Old Engl"; Text[50])
        {
            Caption = 'W Old Engl T';
        }
        field(42; "W Old Austr"; Text[50])
        {
            Caption = 'W Old Austr T';
        }
        field(43; "W Ext Old"; Text[50])
        {
            Caption = 'W Ext Old T';
        }
        field(44; "W Ext Falls"; Text[50])
        {
            Caption = 'W Ext Falls T';
        }
        field(45; "W Ext Good"; Text[50])
        {
            Caption = 'W Ext Good T';
        }
        field(46; "W Ext None"; Text[50]) { }
    }
    keys
    {
        key(PK; "S Key") { Clustered = true; }
    }
}

tableextension 62026 "LT TX QFE Own" extends "LT TX QFE Src"
{
    fields
    {
        modify("W Ext Old")
        {
            Caption = 'W Ext Old E';
        }
        modify("W Ext Falls")
        {
            Caption = 'W Ext Falls E';
        }
        modify("W Ext Good")
        {
            Caption = 'W Ext Good E';
        }
        modify("W Ext None")
        {
            Caption = 'W Ext None E';
        }
    }
}
