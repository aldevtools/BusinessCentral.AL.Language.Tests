// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: local "PGR" tables, pages and log (PgrTables.al, PgrParts.al, PgrHosts.al, PgrLog.Codeunit.al); shared Assert
// local object: the trigger declarations and SubPageLink of the part pages are what is under test
//
// WHAT does a page part run, and what does it read from Rec, when the part named in its Provider property
// shows no row? Each test asserts the order of the part's triggers and, per trigger, a filter report
// (the letter after "@", see codeunit "PGR Log").
// The number at the end of a test name is the scenario:
//   1 OpenView, move to a header without lines       2 OpenView, move to a header with a line
//   3 OpenEdit, move to a header without lines       4 OpenView, header with a line, without, and back
//   5 OpenView, no header stored                     6 OpenNew
//   7 as 1, without a detail row under the blank link values
// Shapes: ListPart with and without OnFindRecord, temporary ListPart, CardPart; Provider part read-only or
// editable; both parts in FactBoxes or both in Content; and, as the opposite side, a SubPageLink without Provider.
// Measured on BC 28.5.
codeunit 94053 "PGR Provider Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H1: Record "PGR Header";
        H2: Record "PGR Header";
        Log: Codeunit "PGR Log";
        Assert: Codeunit Assert;

    [Test]
    procedure ProviderPart_Find1_ViewToHeaderWithoutLines()
    begin
        DoFind(1);
        Assert.AreEqual('OPEN: open@A hostcall()@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: hostcall(one)@B hostcall(one)@B curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Find 1');
    end;

    [Test]
    procedure ProviderPart_Find2_ViewToHeaderWithLine()
    begin
        DoFind(2);
        Assert.AreEqual('OPEN: open@A hostcall()@A find@B row@B next@B next@B find@B row@B curr(one)@B H1: hostcall(one)@B info=one READ: info=one first=true CLOSE:', Log.Result(), 'Find 2');
    end;

    [Test]
    procedure ProviderPart_Find3_EditToHeaderWithoutLines()
    begin
        DoFind(3);
        Assert.AreEqual('OPEN: open@A hostcall()@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: hostcall(one)@B hostcall(one)@B curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Find 3');
    end;

    [Test]
    procedure ProviderPart_Find4_ViewLineNoLineAndBack()
    begin
        DoFind(4);
        Assert.AreEqual('OPEN: open@A hostcall()@A find@B row@B next@B next@B find@B row@B curr(one)@B H1: hostcall(one)@B info=one H2: hostcall(one)@B hostcall(one)@B curr()@A info= BACK: hostcall()@A find@B row@B next@B next@B find@B row@B curr(one)@B READ: info=one first=true CLOSE:', Log.Result(), 'Find 4');
    end;

    [Test]
    procedure ProviderPart_Find5_ViewNoHeader()
    begin
        DoFind(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Find 5');
    end;

    [Test]
    procedure ProviderPart_Find6_OpenNew()
    begin
        DoFind(6);
        Assert.AreEqual('OPEN: open@A hostcall()@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Find 6');
    end;

    [Test]
    procedure ProviderPart_Find7_ViewToHeaderWithoutLinesNoBlankRow()
    begin
        DoFind(7);
        Assert.AreEqual('OPEN: open@C hostcall()@C find@D row@D next@D next@D find@D row@D curr(one)@D H2: hostcall(one)@D hostcall(one)@D curr()@C READ: info= first=false CLOSE:', Log.Result(), 'Find 7');
    end;

    [Test]
    procedure ProviderPart_Plain1_ViewToHeaderWithoutLines()
    begin
        DoPlain(1);
        Assert.AreEqual('OPEN: open@A hostcall()@A row@B row@B curr(one)@B H2: hostcall(one)@B hostcall(one)@B curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Plain 1');
    end;

    [Test]
    procedure ProviderPart_Plain2_ViewToHeaderWithLine()
    begin
        DoPlain(2);
        Assert.AreEqual('OPEN: open@A hostcall()@A row@B row@B curr(one)@B H1: hostcall(one)@B info=one READ: info=one first=true CLOSE:', Log.Result(), 'Plain 2');
    end;

    [Test]
    procedure ProviderPart_Plain3_EditToHeaderWithoutLines()
    begin
        DoPlain(3);
        Assert.AreEqual('OPEN: open@A hostcall()@A row@B row@B curr(one)@B H2: hostcall(one)@B hostcall(one)@B curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Plain 3');
    end;

    [Test]
    procedure ProviderPart_Plain4_ViewLineNoLineAndBack()
    begin
        DoPlain(4);
        Assert.AreEqual('OPEN: open@A hostcall()@A row@B row@B curr(one)@B H1: hostcall(one)@B info=one H2: hostcall(one)@B hostcall(one)@B curr()@A info= BACK: hostcall()@A row@B row@B curr(one)@B READ: info=one first=true CLOSE:', Log.Result(), 'Plain 4');
    end;

    [Test]
    procedure ProviderPart_Plain5_ViewNoHeader()
    begin
        DoPlain(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Plain 5');
    end;

    [Test]
    procedure ProviderPart_Plain6_OpenNew()
    begin
        DoPlain(6);
        Assert.AreEqual('OPEN: open@A hostcall()@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Plain 6');
    end;

    [Test]
    procedure ProviderPart_Temp1_ViewToHeaderWithoutLines()
    begin
        DoTemp(1);
        Assert.AreEqual('OPEN: open@E hostcall()@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H2: hostcall(temp10)@G hostcall(temp10)@G curr()@H READ: info= first=false CLOSE:', Log.Result(), 'Temp 1');
    end;

    [Test]
    procedure ProviderPart_Temp2_ViewToHeaderWithLine()
    begin
        DoTemp(2);
        Assert.AreEqual('OPEN: open@E hostcall()@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H1: hostcall(temp10)@G info=temp10 READ: info=temp10 first=true CLOSE:', Log.Result(), 'Temp 2');
    end;

    [Test]
    procedure ProviderPart_Temp3_EditToHeaderWithoutLines()
    begin
        DoTemp(3);
        Assert.AreEqual('OPEN: open@E hostcall()@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H2: hostcall(temp10)@G hostcall(temp10)@G curr()@H READ: info= first=false CLOSE:', Log.Result(), 'Temp 3');
    end;

    [Test]
    procedure ProviderPart_Temp4_ViewLineNoLineAndBack()
    begin
        DoTemp(4);
        Assert.AreEqual('OPEN: open@E hostcall()@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H1: hostcall(temp10)@G info=temp10 H2: hostcall(temp10)@G hostcall(temp10)@G curr()@H info= BACK: hostcall()@H find@G found=true row@G find@G found=true row@G curr(temp10)@G READ: info=temp10 first=true CLOSE:', Log.Result(), 'Temp 4');
    end;

    [Test]
    procedure ProviderPart_Temp5_ViewNoHeader()
    begin
        DoTemp(5);
        Assert.AreEqual('OPEN: open@E curr()@E READ: info= first=false CLOSE:', Log.Result(), 'Temp 5');
    end;

    [Test]
    procedure ProviderPart_Temp6_OpenNew()
    begin
        DoTemp(6);
        Assert.AreEqual('OPEN: open@E hostcall()@E curr()@E READ: info= first=false CLOSE:', Log.Result(), 'Temp 6');
    end;

    [Test]
    procedure ProviderPart_Card1_ViewToHeaderWithoutLines()
    begin
        DoCard(1);
        Assert.AreEqual('OPEN: open@A find@B row@B curr(one)@B H2: curr()@A READ: info= CLOSE:', Log.Result(), 'Card 1');
    end;

    [Test]
    procedure ProviderPart_Card2_ViewToHeaderWithLine()
    begin
        DoCard(2);
        Assert.AreEqual('OPEN: open@A find@B row@B curr(one)@B H1: info=one READ: info=one CLOSE:', Log.Result(), 'Card 2');
    end;

    [Test]
    procedure ProviderPart_Card3_EditToHeaderWithoutLines()
    begin
        DoCard(3);
        Assert.AreEqual('OPEN: open@A find@B row@B curr(one)@B H2: curr()@A READ: info= CLOSE:', Log.Result(), 'Card 3');
    end;

    [Test]
    procedure ProviderPart_Card4_ViewLineNoLineAndBack()
    begin
        DoCard(4);
        Assert.AreEqual('OPEN: open@A find@B row@B curr(one)@B H1: info=one H2: curr()@A info= BACK: find@B row@B curr(one)@B READ: info=one CLOSE:', Log.Result(), 'Card 4');
    end;

    [Test]
    procedure ProviderPart_Card5_ViewNoHeader()
    begin
        DoCard(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= CLOSE:', Log.Result(), 'Card 5');
    end;

    [Test]
    procedure ProviderPart_Card6_OpenNew()
    begin
        DoCard(6);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= CLOSE:', Log.Result(), 'Card 6');
    end;

    [Test]
    procedure ProviderPart_EditLines1_ViewToHeaderWithoutLines()
    begin
        DoEditLines(1);
        Assert.AreEqual('OPEN: open@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H2: curr()@H READ: info= first=false CLOSE:', Log.Result(), 'EditLines 1');
    end;

    [Test]
    procedure ProviderPart_EditLines2_ViewToHeaderWithLine()
    begin
        DoEditLines(2);
        Assert.AreEqual('OPEN: open@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H1: info=temp10 READ: info=temp10 first=true CLOSE:', Log.Result(), 'EditLines 2');
    end;

    [Test]
    procedure ProviderPart_EditLines3_EditToHeaderWithoutLines()
    begin
        DoEditLines(3);
        Assert.AreEqual('OPEN: open@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H2: find@I found=true row@J find@J found=true row@J curr(temp0)@J READ: info=temp0 first=true CLOSE:', Log.Result(), 'EditLines 3');
    end;

    [Test]
    procedure ProviderPart_EditLines4_ViewLineNoLineAndBack()
    begin
        DoEditLines(4);
        Assert.AreEqual('OPEN: open@E find@F found=true row@G find@G found=true row@G curr(temp10)@G H1: info=temp10 H2: curr()@H info= BACK: find@G found=true row@G find@G found=true row@G curr(temp10)@G READ: info=temp10 first=true CLOSE:', Log.Result(), 'EditLines 4');
    end;

    [Test]
    procedure ProviderPart_EditLines5_ViewNoHeader()
    begin
        DoEditLines(5);
        Assert.AreEqual('OPEN: open@E curr()@E READ: info= first=false CLOSE:', Log.Result(), 'EditLines 5');
    end;

    [Test]
    procedure ProviderPart_EditLines6_OpenNew()
    begin
        DoEditLines(6);
        Assert.AreEqual('OPEN: open@E find@K found=true row@J find@J found=true row@J curr(temp0)@J READ: info=temp0 first=true CLOSE:', Log.Result(), 'EditLines 6');
    end;

    [Test]
    procedure ProviderPart_BothFactBoxes1_ViewToHeaderWithoutLines()
    begin
        DoBothFB(1);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothFB 1');
    end;

    [Test]
    procedure ProviderPart_BothFactBoxes2_ViewToHeaderWithLine()
    begin
        DoBothFB(2);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H1: info=one READ: info=one first=true CLOSE:', Log.Result(), 'BothFB 2');
    end;

    [Test]
    procedure ProviderPart_BothFactBoxes3_EditToHeaderWithoutLines()
    begin
        DoBothFB(3);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothFB 3');
    end;

    [Test]
    procedure ProviderPart_BothFactBoxes4_ViewLineNoLineAndBack()
    begin
        DoBothFB(4);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H1: info=one H2: curr()@A info= BACK: find@B row@B next@B next@B find@B row@B curr(one)@B READ: info=one first=true CLOSE:', Log.Result(), 'BothFB 4');
    end;

    [Test]
    procedure ProviderPart_BothFactBoxes5_ViewNoHeader()
    begin
        DoBothFB(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothFB 5');
    end;

    [Test]
    procedure ProviderPart_BothFactBoxes6_OpenNew()
    begin
        DoBothFB(6);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothFB 6');
    end;

    [Test]
    procedure ProviderPart_BothContent1_ViewToHeaderWithoutLines()
    begin
        DoBothContent(1);
        Assert.AreEqual('OPEN: open@A find@L row@L next@L next@L find@L row@L curr(one)@L H2: curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothContent 1');
    end;

    [Test]
    procedure ProviderPart_BothContent2_ViewToHeaderWithLine()
    begin
        DoBothContent(2);
        Assert.AreEqual('OPEN: open@A find@L row@L next@L next@L find@L row@L curr(one)@L H1: info=one READ: info=one first=true CLOSE:', Log.Result(), 'BothContent 2');
    end;

    [Test]
    procedure ProviderPart_BothContent3_EditToHeaderWithoutLines()
    begin
        DoBothContent(3);
        Assert.AreEqual('OPEN: open@A find@L row@L next@L next@L find@L row@L curr(one)@L H2: curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothContent 3');
    end;

    [Test]
    procedure ProviderPart_BothContent4_ViewLineNoLineAndBack()
    begin
        DoBothContent(4);
        Assert.AreEqual('OPEN: open@A find@L row@L next@L next@L find@L row@L curr(one)@L H1: info=one H2: curr()@A info= BACK: find@L row@L next@L next@L find@L row@L curr(one)@L READ: info=one first=true CLOSE:', Log.Result(), 'BothContent 4');
    end;

    [Test]
    procedure ProviderPart_BothContent5_ViewNoHeader()
    begin
        DoBothContent(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothContent 5');
    end;

    [Test]
    procedure ProviderPart_BothContent6_OpenNew()
    begin
        DoBothContent(6);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'BothContent 6');
    end;

    [Test]
    procedure DirectLinkPart_Direct1_ViewToHeaderWithoutLines()
    begin
        DoDirect(1);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: find@M curr()@M READ: info= first=false CLOSE:', Log.Result(), 'Direct 1');
    end;

    [Test]
    procedure DirectLinkPart_Direct2_ViewToHeaderWithLine()
    begin
        DoDirect(2);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H1: info=one READ: info=one first=true CLOSE:', Log.Result(), 'Direct 2');
    end;

    [Test]
    procedure DirectLinkPart_Direct3_EditToHeaderWithoutLines()
    begin
        DoDirect(3);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H2: find@M curr()@M READ: info= first=false CLOSE:', Log.Result(), 'Direct 3');
    end;

    [Test]
    procedure DirectLinkPart_Direct4_ViewLineNoLineAndBack()
    begin
        DoDirect(4);
        Assert.AreEqual('OPEN: open@A find@B row@B next@B next@B find@B row@B curr(one)@B H1: info=one H2: find@M curr()@M info= BACK: find@B row@B next@B next@B find@B row@B curr(one)@B READ: info=one first=true CLOSE:', Log.Result(), 'Direct 4');
    end;

    [Test]
    procedure DirectLinkPart_Direct5_ViewNoHeader()
    begin
        DoDirect(5);
        Assert.AreEqual('OPEN: open@A curr()@A READ: info= first=false CLOSE:', Log.Result(), 'Direct 5');
    end;

    [Test]
    procedure DirectLinkPart_Direct6_OpenNew()
    begin
        DoDirect(6);
        Assert.AreEqual('OPEN: open@A find@N row@N next@N next@N find@N row@N curr(blank)@N READ: info=blank first=true CLOSE:', Log.Result(), 'Direct 6');
    end;

    [Test]
    procedure DirectLinkPart_DirectTemp5_ViewNoHeader()
    begin
        DoDirectTemp(5);
        Assert.AreEqual('OPEN: open@E curr()@E READ: info= first=false CLOSE:', Log.Result(), 'DirectTemp 5');
    end;

    [Test]
    procedure DirectLinkPart_DirectTemp6_OpenNew()
    begin
        DoDirectTemp(6);
        Assert.AreEqual('OPEN: open@E find@K found=true row@J find@J found=true row@J curr(temp0)@J READ: info=temp0 first=true CLOSE:', Log.Result(), 'DirectTemp 6');
    end;

    local procedure DoFind(S: Integer)
    var
        Host: TestPage "PGR Host Find";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoPlain(S: Integer)
    var
        Host: TestPage "PGR Host Plain";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoTemp(S: Integer)
    var
        Host: TestPage "PGR Host Temp";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoCard(S: Integer)
    var
        Host: TestPage "PGR Host Card Part";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoEditLines(S: Integer)
    var
        Host: TestPage "PGR Host Edit Lines";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoBothFB(S: Integer)
    var
        Host: TestPage "PGR Host Both FB";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoBothContent(S: Integer)
    var
        Host: TestPage "PGR Host Both Content";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoDirect(S: Integer)
    var
        Host: TestPage "PGR Host Direct";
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
        if S in [2, 4] then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        if S in [1, 3, 4, 7] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        if S = 4 then begin
            Log.Step('info=' + Host.Det.Info.Value());
            Log.Step('BACK:');
            Host.GoToRecord(H1);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoDirectTemp(S: Integer)
    var
        Host: TestPage "PGR Host Direct Temp";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        if S = 6 then
            Host.OpenNew()
        else
            Host.OpenView();
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('first=' + Format(Host.Det.First(), 0, 9));
        Log.Step('CLOSE:');
        Host.Close();
    end;

    // H1 has line 10 and detail row 1; H2 has no line. Detail row 2 holds the blank link values.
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
            H1."Int Key" := 10;
            H1."Code Key" := 'K1';
            H1."Guid Key" := G;
            H1.Insert();
            Clear(H2);
            H2."No." := 'H2';
            H2."Int Key" := 77;
            H2."Code Key" := 'K7';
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
        if S <> 7 then begin
            Clear(Det);
            Det."Entry No." := 2;
            Det.Info := 'blank';
            Det.Insert();
        end;
        Commit();
        Log.Reset();
    end;
}
