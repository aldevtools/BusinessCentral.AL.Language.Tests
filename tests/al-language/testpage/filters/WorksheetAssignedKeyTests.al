// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Which row a trapped Worksheet page shows after Run() when the code assigned Rec's primary key without reading a
// row. The view filter is Id 20..30|60..70. Rows 20 (Flag true, Grp 2), 30 (false, 8), 60 (true, 6), 70 (false, 4);
// outside the view 10 (true, 5), 40 (true, 5), 90 (true, 5). No row has Id 45.
// Observed text: <assigned Id>=<Id of the row shown>, for 10 (below), 40 (in the gap), 90 (above), 60 (inside), 45.

codeunit 89983 "XA R5K Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Keys: Codeunit "XA R5K Prep";

    local procedure SBoolAsc(N: Integer): Text
    var
        P: TestPage "XA R5K S BoolAsc";
        H: Page "XA R5K S BoolAsc";
    begin
        Keys.Seed();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure SBoolDesc(N: Integer): Text
    var
        P: TestPage "XA R5K S BoolDesc";
        H: Page "XA R5K S BoolDesc";
    begin
        Keys.Seed();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure SIntAsc(N: Integer): Text
    var
        P: TestPage "XA R5K S IntAsc";
        H: Page "XA R5K S IntAsc";
    begin
        Keys.Seed();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure SIntDesc(N: Integer): Text
    var
        P: TestPage "XA R5K S IntDesc";
        H: Page "XA R5K S IntDesc";
    begin
        Keys.Seed();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure TBoolAsc(N: Integer): Text
    var
        P: TestPage "XA R5K T BoolAsc";
        H: Page "XA R5K T BoolAsc";
    begin
        H.Fill();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure TBoolDesc(N: Integer): Text
    var
        P: TestPage "XA R5K T BoolDesc";
        H: Page "XA R5K T BoolDesc";
    begin
        H.Fill();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure TIntAsc(N: Integer): Text
    var
        P: TestPage "XA R5K T IntAsc";
        H: Page "XA R5K T IntAsc";
    begin
        H.Fill();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure TIntDesc(N: Integer): Text
    var
        P: TestPage "XA R5K T IntDesc";
        H: Page "XA R5K T IntDesc";
    begin
        H.Fill();
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure SCode(N: Integer; S: Text; D: Boolean): Text
    var
        P: TestPage "XA R5K S Code";
        H: Page "XA R5K S Code";
    begin
        Keys.Seed();
        H.View(S, D);
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    local procedure TCode(N: Integer; S: Text; D: Boolean): Text
    var
        P: TestPage "XA R5K T Code";
        H: Page "XA R5K T Code";
    begin
        H.Fill();
        H.View(S, D);
        H.Assign(N);
        P.Trap();
        H.Run();
        exit(Format(N) + '=' + P.IdCtl.Value() + ' ');
    end;

    [Test]
    procedure AssignedKey_Stored_View_BoolAsc()
    begin
        Assert.AreEqual('10=20 40=60 90=20 60=60 45=70 ', SBoolAsc(10) + SBoolAsc(40) + SBoolAsc(90) + SBoolAsc(60) + SBoolAsc(45), 'BoolAsc');
    end;

    [Test]
    procedure AssignedKey_Stored_View_BoolDesc()
    begin
        Assert.AreEqual('10=20 40=60 90=70 60=60 45=30 ', SBoolDesc(10) + SBoolDesc(40) + SBoolDesc(90) + SBoolDesc(60) + SBoolDesc(45), 'BoolDesc');
    end;

    [Test]
    procedure AssignedKey_Stored_View_IntAsc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', SIntAsc(10) + SIntAsc(40) + SIntAsc(90) + SIntAsc(60) + SIntAsc(45), 'IntAsc');
    end;

    [Test]
    procedure AssignedKey_Stored_View_IntDesc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', SIntDesc(10) + SIntDesc(40) + SIntDesc(90) + SIntDesc(60) + SIntDesc(45), 'IntDesc');
    end;

    [Test]
    procedure AssignedKey_Temp_View_BoolAsc()
    begin
        Assert.AreEqual('10=20 40=60 90=20 60=60 45=70 ', TBoolAsc(10) + TBoolAsc(40) + TBoolAsc(90) + TBoolAsc(60) + TBoolAsc(45), 'BoolAsc');
    end;

    [Test]
    procedure AssignedKey_Temp_View_BoolDesc()
    begin
        Assert.AreEqual('10=20 40=60 90=70 60=60 45=30 ', TBoolDesc(10) + TBoolDesc(40) + TBoolDesc(90) + TBoolDesc(60) + TBoolDesc(45), 'BoolDesc');
    end;

    [Test]
    procedure AssignedKey_Temp_View_IntAsc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', TIntAsc(10) + TIntAsc(40) + TIntAsc(90) + TIntAsc(60) + TIntAsc(45), 'IntAsc');
    end;

    [Test]
    procedure AssignedKey_Temp_View_IntDesc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', TIntDesc(10) + TIntDesc(40) + TIntDesc(90) + TIntDesc(60) + TIntDesc(45), 'IntDesc');
    end;

    [Test]
    procedure AssignedKey_Stored_Code_BoolAsc()
    begin
        Assert.AreEqual('10=20 40=60 90=20 60=60 45=70 ', SCode(10, 'B', false) + SCode(40, 'B', false) + SCode(90, 'B', false) + SCode(60, 'B', false) + SCode(45, 'B', false), 'BoolAsc');
    end;

    [Test]
    procedure AssignedKey_Stored_Code_BoolDesc()
    begin
        Assert.AreEqual('10=20 40=60 90=70 60=60 45=30 ', SCode(10, 'B', true) + SCode(40, 'B', true) + SCode(90, 'B', true) + SCode(60, 'B', true) + SCode(45, 'B', true), 'BoolDesc');
    end;

    [Test]
    procedure AssignedKey_Stored_Code_IntAsc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', SCode(10, 'I', false) + SCode(40, 'I', false) + SCode(90, 'I', false) + SCode(60, 'I', false) + SCode(45, 'I', false), 'IntAsc');
    end;

    [Test]
    procedure AssignedKey_Stored_Code_IntDesc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', SCode(10, 'I', true) + SCode(40, 'I', true) + SCode(90, 'I', true) + SCode(60, 'I', true) + SCode(45, 'I', true), 'IntDesc');
    end;

    [Test]
    procedure AssignedKey_Temp_Code_BoolAsc()
    begin
        Assert.AreEqual('10=20 40=60 90=20 60=60 45=70 ', TCode(10, 'B', false) + TCode(40, 'B', false) + TCode(90, 'B', false) + TCode(60, 'B', false) + TCode(45, 'B', false), 'BoolAsc');
    end;

    [Test]
    procedure AssignedKey_Temp_Code_BoolDesc()
    begin
        Assert.AreEqual('10=20 40=60 90=70 60=60 45=30 ', TCode(10, 'B', true) + TCode(40, 'B', true) + TCode(90, 'B', true) + TCode(60, 'B', true) + TCode(45, 'B', true), 'BoolDesc');
    end;

    [Test]
    procedure AssignedKey_Temp_Code_IntAsc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', TCode(10, 'I', false) + TCode(40, 'I', false) + TCode(90, 'I', false) + TCode(60, 'I', false) + TCode(45, 'I', false), 'IntAsc');
    end;

    [Test]
    procedure AssignedKey_Temp_Code_IntDesc()
    begin
        Assert.AreEqual('10=60 40=60 90=60 60=60 45=20 ', TCode(10, 'I', true) + TCode(40, 'I', true) + TCode(90, 'I', true) + TCode(60, 'I', true) + TCode(45, 'I', true), 'IntDesc');
    end;
}
