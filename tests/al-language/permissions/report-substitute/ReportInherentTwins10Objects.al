// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: own objects (the reports of round 10 and their layout files reports/LtRitT10R<id>.rdlc, one copy for each report)
// Probe: runner PR 10501, round 10, the fixtures of ReportInherentTwins10Tests.al. Families of four reports (N without a property, X InherentPermissions = X, E InherentEntitlements = X, B both) with the same dataset and triggers.

// local object: the log of the round 10 reports; a SingleInstance codeunit survives the rollback of an asserterror
codeunit 90006 "LT RIT T10 Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Tag: Text)
    begin
        Entries += Tag + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// local object: the switch that makes the OnPreReport of the round 10 reports raise (SingleInstance, so that it survives an asserterror)
codeunit 90137 "LT RIT T10 Switch"
{
    SingleInstance = true;

    var
        FailNow: Boolean;

    procedure SetFail(Value: Boolean)
    begin
        FailNow := Value;
    end;

    procedure Fail(): Boolean
    begin
        exit(FailNow);
    end;
}

// local object: the rows that the round 10 datasets read, seeded by the test before each call
table 90005 "LT RIT T10 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Val; Text[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: round 10, family G1S1RN; twin without Inherent properties
report 90008 "LT RIT T10 G1S1RN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90008.rdlc';
        }
    }
}

// local object: round 10, family G1S1RN; InherentPermissions = X
report 90009 "LT RIT T10 G1S1RN X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90009.rdlc';
        }
    }
}

// local object: round 10, family G1S1RN; InherentEntitlements = X
report 90010 "LT RIT T10 G1S1RN E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90010.rdlc';
        }
    }
}

// local object: round 10, family G1S1RN; both properties
report 90011 "LT RIT T10 G1S1RN B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90011.rdlc';
        }
    }
}

// local object: round 10, family G1S1LP; twin without Inherent properties
report 90012 "LT RIT T10 G1S1LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90012.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S1LP; InherentPermissions = X
report 90013 "LT RIT T10 G1S1LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90013.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S1LP; InherentEntitlements = X
report 90014 "LT RIT T10 G1S1LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90014.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S1LP; both properties
report 90015 "LT RIT T10 G1S1LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90015.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S2RN; twin without Inherent properties
report 90016 "LT RIT T10 G1S2RN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90016.rdlc';
        }
    }
}

// local object: round 10, family G1S2RN; InherentPermissions = X
report 90017 "LT RIT T10 G1S2RN X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90017.rdlc';
        }
    }
}

// local object: round 10, family G1S2RN; InherentEntitlements = X
report 90018 "LT RIT T10 G1S2RN E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90018.rdlc';
        }
    }
}

// local object: round 10, family G1S2RN; both properties
report 90019 "LT RIT T10 G1S2RN B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90019.rdlc';
        }
    }
}

// local object: round 10, family G1S2LP; twin without Inherent properties
report 90025 "LT RIT T10 G1S2LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90025.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }
}

// local object: round 10, family G1S2LP; InherentPermissions = X
report 90026 "LT RIT T10 G1S2LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90026.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }
}

// local object: round 10, family G1S2LP; InherentEntitlements = X
report 90027 "LT RIT T10 G1S2LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90027.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }
}

// local object: round 10, family G1S2LP; both properties
report 90028 "LT RIT T10 G1S2LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90028.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(1));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(2));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where(Grp = const(3));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
    }
}

// local object: round 10, family G1S3RN; twin without Inherent properties
report 90029 "LT RIT T10 G1S3RN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90029.rdlc';
        }
    }
}

// local object: round 10, family G1S3RN; InherentPermissions = X
report 90030 "LT RIT T10 G1S3RN X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90030.rdlc';
        }
    }
}

// local object: round 10, family G1S3RN; InherentEntitlements = X
report 90031 "LT RIT T10 G1S3RN E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90031.rdlc';
        }
    }
}

// local object: round 10, family G1S3RN; both properties
report 90032 "LT RIT T10 G1S3RN B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90032.rdlc';
        }
    }
}

// local object: round 10, family G1S3LP; twin without Inherent properties
report 90033 "LT RIT T10 G1S3LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90033.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }
}

