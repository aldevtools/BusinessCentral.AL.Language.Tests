// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: local "PGR" tables, pages and log (PgrTables.al, PgrParts.al, PgrLinkParts.al, PgrLog.Codeunit.al); shared Assert
// local object: the part properties and the SubPageLink of the hosts are what is under test
//
// WHAT does a page part read from Rec, and what does it run, when the part named in its Provider property shows
// no row, with (a) two of InsertAllowed, ModifyAllowed, DeleteAllowed false and (b) a const or filter entry in
// SubPageLink, beside or instead of the field entries? Reports are the short form of codeunit "PGR Log".
// The number at the end of a test name is the scenario:
//   1 OpenView, move to a header without lines       3 OpenEdit, move to a header without lines
//   4 OpenView, header with a line, without, and back 5 OpenView, no header stored
//   6 OpenNew
// Measured on BC 28.5.
codeunit 94056 "PGR Provider Link Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H1: Record "PGR Header";
        H2: Record "PGR Header";
        Log: Codeunit "PGR Log";
        Assert: Codeunit Assert;

    [Test]
    procedure ProviderPart_NoInsertModify1_ViewToHeaderWithoutLines()
    begin
        DoNoInsertModify(1);
        Assert.AreEqual(Moved(), Log.Result(), 'NoInsertModify 1');
    end;

    [Test]
    procedure ProviderPart_NoInsertModify3_EditToHeaderWithoutLines()
    begin
        DoNoInsertModify(3);
        Assert.AreEqual(Moved(), Log.Result(), 'NoInsertModify 3');
    end;

    [Test]
    procedure ProviderPart_NoInsertModify5_ViewNoHeader()
    begin
        DoNoInsertModify(5);
        Assert.AreEqual(Empty(), Log.Result(), 'NoInsertModify 5');
    end;

    [Test]
    procedure ProviderPart_NoInsertModify6_OpenNew()
    begin
        DoNoInsertModify(6);
        Assert.AreEqual(Empty(), Log.Result(), 'NoInsertModify 6');
    end;

    [Test]
    procedure ProviderPart_NoInsertDelete1_ViewToHeaderWithoutLines()
    begin
        DoNoInsertDelete(1);
        Assert.AreEqual(Moved(), Log.Result(), 'NoInsertDelete 1');
    end;

    [Test]
    procedure ProviderPart_NoInsertDelete3_EditToHeaderWithoutLines()
    begin
        DoNoInsertDelete(3);
        Assert.AreEqual(Moved(), Log.Result(), 'NoInsertDelete 3');
    end;

    [Test]
    procedure ProviderPart_NoInsertDelete5_ViewNoHeader()
    begin
        DoNoInsertDelete(5);
        Assert.AreEqual(Empty(), Log.Result(), 'NoInsertDelete 5');
    end;

    [Test]
    procedure ProviderPart_NoInsertDelete6_OpenNew()
    begin
        DoNoInsertDelete(6);
        Assert.AreEqual(Empty(), Log.Result(), 'NoInsertDelete 6');
    end;

    [Test]
    procedure ProviderPart_NoModifyDelete1_ViewToHeaderWithoutLines()
    begin
        DoNoModifyDelete(1);
        Assert.AreEqual(Moved(), Log.Result(), 'NoModifyDelete 1');
    end;

    [Test]
    procedure ProviderPart_NoModifyDelete3_EditToHeaderWithoutLines()
    begin
        DoNoModifyDelete(3);
        Assert.AreEqual(Moved(), Log.Result(), 'NoModifyDelete 3');
    end;

    [Test]
    procedure ProviderPart_NoModifyDelete5_ViewNoHeader()
    begin
        DoNoModifyDelete(5);
        Assert.AreEqual(Empty(), Log.Result(), 'NoModifyDelete 5');
    end;

    [Test]
    procedure ProviderPart_NoModifyDelete6_OpenNew()
    begin
        DoNoModifyDelete(6);
        Assert.AreEqual(Empty(), Log.Result(), 'NoModifyDelete 6');
    end;

    [Test]
    procedure ProviderPart_Const1_ViewToHeaderWithoutLines()
    begin
        DoConst(1);
        Assert.AreEqual(Opened('@0/1[10,K1,,1]') + ' H2: curr()@0/4 READ: info= CLOSE:', Log.Result(), 'Const 1');
    end;

    [Test]
    procedure ProviderPart_Const4_ViewLineNoLineAndBack()
    begin
        DoConst(4);
        Assert.AreEqual(Opened('@0/1[10,K1,,1]') + ' H1: H2: curr()@0/4 READ: info= BACK: ' + Loaded('@0/1[10,K1,,1]') + ' info=kindone CLOSE:', Log.Result(), 'Const 4');
    end;

    [Test]
    procedure ProviderPart_Const5_ViewNoHeader()
    begin
        DoConst(5);
        Assert.AreEqual('OPEN: open@0/4 curr()@0/4 READ: info= CLOSE:', Log.Result(), 'Const 5');
    end;

    [Test]
    procedure ProviderPart_Const6_OpenNew()
    begin
        DoConst(6);
        Assert.AreEqual('OPEN: open@0/4 curr()@0/4 READ: info= CLOSE:', Log.Result(), 'Const 6');
    end;

    [Test]
    procedure ProviderPart_Filter1_ViewToHeaderWithoutLines()
    begin
        DoFilter(1);
        Assert.AreEqual(Opened('@0/1[10,K1,,1|2]') + ' H2: curr()@0/4 READ: info= CLOSE:', Log.Result(), 'Filter 1');
    end;

    [Test]
    procedure ProviderPart_Filter4_ViewLineNoLineAndBack()
    begin
        DoFilter(4);
        Assert.AreEqual(Opened('@0/1[10,K1,,1|2]') + ' H1: H2: curr()@0/4 READ: info= BACK: ' + Loaded('@0/1[10,K1,,1|2]') + ' info=kindone CLOSE:', Log.Result(), 'Filter 4');
    end;

    [Test]
    procedure ProviderPart_Filter5_ViewNoHeader()
    begin
        DoFilter(5);
        Assert.AreEqual('OPEN: open@0/4 curr()@0/4 READ: info= CLOSE:', Log.Result(), 'Filter 5');
    end;

    [Test]
    procedure ProviderPart_Filter6_OpenNew()
    begin
        DoFilter(6);
        Assert.AreEqual('OPEN: open@0/4 curr()@0/4 READ: info= CLOSE:', Log.Result(), 'Filter 6');
    end;

    [Test]
    procedure ProviderPart_OnlyConst1_ViewToHeaderWithoutLines()
    begin
        DoOnlyConst(1);
        Assert.AreEqual('OPEN: open@0/4 ' + LoadedTwo('@0/2[,,,1]') + ' H2: curr()@0/4 READ: info= CLOSE:', Log.Result(), 'OnlyConst 1');
    end;

    [Test]
    procedure ProviderPart_OnlyConst4_ViewLineNoLineAndBack()
    begin
        DoOnlyConst(4);
        Assert.AreEqual('OPEN: open@0/4 ' + LoadedTwo('@0/2[,,,1]') + ' H1: H2: curr()@0/4 READ: info= BACK: ' + LoadedTwo('@0/2[,,,1]') + ' info=kindone CLOSE:', Log.Result(), 'OnlyConst 4');
    end;

    [Test]
    procedure ProviderPart_OnlyConst5_ViewNoHeader()
    begin
        DoOnlyConst(5);
        Assert.AreEqual('OPEN: open@0/4 curr()@0/4 READ: info= CLOSE:', Log.Result(), 'OnlyConst 5');
    end;

    [Test]
    procedure ProviderPart_OnlyConst6_OpenNew()
    begin
        DoOnlyConst(6);
        Assert.AreEqual('OPEN: open@0/4 curr()@0/4 READ: info= CLOSE:', Log.Result(), 'OnlyConst 6');
    end;

    // A temporary part with two of the three Allowed properties false, moved to a header without lines.
    local procedure Moved(): Text
    begin
        exit('OPEN: open@0/0 find@0/0[10,K1,G,] found=true row@4/1[10,K1,G,] find@4/1[10,K1,G,] found=true row@4/1[10,K1,G,] curr(temp10)@4/1[10,K1,G,] H2: new@4/1 curr()@4/1 READ: info= first=false CLOSE:');
    end;

    // The same part when the host never had a line.
    local procedure Empty(): Text
    begin
        exit('OPEN: open@0/0 new@0/0 curr()@0/0 READ: info= first=false CLOSE:');
    end;

    local procedure Opened(T: Text): Text
    begin
        exit('OPEN: open@0/4 ' + Loaded(T));
    end;

    // One row under the link: what "PGR Det Find" runs when it loads it.
    local procedure Loaded(T: Text): Text
    begin
        exit('find' + T + ' row' + T + ' next' + T + ' next' + T + ' find' + T + ' row' + T + ' curr(kindone)' + T);
    end;

    // Two rows under the link.
    local procedure LoadedTwo(T: Text): Text
    begin
        exit('find' + T + ' row' + T + ' next' + T + ' row' + T + ' next' + T + ' row' + T + ' next' + T + ' find' + T + ' row' + T + ' curr(kindone)' + T);
    end;

    local procedure DoNoInsertModify(S: Integer)
    var
        Host: TestPage "PGR Host No Insert Modify";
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

    local procedure DoNoInsertDelete(S: Integer)
    var
        Host: TestPage "PGR Host No Insert Delete";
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

    local procedure DoNoModifyDelete(S: Integer)
    var
        Host: TestPage "PGR Host No Modify Delete";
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

    local procedure DoConst(S: Integer)
    var
        Host: TestPage "PGR Host Const";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        if S = 6 then
            Host.OpenNew()
        else
            Host.OpenView();
        if S = 4 then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
        end;
        if S in [1, 4] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        if S = 4 then begin
            Log.Step('BACK:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoFilter(S: Integer)
    var
        Host: TestPage "PGR Host Filter";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        if S = 6 then
            Host.OpenNew()
        else
            Host.OpenView();
        if S = 4 then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
        end;
        if S in [1, 4] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        if S = 4 then begin
            Log.Step('BACK:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure DoOnlyConst(S: Integer)
    var
        Host: TestPage "PGR Host Only Const";
    begin
        Initialize(S);
        Log.Step('OPEN:');
        if S = 6 then
            Host.OpenNew()
        else
            Host.OpenView();
        if S = 4 then begin
            Log.Step('H1:');
            Host.GoToRecord(H1);
        end;
        if S in [1, 4] then begin
            Log.Step('H2:');
            Host.GoToRecord(H2);
        end;
        Log.Step('READ:');
        Log.Step('info=' + Host.Det.Info.Value());
        if S = 4 then begin
            Log.Step('BACK:');
            Host.GoToRecord(H1);
            Log.Step('info=' + Host.Det.Info.Value());
        end;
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
        Add(1, 10, 'K1', G, 0, 'one');
        Add(2, 0, '', EmptyGuid(), 0, 'blank');
        Add(3, 10, 'K1', G, 1, 'kindone');
        Add(4, 0, '', EmptyGuid(), 1, 'blankkind');
        Commit();
        Log.Reset();
        Log.ShortReports();
    end;

    local procedure EmptyGuid() G: Guid
    begin
    end;

    local procedure Add(No: Integer; IntRef: Integer; CodeRef: Code[10]; GuidRef: Guid; Kind: Integer; Info: Text[30])
    var
        Det: Record "PGR Detail";
    begin
        Det."Entry No." := No;
        Det."Int Ref" := IntRef;
        Det."Code Ref" := CodeRef;
        Det."Guid Ref" := GuidRef;
        Det.Kind := Kind;
        Det.Info := Info;
        Det.Insert();
    end;
}
