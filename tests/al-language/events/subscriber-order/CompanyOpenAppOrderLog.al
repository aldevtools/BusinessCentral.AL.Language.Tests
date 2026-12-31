// Reads the order that codeunit 50293 of fixture app O holds in the current session (CompanyOpenAppOrderTests.Codeunit.al and
// CompanyOpenAppOrderSessionTests.Codeunit.al). Run as a background session it stores what that session saw.
// BC versions: 27 - 29

table 68902 "LT CO App Order Row"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Key"; Code[10]) { }
        field(2; "Company"; Text[30]) { }
        field(3; "Open Order"; Text[250]) { }
        field(4; "Completed Order"; Text[250]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

codeunit 68902 "LT CO App Order Log"
{
    trigger OnRun()
    var
        Row: Record "LT CO App Order Row";
    begin
        Row."Key" := 'SESSION';
        Row.Company := CopyStr(CompanyName(), 1, MaxStrLen(Row.Company));
        Row."Open Order" := CopyStr(Order(1), 1, MaxStrLen(Row."Open Order"));
        Row."Completed Order" := CopyStr(Order(2), 1, MaxStrLen(Row."Completed Order"));
        Row.Insert();
    end;

    procedure Order(EventNo: Integer) Result: Text
    var
        Cell: Record Integer;
        Position: Integer;
    begin
        for Position := 1 to 20 do begin
            Cell.Number := -(EventNo * 100 + Position);
            Codeunit.Run(50293, Cell);
            if Cell.Number = 0 then
                exit;
            Result += TagName(Cell.Number) + ';';
        end;
    end;

    procedure FullOrder(): Text
    begin
        exit('SYS;A;M61195;M61196;TXT;B;D;C;X;S;Y;W;T;');
    end;

    local procedure TagName(Tag: Integer): Text
    var
        Names: Text;
    begin
        Names := 'SYS;A;M61195;M61196;B;D;C;X;S;Y;W;T;TXT';
        exit(Names.Split(';').Get(Tag));
    end;
}
