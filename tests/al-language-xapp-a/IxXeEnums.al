// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: none (app A of the cross-app enum probe tests/al-language/codeunits/interfaces/IxEnumCrossApp.al)
// Facts: the interfaces, the default and unknown-value codeunits and the enums of the cross-app enum probe (al-runner issue 10156,
//   runner pull request 10163): the layout of System Application's "Email Connector" (enum and interfaces in one app, the
//   enumextension values and their codeunits in another). The enumextensions are in cross-app fixture B and in the test app.
// Probe: measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29
interface "LT XE IBase"
{
    procedure Base(): Text;
}

interface "LT XE IDer" extends "LT XE IBase"
{
    procedure Der(): Text;
}

interface "LT XE IOther"
{
    procedure Other(): Text;
}

codeunit 93960 "LT XE CBaseD" implements "LT XE IBase"
{
    procedure Base(): Text
    begin
        exit('cbased.base');
    end;
}

codeunit 93961 "LT XE CDerD" implements "LT XE IDer"
{
    procedure Base(): Text
    begin
        exit('cderd.base');
    end;

    procedure Der(): Text
    begin
        exit('cderd.der');
    end;
}

codeunit 93962 "LT XE COtherD" implements "LT XE IOther"
{
    procedure Other(): Text
    begin
        exit('cotherd.other');
    end;
}

codeunit 93963 "LT XE CBaseU" implements "LT XE IBase"
{
    procedure Base(): Text
    begin
        exit('cbaseu.base');
    end;
}

codeunit 93964 "LT XE CDerU" implements "LT XE IDer"
{
    procedure Base(): Text
    begin
        exit('cderu.base');
    end;

    procedure Der(): Text
    begin
        exit('cderu.der');
    end;
}

codeunit 93965 "LT XE COtherU" implements "LT XE IOther"
{
    procedure Other(): Text
    begin
        exit('cotheru.other');
    end;
}

codeunit 93966 "LT XE CBaseV" implements "LT XE IBase"
{
    procedure Base(): Text
    begin
        exit('cbasev.base');
    end;
}

codeunit 93967 "LT XE CDerV" implements "LT XE IDer"
{
    procedure Base(): Text
    begin
        exit('cderv.base');
    end;

    procedure Der(): Text
    begin
        exit('cderv.der');
    end;
}

codeunit 93968 "LT XE COtherV" implements "LT XE IOther"
{
    procedure Other(): Text
    begin
        exit('cotherv.other');
    end;
}

// Plain: lists all three, DefaultImplementation of the unrelated and the derived interface (Email Connector), no values here.
enum 93960 "LT XE Plain" implements "LT XE IBase", "LT XE IDer", "LT XE IOther"
{
    Extensible = true;
    DefaultImplementation = "LT XE IOther" = "LT XE COtherD", "LT XE IDer" = "LT XE CDerD";
}

// PlainDefAll: DefaultImplementation of all three interfaces.
enum 93961 "LT XE PlainDefAll" implements "LT XE IBase", "LT XE IDer", "LT XE IOther"
{
    Extensible = true;
    DefaultImplementation = "LT XE IBase" = "LT XE CBaseD", "LT XE IDer" = "LT XE CDerD", "LT XE IOther" = "LT XE COtherD";
}

// Unk: UnknownValueImplementation of the derived and the unrelated interface, one value of its own.
enum 93962 "LT XE Unk" implements "LT XE IBase", "LT XE IDer", "LT XE IOther"
{
    Extensible = true;
    UnknownValueImplementation = "LT XE IOther" = "LT XE COtherU", "LT XE IDer" = "LT XE CDerU";

    value(93960; ValA)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseV", "LT XE IDer" = "LT XE CDerV", "LT XE IOther" = "LT XE COtherV";
    }
}

// UnkBase: UnknownValueImplementation of the base interface itself.
enum 93963 "LT XE UnkBase" implements "LT XE IBase", "LT XE IDer"
{
    Extensible = true;
    UnknownValueImplementation = "LT XE IBase" = "LT XE CBaseU";
}

// UnkBaseDer: UnknownValueImplementation of the base and the derived interface.
enum 93964 "LT XE UnkBaseDer" implements "LT XE IBase", "LT XE IDer"
{
    Extensible = true;
    UnknownValueImplementation = "LT XE IBase" = "LT XE CBaseU", "LT XE IDer" = "LT XE CDerU";
}

// DefUnk: UnknownValueImplementation of the base interface and DefaultImplementation of the other two.
enum 93965 "LT XE DefUnk" implements "LT XE IBase", "LT XE IDer", "LT XE IOther"
{
    Extensible = true;
    DefaultImplementation = "LT XE IOther" = "LT XE COtherD", "LT XE IDer" = "LT XE CDerD";
    UnknownValueImplementation = "LT XE IBase" = "LT XE CBaseU";
}