// local object: round 10, family G1S3LP; InherentPermissions = X
report 90034 "LT RIT T10 G1S3LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90034.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }
}

// local object: round 10, family G1S3LP; InherentEntitlements = X
report 90035 "LT RIT T10 G1S3LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90035.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }
}

// local object: round 10, family G1S3LP; both properties
report 90036 "LT RIT T10 G1S3LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90036.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(2 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
        dataitem(C; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(5 .. 6));
            column(CNo; "No.") { }
            column(CVal; Val) { }
        }
        dataitem(D; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(1));
            column(DNo; "No.") { }
            column(DVal; Val) { }
        }
        dataitem(E; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = const(3));
            column(ENo; "No.") { }
            column(EVal; Val) { }
        }
    }
}

// local object: round 10, family G1S4RN; twin without Inherent properties
report 90037 "LT RIT T10 G1S4RN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90037.rdlc';
        }
    }
}

// local object: round 10, family G1S4RN; InherentPermissions = X
report 90038 "LT RIT T10 G1S4RN X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90038.rdlc';
        }
    }
}

// local object: round 10, family G1S4RN; InherentEntitlements = X
report 90039 "LT RIT T10 G1S4RN E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90039.rdlc';
        }
    }
}

// local object: round 10, family G1S4RN; both properties
report 90044 "LT RIT T10 G1S4RN B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90044.rdlc';
        }
    }
}

// local object: round 10, family G1S4LP; twin without Inherent properties
report 90045 "LT RIT T10 G1S4LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90045.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G1S4LP; InherentPermissions = X
report 90046 "LT RIT T10 G1S4LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90046.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G1S4LP; InherentEntitlements = X
report 90047 "LT RIT T10 G1S4LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90047.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G1S4LP; both properties
report 90048 "LT RIT T10 G1S4LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90048.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(CNo; "No.") { }
                column(CVal; Val) { }

                dataitem(G; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = C;
                    DataItemLink = "No." = field("No.");
                    column(GNo; "No.") { }
                    column(GVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G1S5RN; twin without Inherent properties
report 90049 "LT RIT T10 G1S5RN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90049.rdlc';
        }
    }
}

// local object: round 10, family G1S5RN; InherentPermissions = X
report 90050 "LT RIT T10 G1S5RN X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90050.rdlc';
        }
    }
}

// local object: round 10, family G1S5RN; InherentEntitlements = X
report 90051 "LT RIT T10 G1S5RN E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90051.rdlc';
        }
    }
}

// local object: round 10, family G1S5RN; both properties
report 90052 "LT RIT T10 G1S5RN B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90052.rdlc';
        }
    }
}

// local object: round 10, family G1S5LP; twin without Inherent properties
report 90053 "LT RIT T10 G1S5LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90053.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }
}

// local object: round 10, family G1S5LP; InherentPermissions = X
report 90054 "LT RIT T10 G1S5LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90054.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }
}

// local object: round 10, family G1S5LP; InherentEntitlements = X
report 90055 "LT RIT T10 G1S5LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90055.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }
}

// local object: round 10, family G1S5LP; both properties
report 90056 "LT RIT T10 G1S5LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90056.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(Q; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(QNo; "No.") { }
                column(QVal; Val) { }

                dataitem(R; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = Q;
                    DataItemLink = "No." = field("No.");
                    column(RNo; "No.") { }
                    column(RVal; Val) { }

                    dataitem(S; "LT RIT T10 Row")
                    {
                        DataItemTableView = sorting("No.");
                        DataItemLinkReference = R;
                        DataItemLink = "No." = field("No.");
                        column(SNo; "No.") { }
                        column(SVal; Val) { }

                        dataitem(T; "LT RIT T10 Row")
                        {
                            DataItemTableView = sorting("No.");
                            DataItemLinkReference = S;
                            DataItemLink = "No." = field("No.");
                            column(TNo; "No.") { }
                            column(TVal; Val) { }
                        }
                    }
                }
            }
        }
    }
}

