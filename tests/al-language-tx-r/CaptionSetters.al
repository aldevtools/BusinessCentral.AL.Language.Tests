// Fixture of tests/al-language/objects/query/general/LTQFECaptionSetters.Codeunit.al (query column captions, al-runner issue 7401).

tableextension 62027 "LT TX R QFE" extends "LT TX QFE Src"
{
    fields
    {
        modify("O R S1")
        {
            Caption = 'O R S1 R';
        }
        modify("O R Q")
        {
            Caption = 'O R Q R';
        }
        modify("O S2 R")
        {
            Caption = 'O S2 R R';
        }
        modify("O XM R")
        {
            Caption = 'O XM R R';
        }
        modify("O All")
        {
            Caption = 'O All R';
        }
    }
}
