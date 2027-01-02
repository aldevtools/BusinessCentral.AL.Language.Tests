// Fixture of tests/al-language/objects/query/general/LTQFECaptionSetters.Codeunit.al (query column captions, al-runner issue 7401).

tableextension 62028 "LT TX Q QFE" extends "LT TX QFE Src"
{
    fields
    {
        modify("O Q S1")
        {
            Caption = 'O Q S1 Q';
        }
        modify("O R Q")
        {
            Caption = 'O R Q Q';
        }
        modify("O All")
        {
            Caption = 'O All Q';
        }
        modify("O ML")
        {
            CaptionML = DEU = 'O ML Q DEU', FRA = 'O ML Q FRA';
        }
    }
}
