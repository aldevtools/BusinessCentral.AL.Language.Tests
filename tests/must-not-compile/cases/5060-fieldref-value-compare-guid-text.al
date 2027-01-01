// @expect AL0175 | Operator '<>' cannot be applied to operands of type 'Joker' and 'Guid'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Guid' and 'Joker'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Guid' and 'Variant'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Joker' and 'Code[50]'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Joker' and 'Guid'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Joker' and 'Text'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Text' and 'Joker'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Variant' and 'Code[50]'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Variant' and 'Guid'
// @expect AL0175 | Operator '=' cannot be applied to operands of type 'Variant' and 'Text'
// Comparing the value of a FieldRef with a Guid, a Text or a Code (runner issue 10540): FieldRef.Value has the type Joker, and a Joker compares only with a Joker. A Variant holding the value cannot be compared with a Guid, a Text or a Code either. Format(FieldRef.Value) and an assignment to a typed variable compile.
// Compiled with the AL compiler 18.0.43.1464 against the symbols of BC 27.5, 28.5 and 29.0 (check-must-not-compile.py, one run per major): the ten diagnostics above, in this order, on all three majors; no @from/@until needed.
codeunit 50000 "MNC FieldRef Value Compare"
{
    procedure Compare(var FR: FieldRef; G: Guid; T: Text; C: Code[50]; V: Variant)
    var
        Hit: Boolean;
    begin
        Hit := FR.Value = G;
        Hit := G = FR.Value;
        Hit := FR.Value <> G;
        Hit := FR.Value = T;
        Hit := T = FR.Value;
        Hit := FR.Value = C;
        Hit := V = G;
        Hit := G = V;
        Hit := V = T;
        Hit := V = C;
    end;
}
