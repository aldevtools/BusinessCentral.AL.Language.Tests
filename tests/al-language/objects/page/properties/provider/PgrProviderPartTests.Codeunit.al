// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: local "PGR" tables, pages and log (PgrTables.al, PgrParts.al, PgrEditableParts.al, PgrLog.Codeunit.al); shared Assert
// local object: the trigger declarations, subscribers and SubPageLink of the part pages are what is under test
//
// Continues codeunit "PGR Provider Tests": the same question for an editable linked part, a part with
// an action and page event subscribers, CardParts, a CardPart as the Provider, and an editable Provider
// in FactBoxes. The number at the end of a test name is the scenario:
//   1 OpenView, move to a header without lines       3 OpenEdit, move to a header without lines
//   5 OpenView, no header stored                     6 OpenNew
// Measured on BC 28.5.
codeunit 94054 "PGR Provider Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H1: Record "PGR Header";
        H2: Record "PGR Header";
        Log: Codeunit "PGR Log";
        Assert: Codeunit Assert;

    [Test]
    procedure ProviderPart_DetEdit1_ViewToHeaderWithoutLines()
    begin
        DoDetEdit(1);
        Assert.AreEqual('OPEN: find@B row@B find@B row@B curr(one)@B H2: new@A curr()@A READ: info= first=false last=false ACT: row@A act@A new@A curr()@A CLOSE:', Log.Result(), 'DetEdit 1');
    end;

    [Test]
    procedure ProviderPart_DetEdit3_EditToHeaderWithoutLines()
    begin
        DoDetEdit(3);
        Assert.AreEqual('OPEN: find@B row@B find@B row@B curr(one)@B H2: new@A curr()@A READ: info= first=false last=false ACT: row@A act@A new@A curr()@A CLOSE:', Log.Result(), 'DetEdit 3');
    end;

    [Test]
    procedure ProviderPart_DetEdit5_ViewNoHeader()
    begin
        DoDetEdit(5);
        Assert.AreEqual('OPEN: new@A curr()@A READ: info= first=false last=false ACT: row@A act@A new@A curr()@A CLOSE:', Log.Result(), 'DetEdit 5');
    end;

    [Test]
    procedure ProviderPart_DetEdit6_OpenNew()
    begin
        DoDetEdit(6);
        Assert.AreEqual('OPEN: new@A curr()@A READ: info= first=false last=false ACT: row@A act@A new@A curr()@A CLOSE:', Log.Result(), 'DetEdit 6');
    end;

    [Test]
    procedure ProviderPart_DetEditContent1_ViewToHeaderWithoutLines()
    begin
        DoDetEditContent(1);
        Assert.AreEqual('OPEN: find@B row@B find@B row@B curr(one)@B H2: new@A curr()@A READ: info= first=false last=false ACT: row@A act@A new@A curr()@A CLOSE:', Log.Result(), 'DetEditContent 1');
    end;

    [Test]
    procedure ProviderPart_DetEditContent3_EditToHeaderWithoutLines()
    begin
        DoDetEditContent(3);
        Assert.AreEqual('OPEN: find@B row@B find@B row@B curr(one)@B H2: new@A curr()@A new@A curr()@A new@A curr()@A READ: info= first=false new@A curr()@A new@A curr()@A last=false ACT: row@A act@A new@A curr()@A new@A curr()@A new@A curr()@A CLOSE:', Log.Result(), 'DetEditContent 3');
    end;

    [Test]
    procedure ProviderPart_DetEditContent5_ViewNoHeader()
    begin
        DoDetEditContent(5);
        Assert.AreEqual('OPEN: new@A curr()@A READ: info= first=false last=false ACT: row@A act@A new@A curr()@A CLOSE:', Log.Result(), 'DetEditContent 5');
    end;

    [Test]
    procedure ProviderPart_DetEditContent6_OpenNew()
    begin
        DoDetEditContent(6);
        Assert.AreEqual('OPEN: new@A curr()@A new@A curr()@A new@A curr()@A READ: info= first=false new@A curr()@A new@A curr()@A last=false ACT: row@A act@A new@A curr()@A new@A curr()@A new@A curr()@A CLOSE:', Log.Result(), 'DetEditContent 6');
    end;

    [Test]
    procedure ProviderPart_DetNew1_ViewToHeaderWithoutLines()
    begin
        DoDetNew(1);
        Assert.AreEqual('OPEN: row@B row@B curr(one)@B curr-event@B H2: new@A new-event@A curr()@A curr-event@A READ: info= first=false last=false ACT: row@A act@A new@A new-event@A curr()@A curr-event@A CLOSE:', Log.Result(), 'DetNew 1');
    end;

    [Test]
    procedure ProviderPart_DetNew3_EditToHeaderWithoutLines()
    begin
        DoDetNew(3);
        Assert.AreEqual('OPEN: row@B row@B curr(one)@B curr-event@B H2: new@A new-event@A curr()@A curr-event@A READ: info= first=false last=false ACT: row@A act@A new@A new-event@A curr()@A curr-event@A CLOSE:', Log.Result(), 'DetNew 3');
    end;

    [Test]
    procedure ProviderPart_DetNew5_ViewNoHeader()
    begin
        DoDetNew(5);
        Assert.AreEqual('OPEN: new@A new-event@A curr()@A curr-event@A READ: info= first=false last=false ACT: row@A act@A new@A new-event@A curr()@A curr-event@A CLOSE:', Log.Result(), 'DetNew 5');
    end;

    [Test]
    procedure ProviderPart_DetNew6_OpenNew()
    begin
        DoDetNew(6);
        Assert.AreEqual('OPEN: new@A new-event@A curr()@A curr-event@A READ: info= first=false last=false ACT: row@A act@A new@A new-event@A curr()@A curr-event@A CLOSE:', Log.Result(), 'DetNew 6');
    end;

    [Test]
    procedure ProviderPart_CardNew1_ViewToHeaderWithoutLines()
    begin
        DoCardNew(1);
        Assert.AreEqual('OPEN: find@B row@B curr(one)@B H2: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardNew 1');
    end;

    [Test]
    procedure ProviderPart_CardNew3_EditToHeaderWithoutLines()
    begin
        DoCardNew(3);
        Assert.AreEqual('OPEN: find@B row@B curr(one)@B H2: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardNew 3');
    end;

    [Test]
    procedure ProviderPart_CardNew5_ViewNoHeader()
    begin
        DoCardNew(5);
        Assert.AreEqual('OPEN: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardNew 5');
    end;

    [Test]
    procedure ProviderPart_CardNew6_OpenNew()
    begin
        DoCardNew(6);
        Assert.AreEqual('OPEN: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardNew 6');
    end;

    [Test]
    procedure ProviderPart_CardEdit1_ViewToHeaderWithoutLines()
    begin
        DoCardEdit(1);
        Assert.AreEqual('OPEN: find@B row@B curr(one)@B H2: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardEdit 1');
    end;

    [Test]
    procedure ProviderPart_CardEdit3_EditToHeaderWithoutLines()
    begin
        DoCardEdit(3);
        Assert.AreEqual('OPEN: find@B row@B curr(one)@B H2: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardEdit 3');
    end;

    [Test]
    procedure ProviderPart_CardEdit5_ViewNoHeader()
    begin
        DoCardEdit(5);
        Assert.AreEqual('OPEN: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardEdit 5');
    end;

    [Test]
    procedure ProviderPart_CardEdit6_OpenNew()
    begin
        DoCardEdit(6);
        Assert.AreEqual('OPEN: new@A curr()@A READ: info= CLOSE:', Log.Result(), 'CardEdit 6');
    end;

    [Test]
    procedure ProviderPart_CardProvider1_ViewToHeaderWithoutLines()
    begin
        DoCardProvider(1);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'CardProvider 1');
    end;

    [Test]
    procedure ProviderPart_CardProvider3_EditToHeaderWithoutLines()
    begin
        DoCardProvider(3);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'CardProvider 3');
    end;

    [Test]
    procedure ProviderPart_CardProvider5_ViewNoHeader()
    begin
        DoCardProvider(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'CardProvider 5');
    end;

    [Test]
    procedure ProviderPart_CardProvider6_OpenNew()
    begin
        DoCardProvider(6);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'CardProvider 6');
    end;

    [Test]
    procedure ProviderPart_EditProviderFactBox1_ViewToHeaderWithoutLines()
    begin
        DoEditProviderFB(1);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'EditProviderFB 1');
    end;

    [Test]
    procedure ProviderPart_EditProviderFactBox3_EditToHeaderWithoutLines()
    begin
        DoEditProviderFB(3);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'EditProviderFB 3');
    end;

    [Test]
    procedure ProviderPart_EditProviderFactBox5_ViewNoHeader()
    begin
        DoEditProviderFB(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'EditProviderFB 5');
    end;

    [Test]
    procedure ProviderPart_EditProviderFactBox6_OpenNew()
    begin
        DoEditProviderFB(6);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false last=false CLOSE:', Log.Result(), 'EditProviderFB 6');
    end;

    local procedure DoDetEdit(S: Integer)
    var
        Host: TestPage "PGR Host Det Edit";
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
        Log.Step('last=' + Format(Host.Det.Last(), 0, 9));
        Log.Step('ACT:');
        Host.Det.Act.Invoke();
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoDetEditContent(S: Integer)
    var
        Host: TestPage "PGR Host Det Edit Content";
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
        Log.Step('last=' + Format(Host.Det.Last(), 0, 9));
        Log.Step('ACT:');
        Host.Det.Act.Invoke();
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoDetNew(S: Integer)
    var
        Host: TestPage "PGR Host Det New";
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
        Log.Step('last=' + Format(Host.Det.Last(), 0, 9));
        Log.Step('ACT:');
        Host.Det.Act.Invoke();
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoCardNew(S: Integer)
    var
        Host: TestPage "PGR Host Card New";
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
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoCardEdit(S: Integer)
    var
        Host: TestPage "PGR Host Card Edit";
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
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoCardProvider(S: Integer)
    var
        Host: TestPage "PGR Host Card Provider";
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
        Log.Step('last=' + Format(Host.Det.Last(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoEditProviderFB(S: Integer)
    var
        Host: TestPage "PGR Host Edit Provider FB";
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
        Log.Step('last=' + Format(Host.Det.Last(), 0, 9));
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
