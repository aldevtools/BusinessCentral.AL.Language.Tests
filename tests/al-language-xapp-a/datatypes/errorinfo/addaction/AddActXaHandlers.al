// Handlers for ErrorInfo.AddAction in another app (al-runner issue 11351). No code calls these procedures on purpose; AddAction only
// gets their names. Read by codeunit 88874 "ERR AddAct Own Handlers" of the main app.
codeunit 94456 "ERR AddAct XA Handler"
{
    procedure Run(Info: ErrorInfo)
    begin
    end;

    procedure OfArray(V: array[2] of Integer)
    begin
    end;

    procedure OfObjectType(V: ObjectType)
    begin
    end;

    procedure OfText(V: Text)
    begin
    end;
}

codeunit 94457 "ERR AddAct XA Internal"
{
    internal procedure Run(Info: ErrorInfo)
    begin
    end;

    procedure ToString(Info: ErrorInfo; N: Integer)
    begin
    end;

    local procedure CompareTo(Info: ErrorInfo)
    begin
    end;
}

codeunit 94458 "ERR AddAct XA Text"
{
    procedure Run(V: Text)
    begin
    end;
}