// local object: round 10, family G1S6LP; twin without Inherent properties
report 90057 "LT RIT T10 G1S6LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90057.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C1No; "No.") { }
                column(C1Val; Val) { }
            }

            dataitem(C2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C2No; "No.") { }
                column(C2Val; Val) { }
            }

            dataitem(C3; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 3));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(C3No; "No.") { }
                column(C3Val; Val) { }
            }

            dataitem(C4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C4No; "No.") { }
                column(C4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S6LP; InherentPermissions = X
report 90058 "LT RIT T10 G1S6LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90058.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C1No; "No.") { }
                column(C1Val; Val) { }
            }

            dataitem(C2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C2No; "No.") { }
                column(C2Val; Val) { }
            }

            dataitem(C3; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 3));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(C3No; "No.") { }
                column(C3Val; Val) { }
            }

            dataitem(C4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C4No; "No.") { }
                column(C4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S6LP; InherentEntitlements = X
report 90059 "LT RIT T10 G1S6LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90059.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C1No; "No.") { }
                column(C1Val; Val) { }
            }

            dataitem(C2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C2No; "No.") { }
                column(C2Val; Val) { }
            }

            dataitem(C3; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 3));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(C3No; "No.") { }
                column(C3Val; Val) { }
            }

            dataitem(C4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C4No; "No.") { }
                column(C4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S6LP; both properties
report 90068 "LT RIT T10 G1S6LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90068.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(C1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C1No; "No.") { }
                column(C1Val; Val) { }
            }

            dataitem(C2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C2No; "No.") { }
                column(C2Val; Val) { }
            }

            dataitem(C3; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 3));
                DataItemLinkReference = P;
                DataItemLink = Grp = field(Grp);
                column(C3No; "No.") { }
                column(C3Val; Val) { }
            }

            dataitem(C4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(C4No; "No.") { }
                column(C4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S7LP; twin without Inherent properties
report 90069 "LT RIT T10 G1S7LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90069.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }

            dataitem(N; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = A;
                DataItemLink = "No." = field("No.");
                column(NNo; "No.") { }
                column(NVal; Val) { }
            }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(3 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S7LP; InherentPermissions = X
report 90070 "LT RIT T10 G1S7LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90070.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }

            dataitem(N; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = A;
                DataItemLink = "No." = field("No.");
                column(NNo; "No.") { }
                column(NVal; Val) { }
            }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(3 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S7LP; InherentEntitlements = X
report 90071 "LT RIT T10 G1S7LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90071.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }

            dataitem(N; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = A;
                DataItemLink = "No." = field("No.");
                column(NNo; "No.") { }
                column(NVal; Val) { }
            }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(3 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S7LP; both properties
report 90072 "LT RIT T10 G1S7LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90072.rdlc';

    dataset
    {
        dataitem(A; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(ANo; "No.") { }
            column(AVal; Val) { }

            dataitem(N; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = A;
                DataItemLink = "No." = field("No.");
                column(NNo; "No.") { }
                column(NVal; Val) { }
            }
        }
        dataitem(B; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(3 .. 4));
            column(BNo; "No.") { }
            column(BVal; Val) { }
        }
    }
}

// local object: round 10, family G1S8RN; twin without Inherent properties
report 90073 "LT RIT T10 G1S8RN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90073.rdlc';
        }
    }
}

// local object: round 10, family G1S8RN; InherentPermissions = X
report 90074 "LT RIT T10 G1S8RN X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90074.rdlc';
        }
    }
}

// local object: round 10, family G1S8RN; InherentEntitlements = X
report 90075 "LT RIT T10 G1S8RN E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90075.rdlc';
        }
    }
}

// local object: round 10, family G1S8RN; both properties
report 90076 "LT RIT T10 G1S8RN B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90076.rdlc';
        }
    }
}

