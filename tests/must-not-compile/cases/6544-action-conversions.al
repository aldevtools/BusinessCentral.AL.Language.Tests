// An Action takes only an Action or a Variant, and it has no order.
// @expect AL0122 | Cannot implicitly convert type 'Integer' to 'Action'. Use an explicit conversion or change the type.
// @expect AL0122 | Cannot implicitly convert type 'Text' to 'Action'. Use an explicit conversion or change the type.
// @expect AL0122 | Cannot implicitly convert type 'Option' to 'Action'. Use an explicit conversion or change the type.
// @expect AL0122 | Cannot implicitly convert type 'Action' to 'Integer'. Use an explicit conversion or change the type.
// @expect AL0122 | Cannot implicitly convert type 'Action' to 'Option'. Use an explicit conversion or change the type.
// @expect AL0175 | Operator '>' cannot be applied to operands of type 'Action' and 'Action'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Action' and 'Integer'
codeunit 50000 "MNC Action Conversions"
{
    procedure Conversions()
    var
        A: Action;
        Num: Integer;
        Opt: Option None,OK;
    begin
        A := 1;
        A := 'OK';
        A := Opt;
        Num := A;
        Opt := A;
        if A > Action::OK then;
        if A = 1 then;
    end;
}
