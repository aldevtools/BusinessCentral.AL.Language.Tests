// @depends
// @appjson {"runtime": "14.3"}
// @expect AL0118 | The name 'MncRmnNoSuchProcedure' does not exist in the current context
// Below runtime 15.0 a page procedure named `Editable` is a warning (AL0755), so the unknown name is the only error
// (al-runner issue 12387); runtime 15.0 is in 6749.
page 54135 "MNC RMN Runtime"
{
    layout
    {
    }

    procedure Editable()
    begin
    end;

    procedure P()
    begin
        MncRmnNoSuchProcedure();
    end;
}
