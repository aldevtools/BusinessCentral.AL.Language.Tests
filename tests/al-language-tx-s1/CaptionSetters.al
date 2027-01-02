// Fixture of tests/al-language/objects/query/general/LTQFECaptionSetters.Codeunit.al (query column captions, al-runner issue 7401).

tableextension 62029 "LT TX S1 QFE" extends "LT TX QFE Src"
{
    fields
    {
        modify("O Q S1")
        {
            Caption = 'O Q S1 S1';
        }
        modify("O R S1")
        {
            Caption = 'O R S1 S1';
        }
        modify("O S1 S2")
        {
            Caption = 'O S1 S2 S1';
        }
        modify("O XM S1")
        {
            Caption = 'O XM S1 S1';
        }
        modify("O All")
        {
            Caption = 'O All S1';
        }
        modify("O ML")
        {
            CaptionML = DEU = 'O ML S1 DEU', DAN = 'O ML S1 DAN';
        }
        modify("A Unit")
        {
            Caption = 'A Unit S1';
        }
        modify("A Dan")
        {
            Caption = 'A Dan S1';
        }
        modify("A Base")
        {
            CaptionML = DEU = 'A Base S1 DEU';
        }
        modify("A Two")
        {
            Caption = 'A Two S1';
        }
    }
}
