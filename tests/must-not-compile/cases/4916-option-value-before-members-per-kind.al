// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// The control of 4658 (al-runner issue 10375): its objects, each with the late property moved before its first member; the key's and the enum value's ObsoleteState stay in their own body. Each of the 19 values gives AL0169: TestType in codeunits C1 and C2, ObsoleteState in tables T1 and T2 and T2's key, AllowInCustomizations in table extensions TX1 and TX2, ObsoleteState in page extensions PX1 and PX2, page customization PC1 and reports R1 and R2, Encoding in xmlports X1 and X2, ReadState in queries Q1 and Q2, ObsoleteState in enum E1, its value and interface I1.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0169 text ends at 'is not valid', so the case holds the start the three share.
table 51920 "MNC LP4916 T0"
{
    fields
    {
        field(1; F; Integer) { }
    }
}

page 51921 "MNC LP4916 P0"
{
}

codeunit 51922 "MNC LP4916 C1"
{
    TestType = Sideways;

    var
        X: Integer;
}

codeunit 51923 "MNC LP4916 C2"
{
    TestType = Sideways;

    procedure P()
    begin
    end;
}

table 51924 "MNC LP4916 T1"
{
    ObsoleteState = Sideways;

    fields
    {
        field(1; F; Integer) { }
    }

    var
        X: Integer;
}

table 51925 "MNC LP4916 T2"
{
    ObsoleteState = Sideways;

    fields
    {
        field(1; F; Integer) { }
    }

    keys
    {
        key(K; F)
        {
            ObsoleteState = Sideways;
        }
    }
}

tableextension 51926 "MNC LP4916 TX1" extends "MNC LP4916 T0"
{
    AllowInCustomizations = Sideways;

    var
        X: Integer;
}

tableextension 51927 "MNC LP4916 TX2" extends "MNC LP4916 T0"
{
    AllowInCustomizations = Sideways;

    fields
    {
        field(2; G; Integer) { }
    }
}

pageextension 51928 "MNC LP4916 PX1" extends "MNC LP4916 P0"
{
    ObsoleteState = Sideways;

    var
        X: Integer;
}

pageextension 51929 "MNC LP4916 PX2" extends "MNC LP4916 P0"
{
    ObsoleteState = Sideways;

    layout
    {
    }
}

pagecustomization "MNC LP4916 PC1" customizes "MNC LP4916 P0"
{
    ObsoleteState = Sideways;

    layout
    {
    }
}

report 51930 "MNC LP4916 R1"
{
    ObsoleteState = Sideways;

    var
        X: Integer;
}

report 51931 "MNC LP4916 R2"
{
    ObsoleteState = Sideways;

    dataset
    {
        dataitem(D; "MNC LP4916 T0") { }
    }
}

xmlport 51932 "MNC LP4916 X1"
{
    Encoding = Sideways;

    schema
    {
        textelement(Root) { }
    }

    var
        X: Integer;
}

xmlport 51933 "MNC LP4916 X2"
{
    Encoding = Sideways;

    schema
    {
        textelement(Root) { }
    }
}

query 51934 "MNC LP4916 Q1"
{
    ReadState = Sideways;

    elements
    {
        dataitem(D; "MNC LP4916 T0")
        {
            column(F; F) { }
        }
    }

    var
        X: Integer;
}

query 51935 "MNC LP4916 Q2"
{
    ReadState = Sideways;

    elements
    {
        dataitem(D; "MNC LP4916 T0")
        {
            column(F; F) { }
        }
    }
}

enum 51936 "MNC LP4916 E1"
{
    ObsoleteState = Sideways;

    value(0; A) { }

    value(1; B)
    {
        ObsoleteState = Sideways;
    }
}

interface "MNC LP4916 I1"
{
    ObsoleteState = Sideways;

    procedure P();
}
