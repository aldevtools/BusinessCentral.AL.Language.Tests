// Fixture of tests/al-language/objects/query/general/LTQFECaptionSetters.Codeunit.al (query column captions, al-runner issue 7401).

tableextension 62030 "LT TX S2 QFE" extends "LT TX QFE Src"
{
    fields
    {
        modify("O S1 S2")
        {
            Caption = 'O S1 S2 S2';
        }
        modify("O S2 R")
        {
            Caption = 'O S2 R S2';
        }
        modify("O XM S2")
        {
            Caption = 'O XM S2 S2';
        }
        modify("O All")
        {
            Caption = 'O All S2';
        }
        modify("O ML")
        {
            CaptionML = ENU = 'O ML S2 ENU';
        }
        modify("A Unit")
        {
            CaptionML = DEU = 'A Unit S2 DEU';
        }
        modify("A Dan")
        {
            CaptionML = DAN = 'A Dan S2 DAN';
        }
    }
}
