// Fixtures of the TryFunction argument probes (al-runner 12871): an interface, an implementer, a temporary table with a
//   [TryFunction] and a second codeunit with procedures that take the interface.
// Used by: TryArgUnsetInterface.Codeunit.al (77082), TryArgErrors.Codeunit.al (77083), TryArgLaterArguments.Codeunit.al (77084).

interface "TAE Shape"
{
    procedure Sides(): Integer;
}

table 77053 "TAE Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer)
        {
        }
    }

    [TryFunction]
    procedure TryRow(Shape: Interface "TAE Shape")
    begin
    end;
}

codeunit 77080 "TAE Square" implements "TAE Shape"
{
    procedure Sides(): Integer
    begin
        exit(4);
    end;
}

codeunit 77081 "TAE Other"
{
    [TryFunction]
    procedure TryOther(Shape: Interface "TAE Shape"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure PlainOther(Shape: Interface "TAE Shape"): Integer
    begin
        exit(3);
    end;

    procedure PlainOtherNumber(Shape: Interface "TAE Shape"; N: Integer): Integer
    begin
        exit(3);
    end;
}

enum 77053 "TAE Kind"
{
    value(0; A)
    {
    }
}
