// @depends
// @appjson {"runtime": "15.0"}
// @expect AL0754 | The 'MNC RMN Runtime' already defines a built-in member called 'Editable'. Choose another name for Method 'Editable', or it might cause runtime issues.
// Runtime 15.0 is the oldest at which a page procedure named `Editable` is an error (al-runner issue 12387); 14.3 is in 6750. The error hides the unknown name
// in the code of `P`.
page 54134 "MNC RMN Runtime"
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
