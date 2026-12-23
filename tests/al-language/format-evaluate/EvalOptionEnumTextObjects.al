// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: own objects 80791-80835 (LT OEM ...)
// Probe: from al-runner issue 9468 (Evaluate of a text into Option and Enum targets, shapes beyond EvalOptionBlankCaptions.al). Each test reads the texts
//   '', ' ', two blanks, a TAB, 'xyz', member names (also in lower case), captions and ordinals (members, the count, 99 and -1) into the target, once with
//   the result used and once as a statement, each without a format number and with format number 9. Per text it records the return value, the ordinal
//   after the call, Format of the result without and with format 9 (used form), and the error text and code with the ordinal after the call (statement
//   form). The start value is the last non-blank member, so a kept value shows.
//   Objects of the probes in EvalOptionTextForms.al, EvalEnumVarTextForms.al, EvalEnumFieldTextForms.al and EvalOptionEnumFieldRefTextForms.al: one temporary table with Option fields (OptionCaption and OptionCaptionML) and Enum fields, and the enums and enumextensions they use.
// Facts: see the Expect lines. BC 27.5, 28.5 and 29.0 gave identical values for every cell, so there is no version guard.
// BC versions: 27+ (tested by the corpus CI matrix)

table 80791 "LT OEM Row"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(11; OCap3; Option)
        {
            OptionMembers = Alpha,Beta,Gamma;
            OptionCaption = 'Alpha cap,Beta cap,Gamma cap';
        }
        field(12; OEq1; Option)
        {
            OptionMembers = Alpha;
            OptionCaption = 'Alpha';
        }
        field(13; OEq2; Option)
        {
            OptionMembers = Alpha,Beta;
            OptionCaption = 'Alpha,Beta';
        }
        field(14; OEq3; Option)
        {
            OptionMembers = Alpha,Beta,Gamma;
            OptionCaption = 'Alpha,Beta,Gamma';
        }
        field(15; OOneTwo; Option)
        {
            OptionMembers = One,Two;
            OptionCaption = 'One,Two';
        }
        field(16; OReporter; Option)
        {
            OptionMembers = First,Second,Third,,,Skip;
            OptionCaption = 'First one,Second one,Third one,,,Skip it';
        }
        field(17; OReporterML; Option)
        {
            OptionMembers = First,Second,Third,,,Skip;
            OptionCaptionML = ENU = 'First one,Second one,Third one,,,Skip it';
        }
        field(18; OFirstEmpty; Option)
        {
            OptionMembers = "",A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(19; OEmptyNamedCap; Option)
        {
            OptionMembers = "",A,B;
            OptionCaption = 'Blank0,A cap,B cap';
        }
        field(20; OSpaceEmptyCap; Option)
        {
            OptionMembers = " ",A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(21; ONamedEmptyCap; Option)
        {
            OptionMembers = None,A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(22; ONamedSpaceCapMid; Option)
        {
            OptionMembers = A,None,B;
            OptionCaption = 'A cap, ,B cap';
        }
        field(23; OEmptySpaceCapMid; Option)
        {
            OptionMembers = A,"",B;
            OptionCaption = 'A cap, ,B cap';
        }
        field(24; OMixNoneEmpty; Option)
        {
            OptionMembers = None,"",B;
            OptionCaption = ',Blank1,B cap';
        }
        field(25; OMixEmptyNone; Option)
        {
            OptionMembers = "",None,B;
            OptionCaption = ',,B cap';
        }
        field(26; EPlain; Enum "LT OEM Enum Plain") { }
        field(27; ESpaceThenEmpty; Enum "LT OEM Enum SpaceThenEmpty") { }
        field(28; EEmptyThenSpace; Enum "LT OEM Enum EmptyThenSpace") { }
        field(29; ESpaceMid; Enum "LT OEM Enum SpaceMid") { }
        field(30; ELast; Enum "LT OEM Enum Last") { }
        field(31; EMany3; Enum "LT OEM Enum Many3") { }
        field(32; EMany4; Enum "LT OEM Enum Many4") { }
        field(33; ERev1; Enum "LT OEM Enum Rev1") { }
        field(34; ERev2; Enum "LT OEM Enum Rev2") { }
        field(35; EX10; Enum "LT OEM Enum X10") { }
        field(36; EX11; Enum "LT OEM Enum X11") { }
        field(37; EX12; Enum "LT OEM Enum X12") { }
        field(38; EX1; Enum "LT OEM Enum X1") { }
        field(39; EX2; Enum "LT OEM Enum X2") { }
        field(40; EX3; Enum "LT OEM Enum X3") { }
        field(41; EX4; Enum "LT OEM Enum X4") { }
        field(42; EX5; Enum "LT OEM Enum X5") { }
        field(43; EX6; Enum "LT OEM Enum X6") { }
        field(44; EX7; Enum "LT OEM Enum X7") { }
        field(45; EX8; Enum "LT OEM Enum X8") { }
        field(46; EX9; Enum "LT OEM Enum X9") { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

enum 80792 "LT OEM Enum Plain"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(5; Beta) { Caption = 'Beta cap'; }
    value(10; Gamma) { Caption = 'Gamma cap'; }
}

enum 80793 "LT OEM Enum SpaceThenEmpty"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; N1) { Caption = ' '; }
    value(2; N2) { Caption = ''; }
    value(3; Beta) { Caption = 'Beta cap'; }
}

enum 80794 "LT OEM Enum EmptyThenSpace"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; N1) { Caption = ''; }
    value(2; N2) { Caption = ' '; }
    value(3; Beta) { Caption = 'Beta cap'; }
}