// local object: round 10, family G1S8LP; twin without Inherent properties
report 90077 "LT RIT T10 G1S8LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90077.rdlc';

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S8LP; InherentPermissions = X
report 90078 "LT RIT T10 G1S8LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90078.rdlc';

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S8LP; InherentEntitlements = X
report 90079 "LT RIT T10 G1S8LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90079.rdlc';

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S8LP; both properties
report 90089 "LT RIT T10 G1S8LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90089.rdlc';

    dataset
    {
        dataitem(Top1; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(Top1No; "No.") { }
            column(Top1Val; Val) { }

            dataitem(N1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top1;
                DataItemLink = "No." = field("No.");
                column(N1No; "No.") { }
                column(N1Val; Val) { }
            }

            dataitem(N2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
                DataItemLinkReference = Top1;
                DataItemLink = Grp = field(Grp);
                column(N2No; "No.") { }
                column(N2Val; Val) { }

                dataitem(N3; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    DataItemLinkReference = N2;
                    DataItemLink = "No." = field("No.");
                    column(N3No; "No.") { }
                    column(N3Val; Val) { }
                }
            }
        }
        dataitem(Top2; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(4 .. 5));
            column(Top2No; "No.") { }
            column(Top2Val; Val) { }

            dataitem(N4; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = Top2;
                DataItemLink = "No." = field("No.");
                column(N4No; "No.") { }
                column(N4Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S9LP; twin without Inherent properties
report 90090 "LT RIT T10 G1S9LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90090.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(T1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T1No; "No.") { }
                column(T1Val; Val) { }
            }

            dataitem(T2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T2No; "No.") { }
                column(T2Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S9LP; InherentPermissions = X
report 90091 "LT RIT T10 G1S9LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90091.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(T1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T1No; "No.") { }
                column(T1Val; Val) { }
            }

            dataitem(T2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T2No; "No.") { }
                column(T2Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S9LP; InherentEntitlements = X
report 90092 "LT RIT T10 G1S9LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90092.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(T1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T1No; "No.") { }
                column(T1Val; Val) { }
            }

            dataitem(T2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T2No; "No.") { }
                column(T2Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S9LP; both properties
report 90093 "LT RIT T10 G1S9LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90093.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(T1; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T1No; "No.") { }
                column(T1Val; Val) { }
            }

            dataitem(T2; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                UseTemporary = true;
                column(T2No; "No.") { }
                column(T2Val; Val) { }
            }
        }
    }
}

