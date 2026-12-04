// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnode/xmlnode-selectsinglenode-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10153); every literal asserted below is what those tiers produced. The corpus CI matrix checks it again.
// Facts: SelectNodes and SelectSingleNode with an attribute as the context node evaluate no XPath. Receivers: an XmlNode that
// holds an attribute (from XmlDocument.SelectSingleNode, from a SelectNodes list, from XmlAttribute.AsXmlNode, a detached
// attribute, an attribute of an element in no document, a namespace declaration) and an XmlAttribute (attached, detached).
// With the result used both answer false, SelectNodes leaves an empty list, and the last error stays as it was (cleared, or
// an earlier one). As a statement both raise 'The requested operation is not supported.' (NotSupportedOperation), with and
// without a namespace manager, also for a path that is no XPath; from an element the same statements succeed or raise the
// XPath errors (Control_Element_*). Paths: up the tree, the node itself, absolute, other relative paths, paths that are no XPath.
// BC versions: 27, 28, 29

codeunit 74027 "LT Xml Attr XPath Context"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Doc: XmlDocument;
        N: XmlNode;
        A: XmlAttribute;
        OnAttr: Boolean;

    local procedure Setup(Kind: Integer)
    var
        Root: XmlElement;
        L: XmlNodeList;
    begin
        XmlDocument.ReadFrom('<r xmlns:n="urn:n" p="1" x="2" n:q="3"><c k="a"/><c k="b"><d/></c><n:c k="ns"/><x/></r>', Doc);
        Doc.GetRoot(Root);
        Clear(N);
        Clear(A);
        OnAttr := Kind in [3, 6];
        case Kind of
            1:
                Doc.SelectSingleNode('/r/@x', N);
            2:
                begin
                    Doc.SelectNodes('/r/@x', L);
                    L.Get(1, N);
                end;
            3:
                Root.Attributes().Get('x', A);
            4:
                begin
                    Root.Attributes().Get('x', A);
                    N := A.AsXmlNode();
                end;
            5:
                N := XmlAttribute.Create('x', '2').AsXmlNode();
            6:
                A := XmlAttribute.Create('x', '2');
            7:
                begin
                    Root := XmlElement.Create('e');
                    Root.SetAttribute('x', '2');
                    Root.Attributes().Get('x', A);
                    N := A.AsXmlNode();
                end;
            8:
                begin
                    Root.Attributes().Get(1, A);
                    N := A.AsXmlNode();
                end;
            9:
                Doc.SelectSingleNode('/r/c[2]', N);
        end;
    end;

    // '<single>|<nodes>:<count>|<last error>' for a call whose result is used, the last error cleared before each call.
    local procedure Cell(P: Text): Text
    var
        F: XmlNode;
        L: XmlNodeList;
        Ok: Boolean;
        S: Text;
    begin
        ClearLastError();
        if OnAttr then
            Ok := A.SelectSingleNode(P, F)
        else
            Ok := N.SelectSingleNode(P, F);
        S := Format(Ok);
        if Ok then
            S += ':found';
        if OnAttr then
            Ok := A.SelectNodes(P, L)
        else
            Ok := N.SelectNodes(P, L);
        exit(S + '|' + Format(Ok) + ':' + Format(L.Count()) + '|' + GetLastErrorText());
    end;

    local procedure CellNs(P: Text): Text
    var
        F: XmlNode;
        L: XmlNodeList;
        Mgr: XmlNamespaceManager;
        Ok: Boolean;
        S: Text;
    begin
        Mgr.NameTable(Doc.NameTable());
        Mgr.AddNamespace('m', 'urn:n');
        ClearLastError();
        if OnAttr then
            Ok := A.SelectSingleNode(P, Mgr, F)
        else
            Ok := N.SelectSingleNode(P, Mgr, F);
        S := Format(Ok);
        if Ok then
            S += ':found';
        if OnAttr then
            Ok := A.SelectNodes(P, Mgr, L)
        else
            Ok := N.SelectNodes(P, Mgr, L);
        exit(S + '|' + Format(Ok) + ':' + Format(L.Count()) + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure StmtSingle(P: Text)
    var
        F: XmlNode;
    begin
        if OnAttr then
            A.SelectSingleNode(P, F)
        else
            N.SelectSingleNode(P, F);
    end;

    [TryFunction]
    local procedure StmtNodes(P: Text)
    var
        L: XmlNodeList;
    begin
        if OnAttr then
            A.SelectNodes(P, L)
        else
            N.SelectNodes(P, L);
    end;

    [TryFunction]
    local procedure StmtSingleNs(P: Text)
    var
        F: XmlNode;
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('m', 'urn:n');
        if OnAttr then
            A.SelectSingleNode(P, Mgr, F)
        else
            N.SelectSingleNode(P, Mgr, F);
    end;

    [TryFunction]
    local procedure StmtNodesNs(P: Text)
    var
        L: XmlNodeList;
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('m', 'urn:n');
        if OnAttr then
            A.SelectNodes(P, Mgr, L)
        else
            N.SelectNodes(P, Mgr, L);
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('noerr');
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    // '<SelectSingleNode statement>/<SelectNodes statement>': 'noerr' or the error text and code.
    local procedure Stmt(P: Text): Text
    var
        S: Text;
    begin
        ClearLastError();
        S := Outcome(StmtSingle(P));
        ClearLastError();
        exit(S + '/' + Outcome(StmtNodes(P)));
    end;

    local procedure StmtManager(): Text
    var
        S: Text;
    begin
        ClearLastError();
        S := Outcome(StmtSingleNs('..'));
        ClearLastError();
        exit(S + '/' + Outcome(StmtNodesNs('..')));
    end;

    [TryFunction]
    local procedure Fail()
    begin
        Error('prior');
    end;

    // An earlier last error, then a call whose result is used: SelectSingleNode('..') and SelectNodes('[[').
    local procedure KeptLastError(): Text
    var
        F: XmlNode;
        L: XmlNodeList;
        Ok: Boolean;
        S: Text;
    begin
        if Fail() then;
        if OnAttr then
            Ok := A.SelectSingleNode('..', F)
        else
            Ok := N.SelectSingleNode('..', F);
        S := Format(Ok) + '|' + GetLastErrorText();
        if Fail() then;
        if OnAttr then
            Ok := A.SelectNodes('[[', L)
        else
            Ok := N.SelectNodes('[[', L);
        exit(S + '/' + Format(Ok) + ':' + Format(L.Count()) + '|' + GetLastErrorText());
    end;

    [Test]
    procedure Issue_Repro_ParentOfAttribute()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        N2: XmlNode;
        A2: XmlAttribute;
        Ok: Boolean;
        S: Text;
    begin
        XmlDocument.ReadFrom('<r><b id=''1''>x</b><b id=''2''>y</b><c>z</c><d><b id=''3''>w</b></d></r>', D);
        D.SelectSingleNode('/r/b[1]/@id', N2);
        Ok := N2.SelectSingleNode('..', N2);
        if N2.IsXmlElement() then begin
            S := N2.AsXmlElement().Name();
            if N2.AsXmlElement().Attributes().Get('id', A2) then
                S += '|' + A2.Value();
        end;
        Observer.Observe('found', Format(Ok));
        Observer.Observe('element', S);
        Observer.Observe('still_attribute', Format(N2.IsXmlAttribute()));
        Observer.Expect('found', 'No');
        Observer.Expect('element', '');
        Observer.Expect('still_attribute', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Element_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(9);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('[['));
        Observer.Observe('p4', Stmt('zzz'));
        Observer.Expect('p1', 'noerr/noerr');
        Observer.Expect('p2', 'noerr/noerr');
        Observer.Expect('p3', 'Expression must evaluate to a node-set.|Xml:XPath/Expression must evaluate to a node-set.|Xml:XPath');
        Observer.Expect('p4', 'The XPath query ''zzz'' does not match any nodes.|InvalidXPathSelection/noerr');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Element_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(9);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('d'));
        Observer.Observe('kept', KeptLastError());
        Observer.Expect('p1', 'Yes:found|Yes:1|');
        Observer.Expect('p2', 'Yes:found|Yes:1|');
        Observer.Expect('kept', 'Yes|prior/No:0|Expression must evaluate to a node-set.');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromSelect_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromSelect_OtherPaths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1);
        Observer.Observe('p1', Cell('../@*'));
        Observer.Observe('p2', Cell('@*'));
        Observer.Observe('p3', Cell('../c'));
        Observer.Observe('p4', Cell('parent::r'));
        Observer.Observe('p5', Cell('text()'));
        Observer.Observe('p6', Cell('preceding-sibling::*'));
        Observer.Observe('p7', Cell('../zzz'));
        Observer.Observe('p8', Cell('../c[@k=''b'']'));
        Observer.Observe('p9', Cell('../c[1] | ../c[2]'));
        Observer.Observe('p10', Cell('/'));
        Observer.Observe('p11', Cell('ancestor::r'));
        Observer.Observe('p12', Cell('../c[@k=''b'']/d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Expect('p9', 'No|No:0|');
        Observer.Expect('p10', 'No|No:0|');
        Observer.Expect('p11', 'No|No:0|');
        Observer.Expect('p12', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromSelect_NoXPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1);
        Observer.Observe('p1', Cell(''));
        Observer.Observe('p2', Cell('[['));
        Observer.Observe('p3', Cell('///'));
        Observer.Observe('p4', Cell('count(../c)'));
        Observer.Observe('p5', Cell('string(.)'));
        Observer.Observe('p6', Cell('../zz:c'));
        Observer.Observe('p7', Cell('nofunction()'));
        Observer.Observe('p8', Cell(' '));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromSelect_Manager()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1);
        Observer.Observe('p1', CellNs('..'));
        Observer.Observe('p2', CellNs('../m:c'));
        Observer.Observe('p3', CellNs('../n:c'));
        Observer.Observe('p4', CellNs('../@m:q'));
        Observer.Observe('p5', CellNs('../zz:c'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromSelect_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromSelect_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromList_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(2);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromList_OtherPaths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(2);
        Observer.Observe('p1', Cell('../@*'));
        Observer.Observe('p2', Cell('@*'));
        Observer.Observe('p3', Cell('../c'));
        Observer.Observe('p4', Cell('parent::r'));
        Observer.Observe('p5', Cell('text()'));
        Observer.Observe('p6', Cell('preceding-sibling::*'));
        Observer.Observe('p7', Cell('../zzz'));
        Observer.Observe('p8', Cell('../c[@k=''b'']'));
        Observer.Observe('p9', Cell('../c[1] | ../c[2]'));
        Observer.Observe('p10', Cell('/'));
        Observer.Observe('p11', Cell('ancestor::r'));
        Observer.Observe('p12', Cell('../c[@k=''b'']/d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Expect('p9', 'No|No:0|');
        Observer.Expect('p10', 'No|No:0|');
        Observer.Expect('p11', 'No|No:0|');
        Observer.Expect('p12', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromList_NoXPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(2);
        Observer.Observe('p1', Cell(''));
        Observer.Observe('p2', Cell('[['));
        Observer.Observe('p3', Cell('///'));
        Observer.Observe('p4', Cell('count(../c)'));
        Observer.Observe('p5', Cell('string(.)'));
        Observer.Observe('p6', Cell('../zz:c'));
        Observer.Observe('p7', Cell('nofunction()'));
        Observer.Observe('p8', Cell(' '));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromList_Manager()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(2);
        Observer.Observe('p1', CellNs('..'));
        Observer.Observe('p2', CellNs('../m:c'));
        Observer.Observe('p3', CellNs('../n:c'));
        Observer.Observe('p4', CellNs('../@m:q'));
        Observer.Observe('p5', CellNs('../zz:c'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromList_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(2);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeFromList_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(2);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(3);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_OtherPaths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(3);
        Observer.Observe('p1', Cell('../@*'));
        Observer.Observe('p2', Cell('@*'));
        Observer.Observe('p3', Cell('../c'));
        Observer.Observe('p4', Cell('parent::r'));
        Observer.Observe('p5', Cell('text()'));
        Observer.Observe('p6', Cell('preceding-sibling::*'));
        Observer.Observe('p7', Cell('../zzz'));
        Observer.Observe('p8', Cell('../c[@k=''b'']'));
        Observer.Observe('p9', Cell('../c[1] | ../c[2]'));
        Observer.Observe('p10', Cell('/'));
        Observer.Observe('p11', Cell('ancestor::r'));
        Observer.Observe('p12', Cell('../c[@k=''b'']/d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Expect('p9', 'No|No:0|');
        Observer.Expect('p10', 'No|No:0|');
        Observer.Expect('p11', 'No|No:0|');
        Observer.Expect('p12', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_NoXPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(3);
        Observer.Observe('p1', Cell(''));
        Observer.Observe('p2', Cell('[['));
        Observer.Observe('p3', Cell('///'));
        Observer.Observe('p4', Cell('count(../c)'));
        Observer.Observe('p5', Cell('string(.)'));
        Observer.Observe('p6', Cell('../zz:c'));
        Observer.Observe('p7', Cell('nofunction()'));
        Observer.Observe('p8', Cell(' '));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Manager()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(3);
        Observer.Observe('p1', CellNs('..'));
        Observer.Observe('p2', CellNs('../m:c'));
        Observer.Observe('p3', CellNs('../n:c'));
        Observer.Observe('p4', CellNs('../@m:q'));
        Observer.Observe('p5', CellNs('../zz:c'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(3);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(3);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeAsXmlNode_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(4);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeAsXmlNode_OtherPaths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(4);
        Observer.Observe('p1', Cell('../@*'));
        Observer.Observe('p2', Cell('@*'));
        Observer.Observe('p3', Cell('../c'));
        Observer.Observe('p4', Cell('parent::r'));
        Observer.Observe('p5', Cell('text()'));
        Observer.Observe('p6', Cell('preceding-sibling::*'));
        Observer.Observe('p7', Cell('../zzz'));
        Observer.Observe('p8', Cell('../c[@k=''b'']'));
        Observer.Observe('p9', Cell('../c[1] | ../c[2]'));
        Observer.Observe('p10', Cell('/'));
        Observer.Observe('p11', Cell('ancestor::r'));
        Observer.Observe('p12', Cell('../c[@k=''b'']/d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Expect('p9', 'No|No:0|');
        Observer.Expect('p10', 'No|No:0|');
        Observer.Expect('p11', 'No|No:0|');
        Observer.Expect('p12', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeAsXmlNode_NoXPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(4);
        Observer.Observe('p1', Cell(''));
        Observer.Observe('p2', Cell('[['));
        Observer.Observe('p3', Cell('///'));
        Observer.Observe('p4', Cell('count(../c)'));
        Observer.Observe('p5', Cell('string(.)'));
        Observer.Observe('p6', Cell('../zz:c'));
        Observer.Observe('p7', Cell('nofunction()'));
        Observer.Observe('p8', Cell(' '));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeAsXmlNode_Manager()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(4);
        Observer.Observe('p1', CellNs('..'));
        Observer.Observe('p2', CellNs('../m:c'));
        Observer.Observe('p3', CellNs('../n:c'));
        Observer.Observe('p4', CellNs('../@m:q'));
        Observer.Observe('p5', CellNs('../zz:c'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeAsXmlNode_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(4);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeAsXmlNode_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(4);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeDetached_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(5);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeDetached_OtherPaths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(5);
        Observer.Observe('p1', Cell('../@*'));
        Observer.Observe('p2', Cell('@*'));
        Observer.Observe('p3', Cell('../c'));
        Observer.Observe('p4', Cell('parent::r'));
        Observer.Observe('p5', Cell('text()'));
        Observer.Observe('p6', Cell('preceding-sibling::*'));
        Observer.Observe('p7', Cell('../zzz'));
        Observer.Observe('p8', Cell('../c[@k=''b'']'));
        Observer.Observe('p9', Cell('../c[1] | ../c[2]'));
        Observer.Observe('p10', Cell('/'));
        Observer.Observe('p11', Cell('ancestor::r'));
        Observer.Observe('p12', Cell('../c[@k=''b'']/d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Expect('p9', 'No|No:0|');
        Observer.Expect('p10', 'No|No:0|');
        Observer.Expect('p11', 'No|No:0|');
        Observer.Expect('p12', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeDetached_NoXPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(5);
        Observer.Observe('p1', Cell(''));
        Observer.Observe('p2', Cell('[['));
        Observer.Observe('p3', Cell('///'));
        Observer.Observe('p4', Cell('count(../c)'));
        Observer.Observe('p5', Cell('string(.)'));
        Observer.Observe('p6', Cell('../zz:c'));
        Observer.Observe('p7', Cell('nofunction()'));
        Observer.Observe('p8', Cell(' '));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeDetached_Manager()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(5);
        Observer.Observe('p1', CellNs('..'));
        Observer.Observe('p2', CellNs('../m:c'));
        Observer.Observe('p3', CellNs('../n:c'));
        Observer.Observe('p4', CellNs('../@m:q'));
        Observer.Observe('p5', CellNs('../zz:c'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeDetached_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(5);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeDetached_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(5);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure AttributeDetached_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(6);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure AttributeDetached_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(6);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure AttributeDetached_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(6);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeNoDocument_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(7);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeNoDocument_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(7);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeNoDocument_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(7);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeNsDeclaration_UpAndSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(8);
        Observer.Observe('p1', Cell('..'));
        Observer.Observe('p2', Cell('parent::*'));
        Observer.Observe('p3', Cell('ancestor::*'));
        Observer.Observe('p4', Cell('.'));
        Observer.Observe('p5', Cell('self::node()'));
        Observer.Observe('p6', Cell('../x'));
        Observer.Observe('p7', Cell('/r'));
        Observer.Observe('p8', Cell('//d'));
        Observer.Expect('p1', 'No|No:0|');
        Observer.Expect('p2', 'No|No:0|');
        Observer.Expect('p3', 'No|No:0|');
        Observer.Expect('p4', 'No|No:0|');
        Observer.Expect('p5', 'No|No:0|');
        Observer.Expect('p6', 'No|No:0|');
        Observer.Expect('p7', 'No|No:0|');
        Observer.Expect('p8', 'No|No:0|');
        Observer.Verify();
    end;

    [Test]
    procedure NodeNsDeclaration_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(8);
        Observer.Observe('p1', Stmt('..'));
        Observer.Observe('p2', Stmt('.'));
        Observer.Observe('p3', Stmt('/r'));
        Observer.Observe('p4', Stmt('[['));
        Observer.Observe('p5', Stmt('../zzz'));
        Observer.Expect('p1', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p2', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p3', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p4', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Expect('p5', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure NodeNsDeclaration_LastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup(8);
        Observer.Observe('kept', KeptLastError());
        Observer.Observe('stmt_manager', StmtManager());
        Observer.Expect('kept', 'No|prior/No:0|prior');
        Observer.Expect('stmt_manager', 'The requested operation is not supported.|NotSupportedOperation/The requested operation is not supported.|NotSupportedOperation');
        Observer.Verify();
    end;
}
