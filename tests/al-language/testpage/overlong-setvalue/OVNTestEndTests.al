// A test ends without an error while its page still holds an entry too long for its own field (al-runner 11383): it passes.
//
// NOT in this file: a test that fails at its end. A test cannot run another test codeunit (TestCodeUnitNestedInvocation, see
// LT P Runner Triggers Test), so these rest on a standalone app on BC 28.5 only. A test that ends with its own error while the
// page holds the entry shows the error of the page's Close() instead, at the line of its own error: Card, List, StandardDialog
// the length message; ConfirmationDialog, also after Yes(), 'One or more errors occurred while closing the page.\\' and the
// length message. The same text is what these cells of the other three files showed, which are left out: New_long on a list
// with triggers and InsertAllowed = false (New() is denied and the test ends), and Yes() on a ConfirmationDialog with a part.

codeunit 91106 "LT OVN Test End Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure EmptyData()
    var
        H: Record "LT OVR Head";
        L: Record "LT OVR Line";
        N: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        for N := 1 to 3 do begin
            H."No." := 'H' + Format(N);
            H.Insert();
        end;
        Commit();
        Log := '';
    end;

    [Test]
    procedure CDEnd()
    var
        P: TestPage "LT OVR FldCD";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure CDYesEnd()
    var
        P: TestPage "LT OVR FldCD";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        P.Yes().Invoke();
    end;

    [Test]
    procedure CEnd()
    var
        P: TestPage "LT OVR FldC";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure SDEnd()
    var
        P: TestPage "LT OVR FldSD";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure LEnd()
    var
        P: TestPage "LT OVR FldL";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;
}
