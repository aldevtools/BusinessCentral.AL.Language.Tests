// Fixture of tests/al-language/objects/query/general/LTQFECaptionSetters.Codeunit.al (query column captions, al-runner issue 7401).

tableextension 62031 "LT QFE Union XApp C" extends Union
{
    fields
    {
        field(62031; "C Unit"; Text[50])
        {
            Caption = 'C Unit C';
        }
        field(62032; "C Changed"; Text[50])
        {
            Caption = 'C Changed C';
        }
        field(62033; "C Changed Unit"; Text[50])
        {
            Caption = 'C Changed Unit C';
        }
    }
}
