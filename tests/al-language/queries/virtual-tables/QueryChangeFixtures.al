// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: tables, queries and permission sets of the Query Save and Query Change tests in this folder.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

table 61951 "VTQ Change Row"
{
    fields { field(1; Id; Integer) { } field(2; Name; Code[10]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
table 61952 "VTQ Change Log"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
query 61967 "VTQ Plain"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    
    
}
query 61968 "VTQ Trg Filter"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    trigger OnBeforeOpen() begin CurrQuery.SetRange(Id, 2, 3); end;
    
}
query 61969 "VTQ Switching"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    trigger OnBeforeOpen() begin Sw.Mark(); if Sw.Filter() then CurrQuery.SetRange(Id, 2, 3); if Sw.Fail() then Error('boom'); end;
    var Sw: Codeunit "VTQ Change Switch";
}
query 61970 "VTQ Own Trg"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    trigger OnBeforeOpen() begin Sw.Mark(); end;
    var Sw: Codeunit "VTQ Perm Count";
}
query 62011 "VTQ Exact Plain Open"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
}
query 62012 "VTQ Exact Plain VarXml"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
}
query 62013 "VTQ Exact Plain VarCsv"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
}
query 62014 "VTQ Exact Plain VarJson"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
}
query 62015 "VTQ Exact Plain StatXml"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
}
query 62016 "VTQ Exact Plain StatCsv"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
}
query 62017 "VTQ Exact Plain StatJson"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
}
query 62018 "VTQ Exact Trg Open"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
    trigger OnBeforeOpen() begin end;
}
query 62019 "VTQ Exact Trg VarXml"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
    trigger OnBeforeOpen() begin end;
}
query 62020 "VTQ Exact Trg VarCsv"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
    trigger OnBeforeOpen() begin end;
}
query 62021 "VTQ Exact Trg VarJson"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
    trigger OnBeforeOpen() begin end;
}
query 62022 "VTQ Exact Trg StatXml"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
    trigger OnBeforeOpen() begin end;
}
query 62023 "VTQ Exact Trg StatCsv"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
    trigger OnBeforeOpen() begin end;
}
query 62024 "VTQ Exact Trg StatJson"
{
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } } }
    trigger OnBeforeOpen() begin end;
}
query 61971 "VTQ Log Fail"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    trigger OnBeforeOpen() begin AddLog(); Error('boom'); end;
    local procedure AddLog() var Log: Record "VTQ Change Log"; begin Log.Id := 1; Log.Insert(); end;
}
query 61972 "VTQ Log Ok"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    trigger OnBeforeOpen() begin AddLog(); end;
    local procedure AddLog() var Log: Record "VTQ Change Log"; begin Log.Id := 1; Log.Insert(); end;
}
query 61981 "VTQ Result Failing"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    trigger OnBeforeOpen() begin Error('boom'); end;
}
query 61973 "VTQ Trg Top"
{
    OrderBy = ascending(Id);
    elements { dataitem(D; "VTQ Change Row") { column(Id; Id) { } column(Name; Name) { } } }
    trigger OnBeforeOpen() begin CurrQuery.TopNumberOfRows(1); end;
    
}
query 61974 "VTQ Virt Trg"
{
    elements { dataitem(N; Integer) { column(No; Number) { } filter(F; Number) { ColumnFilter = F = const(1); } } }
    trigger OnBeforeOpen() begin Sw.Mark(); end;
    var Sw: Codeunit "VTQ Perm Count";
}
query 61975 "VTQ Virt"
{
    elements { dataitem(N; Integer) { column(No; Number) { } filter(F; Number) { ColumnFilter = F = const(1); } } }
}
query 61976 "VTQ Field Plain"
{
    elements { dataitem(F; Field) { column(No; "No.") { } filter(TableNo; TableNo) { } } }
}
query 61977 "VTQ Field Count"
{
    elements { dataitem(F; Field) { filter(TableNo; TableNo) { } column(Cnt) { Method = Count; } } }
}
query 61978 "VTQ Field Trg Filter"
{
    elements { dataitem(F; Field) { column(No; "No.") { } filter(TableNo; TableNo) { } } }
    trigger OnBeforeOpen() begin CurrQuery.SetRange(TableNo, Database::"VTQ Change Row"); end;
}
query 61979 "VTQ Field Trg Empty"
{
    elements { dataitem(F; Field) { column(No; "No.") { } filter(TableNo; TableNo) { } } }
    trigger OnBeforeOpen() begin end;
}
query 61980 "VTQ Field Cross"
{
    elements
    {
        dataitem(C; "VTQ Change Row")
        {
            column(Id; Id) { }
            dataitem(F; Field)
            {
                SqlJoinType = CrossJoin;
                column(No; "No.") { }
                filter(TableNo; TableNo) { }
            }
        }
    }
}
query 62005 "VTQ Field Top Prop"
{
    TopNumberOfRows = 1;
    elements { dataitem(F; Field) { column(No; "No.") { } filter(TableNo; TableNo) { } } }
}
permissionset 61890 "VTQ FULL"
{
    Assignable = true;
    Permissions = table "VTQ Change Row" = X, codeunit "VTQ Perm Count" = X, codeunit "VTQ Change Helper" = X, codeunit "Temp Blob" = X, tabledata "VTQ Change Row" = RIMD, query "VTQ Own Trg" = X, query "VTQ Virt Trg" = X, query "VTQ Virt" = X;
}
permissionset 61891 "VTQ NOEXEC"
{
    Assignable = true;
    Permissions = tabledata "VTQ Change Row" = RIMD;
}
permissionset 61892 "VTQ NOREAD"
{
    Assignable = true;
    Permissions = table "VTQ Change Row" = X, codeunit "VTQ Perm Count" = X, codeunit "VTQ Change Helper" = X, codeunit "Temp Blob" = X, query "VTQ Own Trg" = X, query "VTQ Virt Trg" = X, query "VTQ Virt" = X;
}
codeunit 61894 "VTQ Change Switch"
{
    SingleInstance = true;
    var
        Runs: Integer;
        FailNow: Boolean;
        WithFilter: Boolean;

    procedure Mark() begin Runs += 1; end;
    procedure Count(): Integer begin exit(Runs); end;
    procedure Reset() begin Runs := 0; FailNow := false; WithFilter := false; end;
    procedure SetFail(F: Boolean; W: Boolean) begin FailNow := F; WithFilter := W; end;
    procedure Fail(): Boolean begin exit(FailNow); end;
    procedure Filter(): Boolean begin exit(WithFilter); end;
}
codeunit 61902 "VTQ Perm Count"
{
    SingleInstance = true;
    var
        Runs: Integer;

    procedure Mark() begin Runs += 1; end;
    procedure Count(): Integer begin exit(Runs); end;
    procedure Reset() begin Runs := 0; end;
}
codeunit 61895 "VTQ Change Helper"
{
    procedure Rows()
    var
        Own: Record "VTQ Change Row";
        Log: Record "VTQ Change Log";
        I: Integer;
    begin
        Own.DeleteAll();
        Log.DeleteAll();
        for I := 1 to 3 do begin
            Own.Id := I;
            Own.Name := 'N' + Format(I);
            Own.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    procedure Content(var TempBlob: Codeunit "Temp Blob") Result: Text
    var
        InStr: InStream;
        Line: Text;
    begin
        if TempBlob.Length() = 0 then
            exit('');
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Result += Line + '/';
        end;
    end;

    procedure Err(): Text
    var
        Message: Text;
    begin
        Message := GetLastErrorText();
        case true of
            Message = 'A query cannot be based on a virtual table. Please contact your system administrator.':
                Message := 'VIRTUAL';
            Message = 'The READ function is called on a query after query metadata has been changed by one of the following: SETFILTER, SETRANGE, SECURITYFILTERING, or TOPNUMBEROFROWS. After metadata changes, you must reopen the query by calling the OPEN function before calling the READ function.':
                Message := 'META';
            Message = 'You have not yet retrieved a data row for this query. The value for column ''Id'' can only be accessed after a row is retrieved with a call to the READ function.':
                Message := 'NOROW';
            Message = 'The query output cannot be saved. The following error occurred: Missing or invalid argument: Positions':
                Message := 'CSVARG';
            Message = 'Sorry, the current permissions prevented the action. (TableData 61951 VTQ Change Row Read: AL Language Coverage Tests)':
                Message := 'DENIED';
        end;
        exit('{' + GetLastErrorCode() + ':' + Message + '}');
    end;
}
