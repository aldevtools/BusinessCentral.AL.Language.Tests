// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: "LT OC Base" (AL Language XApp C); Translations/AL Language Coverage Tests.da-DK.xlf and .en-US.xlf
//   (each target is the source with the prefix "da " or "en ").
// BC versions: 27+

table 83075 "LT OC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Txt; Text[100]) { }
        field(10; P; Option)
        {
            Caption = 'P Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'P Draft,P Posted';
        }
        field(11; F; Option)
        {
            Caption = 'F Field';
            OptionMembers = Draft,Posted,Closed;
            OptionCaption = 'F Draft,F Posted';
        }
        field(12; Mo; Option)
        {
            Caption = 'Mo Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'Mo A,Mo B,Mo C';
        }
        field(13; B; Option)
        {
            Caption = 'B Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'B Draft,';
        }
        field(14; No; Option)
        {
            Caption = 'No Field';
            OptionMembers = Draft,Posted;
        }
        field(15; Md; Option)
        {
            Caption = 'Md Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'Md Draft,Md Posted';
        }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

tableextension 83076 "LT OC Row Ext" extends "LT OC Row"
{
    fields
    {
        field(83076; XP; Option)
        {
            Caption = 'XP Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'XP Draft,XP Posted';
        }
        modify(Md)
        {
            OptionCaption = 'MdMod Draft,MdMod Posted';
        }
    }
}

tableextension 83077 "LT OC Base Ext" extends "LT OC Base"
{
    fields
    {
        field(83077; YP; Option)
        {
            Caption = 'YP Field';
            OptionMembers = Draft,Posted;
            OptionCaption = 'YP Draft,YP Posted';
        }
        modify(Md)
        {
            OptionCaption = 'NMdMod Draft,NMdMod Posted';
        }
    }
}
