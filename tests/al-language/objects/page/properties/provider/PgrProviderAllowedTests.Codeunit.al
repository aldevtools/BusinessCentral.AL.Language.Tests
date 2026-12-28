// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: local "PGR" tables, pages and log (PgrTables.al, PgrParts.al, PgrAllowedParts.al, PgrLog.Codeunit.al); shared Assert
// local object: the InsertAllowed, ModifyAllowed and DeleteAllowed properties of the part pages are what is under test
//
// Continues codeunit "PGR Provider Tests": a temporary ListPart in FactBoxes that does not write
// Editable = false, while the Provider part shows no row. "None" sets InsertAllowed, ModifyAllowed and
// DeleteAllowed to false; "NoInsert", "NoModify" and "NoDelete" set only the one named. The number at
// the end of a test name is the scenario:
//   1 OpenView, move to a header without lines       3 OpenEdit, move to a header without lines
//   5 OpenView, no header stored                     6 OpenNew
// Measured on BC 28.5.
codeunit 94055 "PGR Provider Allowed Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H1: Record "PGR Header";
        H2: Record "PGR Header";
        Log: Codeunit "PGR Log";
        Assert: Codeunit Assert;
        MovedTxt: Label 'OPEN: open@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H2: new@H curr()@H READ: info= first=false CLOSE:', Locked = true;
        NothingTxt: Label 'OPEN: open@E new@E curr()@E READ: info= first=false CLOSE:', Locked = true;

    [Test]
    procedure AllowedPart_None1_ViewToHeaderWithoutLines()
    begin
        DoNone(1);
        Assert.AreEqual(MovedTxt, Log.Result(), 'None 1');
    end;

    [Test]
    procedure AllowedPart_None3_EditToHeaderWithoutLines()
    begin
        DoNone(3);
        Assert.AreEqual(MovedTxt, Log.Result(), 'None 3');
    end;

    [Test]
    procedure AllowedPart_None5_ViewNoHeader()
    begin
        DoNone(5);
        Assert.AreEqual(NothingTxt, Log.Result(), 'None 5');
    end;

    [Test]
    procedure AllowedPart_None6_OpenNew()
    begin
        DoNone(6);
        Assert.AreEqual(NothingTxt, Log.Result(), 'None 6');
    end;

    [Test]
    procedure AllowedPart_NoInsert1_ViewToHeaderWithoutLines()
    begin
        DoNoInsert(1);
        Assert.AreEqual(MovedTxt, Log.Result(), 'NoInsert 1');
    end;

    [Test]
    procedure AllowedPart_NoInsert3_EditToHeaderWithoutLines()
    begin
        DoNoInsert(3);
        Assert.AreEqual(MovedTxt, Log.Result(), 'NoInsert 3');
    end;

    [Test]
    procedure AllowedPart_NoInsert5_ViewNoHeader()
    begin
        DoNoInsert(5);
        Assert.AreEqual(NothingTxt, Log.Result(), 'NoInsert 5');
    end;

    [Test]
    procedure AllowedPart_NoInsert6_OpenNew()
    begin
        DoNoInsert(6);
        Assert.AreEqual(NothingTxt, Log.Result(), 'NoInsert 6');
    end;

    [Test]
    procedure AllowedPart_NoModify1_ViewToHeaderWithoutLines()
    begin
        DoNoModify(1);
        Assert.AreEqual(MovedTxt, Log.Result(), 'NoModify 1');
    end;

    [Test]
    procedure AllowedPart_NoModify3_EditToHeaderWithoutLines()
    begin
        DoNoModify(3);
        Assert.AreEqual(MovedTxt, Log.Result(), 'NoModify 3');
    end;

    [Test]
    procedure AllowedPart_NoModify5_ViewNoHeader()
    begin
        DoNoModify(5);
        Assert.AreEqual(NothingTxt, Log.Result(), 'NoModify 5');
    end;

    [Test]
    procedure AllowedPart_NoModify6_OpenNew()
    begin
        DoNoModify(6);
        Assert.AreEqual(NothingTxt, Log.Result(), 'NoModify 6');
    end;

    [Test]
    procedure AllowedPart_NoDelete1_ViewToHeaderWithoutLines()
    begin
        DoNoDelete(1);
        Assert.AreEqual(MovedTxt, Log.Result(), 'NoDelete 1');
    end;

    [Test]
    procedure AllowedPart_NoDelete3_EditToHeaderWithoutLines()
    begin
        DoNoDelete(3);
        Assert.AreEqual(MovedTxt, Log.Result(), 'NoDelete 3');
    end;

    [Test]
    procedure AllowedPart_NoDelete5_ViewNoHeader()
    begin
        DoNoDelete(5);
        Assert.AreEqual(NothingTxt, Log.Result(), 'NoDelete 5');
    end;

    [Test]
    procedure AllowedPart_NoDelete6_OpenNew()
    begin
        DoNoDelete(6);
        Assert.AreEqual(NothingTxt, Log.Result(), 'NoDelete 6');
    end;

    local procedure DoNone(S: Integer)
    var
        Host: TestPage "PGR Host None";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        case S of
            3:
                Host.OpenEdit();
            6:
                Host.OpenNew();
            else
                Host.OpenView();
        end;
        if S in [1, 3] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoNoInsert(S: Integer)
    var
        Host: TestPage "PGR Host No Insert";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        case S of
            3:
                Host.OpenEdit();
            6:
                Host.OpenNew();
            else
                Host.OpenView();
        end;
        if S in [1, 3] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoNoModify(S: Integer)
    var
        Host: TestPage "PGR Host No Modify";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        case S of
            3:
                Host.OpenEdit();
            6:
                Host.OpenNew();
            else
                Host.OpenView();
        end;
        if S in [1, 3] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoNoDelete(S: Integer)
    var
        Host: TestPage "PGR Host No Delete";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        case S of
            3:
                Host.OpenEdit();
            6:
                Host.OpenNew();
            else
                Host.OpenView();
        end;
        if S in [1, 3] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure Initialize(S: Integer)
    var
        Line: Record "PGR Line";
        Det: Record "PGR Detail";
        G: Guid;
    begin
        H1.DeleteAll();
        Line.DeleteAll();
        Det.DeleteAll();
        Evaluate(G, '{11111111-2222-3333-4444-555555555555}');
        if S <> 5 then begin
            Clear(H1);
            H1."No." := 'H1';
            H1.Insert();
            Clear(H2);
            H2."No." := 'H2';
            H2.Insert();
            Line."Header No." := 'H1';
            Line."Line No." := 10;
            Line."Code Key" := 'K1';
            Line."Guid Key" := G;
            Line.Insert();
        end;
        Det."Entry No." := 1;
        Det."Int Ref" := 10;
        Det."Code Ref" := 'K1';
        Det."Guid Ref" := G;
        Det.Info := 'one';
        Det.Insert();
        Clear(Det);
        Det."Entry No." := 2;
        Det.Info := 'blank';
        Det.Insert();
        Commit();
        Log.Reset();
    end;
}
