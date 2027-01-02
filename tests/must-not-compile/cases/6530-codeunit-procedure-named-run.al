// @expect AL0440 | The Codeunit 'MNC Run Local' already defines a method called 'Run' with the same parameter types in 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0440 | The Codeunit 'MNC Run Internal' already defines a method called 'Run' with the same parameter types in 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0440 | The Codeunit 'MNC Run Public' already defines a method called 'Run' with the same parameter types in 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0440 | The Codeunit 'MNC Run Lower' already defines a method called 'Run' with the same parameter types in 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0440 | The Codeunit 'MNC Run Return' already defines a method called 'Run' with the same parameter types in 'Must Not Compile by AL Language (1.0.0.0)'.
// Run without parameters is a built-in method of every codeunit. With a parameter it is an overload and compiles.
codeunit 50000 "MNC Run Local"
{
    local procedure Run()
    begin
    end;
}

codeunit 50001 "MNC Run Public"
{
    procedure Run()
    begin
    end;
}

codeunit 50002 "MNC Run Internal"
{
    internal procedure Run()
    begin
    end;
}

codeunit 50003 "MNC Run Return"
{
    local procedure Run(): Boolean
    begin
        exit(true);
    end;
}

codeunit 50004 "MNC Run Lower"
{
    local procedure run()
    begin
    end;
}