enum 80795 "LT OEM Enum SpaceMid"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; None) { Caption = ' '; }
    value(2; Beta) { Caption = 'Beta cap'; }
}

enum 80796 "LT OEM Enum Last"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(5; Beta) { Caption = 'Beta cap'; }
    value(10; Blank) { Caption = ''; }
}

enum 80797 "LT OEM Enum Many3"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; N1) { Caption = ''; }
    value(2; N2) { Caption = ' '; }
    value(3; N3) { Caption = ''; }
    value(4; Beta) { Caption = 'Beta cap'; }
}

enum 80798 "LT OEM Enum Many4"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; N1) { Caption = ''; }
    value(2; N2) { Caption = ' '; }
    value(3; N3) { Caption = '  '; }
    value(4; N4) { Caption = ''; }
    value(5; Beta) { Caption = 'Beta cap'; }
}

enum 80799 "LT OEM Enum Rev1"
{
    Extensible = false;

    value(10; RevA) { Caption = ''; }
    value(5; RevB) { Caption = ' '; }
    value(1; RevC) { Caption = 'Rev cap'; }
}

enum 80800 "LT OEM Enum Rev2"
{
    Extensible = false;

    value(10; RevA) { Caption = ' '; }
    value(5; RevB) { Caption = ''; }
    value(1; RevC) { Caption = 'Rev cap'; }
}

enum 80801 "LT OEM Enum X10"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80802 "LT OEM Ext X10 1" extends "LT OEM Enum X10"
{
    value(50; ExtE) { Caption = ''; }
}

enumextension 80803 "LT OEM Ext X10 2" extends "LT OEM Enum X10"
{
    value(20; ExtS) { Caption = ' '; }
}

enum 80804 "LT OEM Enum X11"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80805 "LT OEM Ext X11 1" extends "LT OEM Enum X11"
{
    value(50; ExtS) { Caption = ' '; }
}

enumextension 80806 "LT OEM Ext X11 2" extends "LT OEM Enum X11"
{
    value(20; ExtE) { Caption = ''; }
}

enum 80807 "LT OEM Enum X12"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(5; Blank0) { Caption = ' '; }
    value(9; Beta) { Caption = 'Beta cap'; }
}

enumextension 80808 "LT OEM Ext X12 1" extends "LT OEM Enum X12"
{
    value(2; ExtE) { Caption = ''; }
}

enum 80809 "LT OEM Enum X1"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80810 "LT OEM Ext X1 1" extends "LT OEM Enum X1"
{
    value(10; ExtE) { Caption = ''; }
}

enum 80811 "LT OEM Enum X2"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80812 "LT OEM Ext X2 1" extends "LT OEM Enum X2"
{
    value(10; ExtS) { Caption = ' '; }
}

enum 80813 "LT OEM Enum X3"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80814 "LT OEM Ext X3 1" extends "LT OEM Enum X3"
{
    value(10; ExtE) { Caption = ''; }
}

enumextension 80815 "LT OEM Ext X3 2" extends "LT OEM Enum X3"
{
    value(20; ExtS) { Caption = ' '; }
}

enum 80816 "LT OEM Enum X4"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80817 "LT OEM Ext X4 1" extends "LT OEM Enum X4"
{
    value(10; ExtS) { Caption = ' '; }
}

enumextension 80818 "LT OEM Ext X4 2" extends "LT OEM Enum X4"
{
    value(20; ExtE) { Caption = ''; }
}

enum 80819 "LT OEM Enum X5"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80820 "LT OEM Ext X5 1" extends "LT OEM Enum X5"
{
    value(10; ExtE1) { Caption = ''; }
}

enumextension 80821 "LT OEM Ext X5 2" extends "LT OEM Enum X5"
{
    value(20; ExtS1) { Caption = ' '; }
}

enumextension 80822 "LT OEM Ext X5 3" extends "LT OEM Enum X5"
{
    value(30; ExtE2) { Caption = ''; }
}

enumextension 80823 "LT OEM Ext X5 4" extends "LT OEM Enum X5"
{
    value(40; ExtS2) { Caption = ' '; }
}

enum 80824 "LT OEM Enum X6"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Blank0) { Caption = ' '; }
    value(2; Beta) { Caption = 'Beta cap'; }
}

enumextension 80825 "LT OEM Ext X6 1" extends "LT OEM Enum X6"
{
    value(10; ExtE) { Caption = ''; }
}

enum 80826 "LT OEM Enum X7"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Blank0) { Caption = ''; }
    value(2; Beta) { Caption = 'Beta cap'; }
}

enumextension 80827 "LT OEM Ext X7 1" extends "LT OEM Enum X7"
{
    value(10; ExtS) { Caption = ' '; }
}

enum 80828 "LT OEM Enum X8"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80829 "LT OEM Ext X8 1" extends "LT OEM Enum X8"
{
    value(10; ExtN) { Caption = 'Ext cap'; }
}

enum 80830 "LT OEM Enum X9"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; Beta) { Caption = 'Beta cap'; }
}

enumextension 80831 "LT OEM Ext X9 1" extends "LT OEM Enum X9"
{
    value(10; ExtE) { Caption = ''; }
    value(20; ExtS) { Caption = ' '; }
}
