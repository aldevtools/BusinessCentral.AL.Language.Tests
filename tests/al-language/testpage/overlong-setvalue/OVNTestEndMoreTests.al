// More test ends with an entry too long for its field (al-runner 11383) in an open page: a part holds it, two pages hold one, the
// page is a variable of a helper procedure or of the codeunit, the other page types, a value that is no Text, a new row, a
// trapped page. Each test ends without an error. See LT OVN Test End Tests for a test that fails at its end.
//
// Rule: a test that ends while a page holds the entry passes. When a helper returns, its page closes: nothing is raised and
// GetLastErrorText() holds the length message. A page in a variable of the codeunit stays open with its entry in the next test:
// Value() reads it, OpenEdit() raises TestPageAlreadyOpen and Close() raises the entry once.
// Fixtures: LT OVR Cell Log, Trigger Log and Page Holder, table LT OVR Named and the pages of OVNBoundaryObjects.al; the tables and
// list parts of OVNTriggerPartObjects.al; Assert. A cell is one test: the steps, and the log BC writes for them.
// Measured on BC 28.5.
// Not measured: a test that fails while the page holds the entry (a test cannot run a test codeunit, so it cannot stand here).
// LT OVN Test End Global Tests needs its tests run in order.

codeunit 91115 "LT OVN Test End More Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT OVR Cell Log";

    [Test]
    procedure Part_C()
    var
        P: TestPage "LT OVR FldC";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Part_L()
    var
        P: TestPage "LT OVR FldL";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Part_D()
    var
        P: TestPage "LT OVR FldD";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Part_CD()
    var
        P: TestPage "LT OVR FldCD";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Part_SD()
    var
        P: TestPage "LT OVR FldSD";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Part_W()
    var
        P: TestPage "LT OVR FldW";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Part_LP()
    var
        P: TestPage "LT OVR FldLP";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Part_NP()
    var
        P: TestPage "LT OVR FldNP";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Lines.T.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Own_D()
    var
        P: TestPage "LT OVR FldD";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Own_W()
    var
        P: TestPage "LT OVR FldW";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Own_LP()
    var
        P: TestPage "LT OVR FldLP";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Own_NP()
    var
        P: TestPage "LT OVR FldNP";
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Two_Pages()
    var
        A: TestPage "LT OVR FldC";
        B: TestPage "LT OVR FldL";
    begin
        L.Data(3, 2);
        A.OpenEdit();
        A.Note.SetValue('abcdefghijk');
        B.OpenEdit();
        B.Note.SetValue('abcdefghijkl');
    end;

    [Test]
    procedure Helper_Local()
    begin
        L.Data(3, 2);
        HoldInLocal();
    end;

    [Test]
    procedure Helper_OtherCodeunit()
    var
        Holder: Codeunit "LT OVR Page Holder";
    begin
        L.Data(3, 2);
        Holder.HoldInLocal();
    end;

    // What the caller sees when the helper returns: no error.
    [Test]
    procedure Helper_Return()
    begin
        L.Data(3, 2);
        asserterror begin
            HoldInLocal();
            L.Done('helper');
        end;
        L.After('helper');
        L.Stored('end=');
        L.Finish('helper{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) ');
    end;

    [Test]
    procedure BigInt_C()
    var
        P: TestPage "LT OVR FldC";
        B: BigInteger;
    begin
        L.Data(3, 2);
        Evaluate(B, '12345678901');
        P.OpenEdit();
        P.Note.SetValue(B);
    end;

    [Test]
    procedure BigInt_L()
    var
        P: TestPage "LT OVR FldL";
        B: BigInteger;
    begin
        L.Data(3, 2);
        Evaluate(B, '12345678901');
        P.OpenEdit();
        P.Note.SetValue(B);
    end;

    [Test]
    procedure BigInt_CD()
    var
        P: TestPage "LT OVR FldCD";
        B: BigInteger;
    begin
        L.Data(3, 2);
        Evaluate(B, '12345678901');
        P.OpenEdit();
        P.Note.SetValue(B);
    end;

    [Test]
    procedure New_C()
    var
        P: TestPage "LT OVR FldC";
    begin
        L.Data(3, 2);
        P.OpenNew();
        P."No.".SetValue('H9');
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure New_L()
    var
        P: TestPage "LT OVR FldL";
    begin
        L.Data(3, 2);
        P.OpenNew();
        P."No.".SetValue('H9');
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure Trap_C()
    var
        P: TestPage "LT OVR FldC";
    begin
        L.Data(3, 2);
        P.Trap();
        Page.Run(Page::"LT OVR FldC");
        P.Note.SetValue('abcdefghijk');
    end;

    local procedure HoldInLocal()
    var
        P: TestPage "LT OVR FldC";
    begin
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;
}

// The page is a variable of the codeunit: the first test ends with the entry held, the second one uses the page.
codeunit 91116 "LT OVN Test End Global Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT OVR Cell Log";
        P: TestPage "LT OVR FldC";

    [Test]
    procedure A1_Hold()
    begin
        L.Data(3, 2);
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure A2_Use()
    begin
        L.Data(3, 2);
        asserterror begin
            L.Add('note=' + P.Note.Value());
            L.Done('read');
        end;
        L.After('read');
        asserterror begin
            P.OpenEdit();
            L.Add('note=' + P.Note.Value());
            L.Done('open');
        end;
        L.After('open');
        asserterror begin
            P.Close();
            L.Done('close');
        end;
        L.After('close');
        L.Stored('end=');
        L.Finish('note=abcdefghijk read open!{TestPageAlreadyOpen|The TestPage is already open.} close!{TestWrapped|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) ');
    end;

    [Test]
    procedure A3_HoldAgain()
    begin
        L.Data(3, 2);
        asserterror begin
            P.OpenEdit();
            L.Done('open');
        end;
        L.After('open');
        P.Note.SetValue('abcdefghijk');
    end;

    [Test]
    procedure A4_CloseFirst()
    begin
        L.Data(3, 2);
        asserterror begin
            P.Close();
            L.Done('close');
        end;
        L.After('close');
        L.Stored('end=');
        L.Finish('close end=3:H1()H2()H3()/2:1(11)2(12) ');
    end;
}
