// @expect AL0196 | The call is ambiguous between the method 'Pick(Option)' defined in Codeunit 'MNC LANG Option Own Members'
// An Option variable passed to a procedure whose overloads take an Option with the same members and an Integer. With other
// members the Integer overload runs ("LANG Overload Order Tests").
codeunit 56543 "MNC LANG Option Own Members"
{
    local procedure Pick(P: Option A,B): Text
    begin
        exit('Option');
    end;

    local procedure Pick(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure Probe(): Text
    var
        O: Option A,B;
    begin
        exit(Pick(O));
    end;
}
