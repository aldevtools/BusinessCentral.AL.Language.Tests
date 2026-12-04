// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: cross-app fixture A (tests/al-language-xapp-a/IxXeEnums.al)
// Facts: the enumextensions and their codeunits of the cross-app enum probe (tests/al-language/codeunits/interfaces/IxEnumCrossApp.al):
//   values that name the base interface, the derived interface and the unrelated interface of an enum of app A, only the base and the
//   derived interface, or only the base interface.
// Probe: measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29
codeunit 93980 "LT XE CBaseB" implements "LT XE IBase"
{
    procedure Base(): Text
    begin
        exit('cbaseb.base');
    end;
}

codeunit 93981 "LT XE CDerB" implements "LT XE IDer"
{
    procedure Base(): Text
    begin
        exit('cderb.base');
    end;

    procedure Der(): Text
    begin
        exit('cderb.der');
    end;
}

codeunit 93982 "LT XE COtherB" implements "LT XE IOther"
{
    procedure Other(): Text
    begin
        exit('cotherb.other');
    end;
}

enumextension 93980 "LT XE Plain Ext B" extends "LT XE Plain"
{
    value(93980; BAll)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB", "LT XE IDer" = "LT XE CDerB", "LT XE IOther" = "LT XE COtherB";
    }
    value(93981; BNoOther)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB", "LT XE IDer" = "LT XE CDerB";
    }
    value(93982; BBaseOnly)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB";
    }
}

enumextension 93981 "LT XE PlainDefAll Ext B" extends "LT XE PlainDefAll"
{
    value(93980; BBaseOnly)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB";
    }
}

enumextension 93982 "LT XE Unk Ext B" extends "LT XE Unk"
{
    value(93980; BAll)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB", "LT XE IDer" = "LT XE CDerB", "LT XE IOther" = "LT XE COtherB";
    }
}

enumextension 93983 "LT XE UnkBase Ext B" extends "LT XE UnkBase"
{
    value(93980; BBaseDer)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB", "LT XE IDer" = "LT XE CDerB";
    }
}

enumextension 93984 "LT XE UnkBaseDer Ext B" extends "LT XE UnkBaseDer"
{
    value(93980; BBaseDer)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB", "LT XE IDer" = "LT XE CDerB";
    }
}

enumextension 93985 "LT XE DefUnk Ext B" extends "LT XE DefUnk"
{
    value(93980; BBaseOnly)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseB";
    }
}