// local object: round 10, family G1S10LP; twin without Inherent properties
report 90094 "LT RIT T10 G1S10LP N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90094.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(L; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(LNo; "No.") { }
                column(LVal; Val) { }

                dataitem(T; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    UseTemporary = true;
                    column(TNo; "No.") { }
                    column(TVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G1S10LP; InherentPermissions = X
report 90095 "LT RIT T10 G1S10LP X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90095.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(L; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(LNo; "No.") { }
                column(LVal; Val) { }

                dataitem(T; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    UseTemporary = true;
                    column(TNo; "No.") { }
                    column(TVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G1S10LP; InherentEntitlements = X
report 90096 "LT RIT T10 G1S10LP E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90096.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(L; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(LNo; "No.") { }
                column(LVal; Val) { }

                dataitem(T; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    UseTemporary = true;
                    column(TNo; "No.") { }
                    column(TVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G1S10LP; both properties
report 90097 "LT RIT T10 G1S10LP B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90097.rdlc';

    dataset
    {
        dataitem(P; "LT RIT T10 Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 2));
            column(PNo; "No.") { }
            column(PVal; Val) { }

            dataitem(L; "LT RIT T10 Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLinkReference = P;
                DataItemLink = "No." = field("No.");
                column(LNo; "No.") { }
                column(LVal; Val) { }

                dataitem(T; "LT RIT T10 Row")
                {
                    DataItemTableView = sorting("No.");
                    UseTemporary = true;
                    column(TNo; "No.") { }
                    column(TVal; Val) { }
                }
            }
        }
    }
}

// local object: round 10, family G312; twin without Inherent properties
report 90098 "LT RIT T10 G312 N"
{
    UsageCategory = None;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90098.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312; InherentPermissions = X
report 90099 "LT RIT T10 G312 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90099.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312; InherentEntitlements = X
report 90112 "LT RIT T10 G312 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90112.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312; both properties
report 90113 "LT RIT T10 G312 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90113.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312F; twin without Inherent properties
report 90114 "LT RIT T10 G312F N"
{
    UsageCategory = None;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90114.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312F; InherentPermissions = X
report 90115 "LT RIT T10 G312F X"
{
    UsageCategory = None;
    InherentPermissions = X;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90115.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312F; InherentEntitlements = X
report 90116 "LT RIT T10 G312F E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90116.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312F; both properties
report 90117 "LT RIT T10 G312F B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT T10 Row" = rimd;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitT10R90117.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT T10 Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting("No.");
                column(TmpId; "No.") { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp."No." := N * 10;
        Tmp.Insert();
        Tmp."No." := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312b; twin without Inherent properties
report 90118 "LT RIT T10 G312b N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90118.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312b; InherentPermissions = X
report 90119 "LT RIT T10 G312b X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90119.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312b; InherentEntitlements = X
report 90131 "LT RIT T10 G312b E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90131.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312b; both properties
report 90132 "LT RIT T10 G312b B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90132.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312bF; twin without Inherent properties
report 90133 "LT RIT T10 G312bF N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90133.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312bF; InherentPermissions = X
report 90134 "LT RIT T10 G312bF X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90134.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312bF; InherentEntitlements = X
report 90135 "LT RIT T10 G312bF E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90135.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, family G312bF; both properties
report 90136 "LT RIT T10 G312bF B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitT10R90136.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT T10 boom');
    end;

    var
        Log: Codeunit "LT RIT T10 Log";
        Switch: Codeunit "LT RIT T10 Switch";
}

// local object: round 10, cells 13 to 18: ProcessingOnly, UseRequestPage = false, public procedures that set globals which OnPreReport and OnPostReport log; twin without Inherent properties
report 90138 "LT RIT T10 P2 N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl + '/' + Other);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post ' + Gl + '/' + Other);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    procedure SetOther(NewValue: Text)
    begin
        Other := NewValue;
    end;

    procedure Mark(NewValue: Text): Integer
    begin
        Gl := NewValue;
        exit(StrLen(NewValue) + 40);
    end;

    var
        Gl: Text;
        Other: Text;
        Log: Codeunit "LT RIT T10 Log";
}

// local object: round 10, cells 13 to 18: ProcessingOnly, UseRequestPage = false, public procedures that set globals which OnPreReport and OnPostReport log; InherentPermissions = X
report 90139 "LT RIT T10 P2 X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl + '/' + Other);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post ' + Gl + '/' + Other);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    procedure SetOther(NewValue: Text)
    begin
        Other := NewValue;
    end;

    procedure Mark(NewValue: Text): Integer
    begin
        Gl := NewValue;
        exit(StrLen(NewValue) + 40);
    end;

    var
        Gl: Text;
        Other: Text;
        Log: Codeunit "LT RIT T10 Log";
}

// local object: round 10, cells 13 to 18: ProcessingOnly, UseRequestPage = false, public procedures that set globals which OnPreReport and OnPostReport log; InherentEntitlements = X
report 90163 "LT RIT T10 P2 E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentEntitlements = X;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl + '/' + Other);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post ' + Gl + '/' + Other);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    procedure SetOther(NewValue: Text)
    begin
        Other := NewValue;
    end;

    procedure Mark(NewValue: Text): Integer
    begin
        Gl := NewValue;
        exit(StrLen(NewValue) + 40);
    end;

    var
        Gl: Text;
        Other: Text;
        Log: Codeunit "LT RIT T10 Log";
}

// local object: round 10, cells 13 to 18: ProcessingOnly, UseRequestPage = false, public procedures that set globals which OnPreReport and OnPostReport log; both properties
report 90164 "LT RIT T10 P2 B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl + '/' + Other);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post ' + Gl + '/' + Other);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    procedure SetOther(NewValue: Text)
    begin
        Other := NewValue;
    end;

    procedure Mark(NewValue: Text): Integer
    begin
        Gl := NewValue;
        exit(StrLen(NewValue) + 40);
    end;

    var
        Gl: Text;
        Other: Text;
        Log: Codeunit "LT RIT T10 Log";
}

// local object: round 10, cell 15: sets the value of a report variable that it gets as a var parameter
codeunit 90165 "LT RIT T10 P2 Helper"
{
    procedure SetN(var Rep: Report "LT RIT T10 P2 N"; NewValue: Text)
    begin
        Rep.SetGlobal(NewValue);
    end;

    procedure SetX(var Rep: Report "LT RIT T10 P2 X"; NewValue: Text)
    begin
        Rep.SetGlobal(NewValue);
    end;

    procedure SetE(var Rep: Report "LT RIT T10 P2 E"; NewValue: Text)
    begin
        Rep.SetGlobal(NewValue);
    end;

    procedure SetB(var Rep: Report "LT RIT T10 P2 B"; NewValue: Text)
    begin
        Rep.SetGlobal(NewValue);
    end;

}

