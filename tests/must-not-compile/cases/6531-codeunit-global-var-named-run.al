// @expect AL0155 | A member of type Method with name 'Run' is already defined in Codeunit 'MNC Run Var' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0155 | A member of type Method with name 'Run' is already defined in Codeunit 'MNC Run Var Test' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// A local variable or a parameter named Run compiles.
codeunit 50000 "MNC Run Var"
{
    var
        Run: Integer;
}

codeunit 50001 "MNC Run Var Test"
{
    Subtype = Test;

    var
        Run: Codeunit "MNC Run Var";
}
